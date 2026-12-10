import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

/// Bounded temporary cache for streamed Ayah audio on file-system platforms.
class QuranAudioCacheService {
  QuranAudioCacheService({
    Directory? cacheDirectory,
    this.maxCacheBytes = defaultMaxCacheBytes,
    bool? enableStreamCache,
  })  : _providedDirectory = cacheDirectory,
        _enableStreamCache = enableStreamCache;

  static final instance = QuranAudioCacheService();

  static const defaultMaxCacheBytes = 32 * 1024 * 1024;

  final Directory? _providedDirectory;
  final bool? _enableStreamCache;
  final int maxCacheBytes;
  Future<Directory>? _directoryFuture;
  Future<void> _maintenance = Future<void>.value();

  bool get supportsStreamCache =>
      !kIsWeb && (_enableStreamCache ?? Platform.isAndroid);

  Future<Directory> get _directory => _directoryFuture ??= _createDirectory();

  Future<Directory> _createDirectory() async {
    final directory = _providedDirectory ??
        Directory(
            '${(await getTemporaryDirectory()).path}${Platform.pathSeparator}quran_audio_cache');
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> cacheFileFor(Uri uri) async {
    final name =
        base64Url.encode(utf8.encode(uri.toString())).replaceAll('=', '');
    return File(
      '${(await _directory).path}${Platform.pathSeparator}$name.mp3',
    );
  }

  Future<List<AudioSource>> createPlaylistSources(
    List<Uri> uris,
  ) async {
    if (!supportsStreamCache) {
      return uris.map(AudioSource.uri).toList(growable: false);
    }
    return Future.wait(uris.map((uri) async {
      final file = await cacheFileFor(uri);
      if (await file.exists() && await file.length() > 0) {
        return AudioSource.file(file.path);
      }
      // just_audio streams and caches the same request; this avoids a second
      // HTTP download just for prefetching the following Ayah.
      // ignore: experimental_member_use
      return LockCachingAudioSource(uri, cacheFile: file);
    }));
  }

  /// Starts the same cache-backed request the player uses, without waiting for
  /// the source to become current in the lazy playlist. The source shares its
  /// in-flight response, so playback does not issue a second download.
  Future<void> prefetch(AudioSource source) async {
    // ignore: experimental_member_use
    if (source is! LockCachingAudioSource) return;
    try {
      final cacheFile = await source.cacheFile;
      if (await cacheFile.exists() && await cacheFile.length() > 0) return;
      final response = await source.request();
      await response.stream.drain<void>();
    } catch (_) {
      // Leave the source available to the player, which can retry when needed.
    }
  }

  Future<void> trimCache({Set<Uri> protectedUris = const {}}) {
    final next = _maintenance.then((_) => _trimCache(protectedUris));
    _maintenance = next.catchError((Object _) {});
    return next;
  }

  Future<void> maintainCache({required Set<Uri> protectedUris}) {
    final next = _maintenance.then((_) async {
      await _markUsed(protectedUris);
      await _trimCache(protectedUris);
    });
    _maintenance = next.catchError((Object _) {});
    return next;
  }

  Future<void> _markUsed(Iterable<Uri> uris) async {
    if (!supportsStreamCache) return;
    final now = DateTime.now();
    for (final uri in uris) {
      final file = await cacheFileFor(uri);
      if (await file.exists()) await file.setLastModified(now);
    }
  }

  Future<void> _trimCache(Set<Uri> protectedUris) async {
    if (!supportsStreamCache) return;
    final directory = await _directory;
    if (!await directory.exists()) return;
    final protectedPaths = <String>{
      for (final uri in protectedUris) ...[
        (await cacheFileFor(uri)).path,
        '${(await cacheFileFor(uri)).path}.part',
      ],
    };
    final files = <File>[];
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is File &&
          (entry.path.endsWith('.mp3') || entry.path.endsWith('.mp3.part'))) {
        files.add(entry);
      }
    }
    final sizes = <File, int>{};
    var totalBytes = 0;
    for (final file in files) {
      final size = await file.length();
      sizes[file] = size;
      totalBytes += size;
    }
    files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
    for (final file in files) {
      if (totalBytes <= maxCacheBytes) break;
      if (protectedPaths.contains(file.path)) continue;
      final size = sizes[file] ?? 0;
      try {
        await file.delete();
        final completePath = file.path.endsWith('.part')
            ? file.path.substring(0, file.path.length - '.part'.length)
            : file.path;
        final mimeFile = File('$completePath.mime');
        if (await mimeFile.exists()) await mimeFile.delete();
        totalBytes -= size;
      } on FileSystemException {
        // The player may still be completing a cache write; keep it for now.
      }
    }
  }
}
