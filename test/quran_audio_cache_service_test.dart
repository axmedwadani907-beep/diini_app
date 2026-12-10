// ignore_for_file: experimental_member_use

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:jabra_islamic_app/services/quran_audio_cache_service.dart';

class _CountingCacheSource extends LockCachingAudioSource {
  _CountingCacheSource(super.uri, {required super.cacheFile});

  var requestCount = 0;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    requestCount++;
    return StreamAudioResponse(
      sourceLength: 1,
      contentLength: 1,
      offset: start,
      contentType: 'audio/mpeg',
      stream: Stream<List<int>>.value([42]),
    );
  }
}

void main() {
  late Directory directory;

  setUp(() async {
    directory =
        await Directory.systemTemp.createTemp('quran-audio-cache-test-');
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('reuses a cached file instead of building another network source',
      () async {
    final cache = QuranAudioCacheService(
      cacheDirectory: directory,
      enableStreamCache: true,
    );
    final uri =
        Uri.https('cdn.islamic.network', '/quran/audio/128/ar.alafasy/5.mp3');

    final uncachedSources = await cache.createPlaylistSources([uri]);
    expect(uncachedSources.single, isA<LockCachingAudioSource>());

    final cachedFile = await cache.cacheFileFor(uri);
    await cachedFile.writeAsBytes(List<int>.filled(8, 1));
    final cachedSources = await cache.createPlaylistSources([uri]);

    expect(cachedSources.single, isA<UriAudioSource>());
    expect((cachedSources.single as UriAudioSource).uri,
        Uri.file(cachedFile.path));
  });

  test('evicts least recently used files and protects active Ayahs', () async {
    final cache = QuranAudioCacheService(
      cacheDirectory: directory,
      maxCacheBytes: 10,
      enableStreamCache: true,
    );
    final olderUri = Uri.https('cdn.islamic.network', '/audio/old.mp3');
    final activeUri = Uri.https('cdn.islamic.network', '/audio/active.mp3');
    final olderFile = await cache.cacheFileFor(olderUri);
    final activeFile = await cache.cacheFileFor(activeUri);
    await olderFile.writeAsBytes(List<int>.filled(8, 1));
    await activeFile.writeAsBytes(List<int>.filled(8, 2));
    await olderFile.setLastModified(DateTime(2020));
    await activeFile.setLastModified(DateTime(2021));

    await cache.trimCache(protectedUris: {activeUri});

    expect(await olderFile.exists(), isFalse);
    expect(await activeFile.exists(), isTrue);
    expect(await activeFile.length(), 8);
  });

  test('prefetch streams once into the cache for the next playlist source',
      () async {
    final cache = QuranAudioCacheService(
      cacheDirectory: directory,
      enableStreamCache: true,
    );
    final uri = Uri.https('cdn.islamic.network', '/next-ayah.mp3');
    final cachedFile = await cache.cacheFileFor(uri);
    final source = _CountingCacheSource(uri, cacheFile: cachedFile);

    await cache.prefetch(source);

    expect(source.requestCount, 1);
  });
}
