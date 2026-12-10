import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MushafPageInfo {
  final int page;
  final int surahNumber;
  final String surahName;
  final String arabicName;
  final int juz;
  final int hizb;

  const MushafPageInfo({
    required this.page,
    required this.surahNumber,
    required this.surahName,
    required this.arabicName,
    required this.juz,
    required this.hizb,
  });

  factory MushafPageInfo.fromJson(Map<String, dynamic> json) => MushafPageInfo(
        page: json['page'] as int,
        surahNumber: json['surahNumber'] as int,
        surahName: json['surahName'] as String,
        arabicName: json['arabicName'] as String,
        juz: json['juz'] as int,
        hizb: json['hizb'] as int,
      );
}

enum MushafDownloadStatus { idle, running, paused, completed, failed }

@immutable
class MushafDownloadProgress {
  final int downloaded;
  final int currentPage;
  final int? failedPage;
  final String? error;
  final MushafDownloadStatus status;

  const MushafDownloadProgress({
    this.downloaded = 0,
    this.currentPage = 0,
    this.failedPage,
    this.error,
    this.status = MushafDownloadStatus.idle,
  });

  static const total = MushafPageService.pageCount;
  double get fraction => downloaded / total;
}

/// Fetches and persistently caches the unchanged page PNG files.
class MushafPageService extends ChangeNotifier {
  MushafPageService({http.Client? client, Directory? cacheDirectory})
      : _client = client ?? http.Client(),
        _providedCacheDirectory = cacheDirectory;

  static final instance = MushafPageService();

  static const pageCount = 604;
  static const sourceCommit = 'cca352724b9f29e326e077ce142172ddd9006368';
  static const imageBaseUrl =
      'https://raw.githubusercontent.com/Miftah-Fentaw/Quran_webp/$sourceCommit/png';
  static const metadataAsset = 'assets/data/mushaf_page_metadata.json';

  final http.Client _client;
  final Directory? _providedCacheDirectory;
  Future<Directory>? _cacheDirectory;
  Future<List<MushafPageInfo>>? _metadata;
  final Map<int, Future<File>> _inFlightPages = {};
  Future<void>? _downloadTask;
  bool _pauseRequested = false;
  Completer<void>? _resumeCompleter;
  MushafDownloadProgress _progress = const MushafDownloadProgress();

  MushafDownloadProgress get progress => _progress;

  Future<Directory> get _directory =>
      _cacheDirectory ??= _createCacheDirectory();

  Future<Directory> _createCacheDirectory() async {
    final directory = _providedCacheDirectory ??
        Directory(
          '${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}mushaf_pages',
        );
    await directory.create(recursive: true);
    return directory;
  }

  Future<List<MushafPageInfo>> loadMetadata() => _metadata ??= _loadMetadata();

  Future<List<MushafPageInfo>> _loadMetadata() async {
    final raw = await rootBundle.loadString(metadataAsset);
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.length != pageCount) {
      throw const FormatException('Bogagga Mushafka lama xaqiijin karin.');
    }
    final pages = decoded
        .map((entry) => MushafPageInfo.fromJson(entry as Map<String, dynamic>))
        .toList(growable: false);
    for (var index = 0; index < pages.length; index++) {
      if (pages[index].page != index + 1 ||
          pages[index].surahNumber < 1 ||
          pages[index].surahNumber > 114 ||
          pages[index].juz < 1 ||
          pages[index].juz > 30 ||
          pages[index].hizb < 1 ||
          pages[index].hizb > 60) {
        throw const FormatException('Xogta bogga Mushafka waa khaldan tahay.');
      }
    }
    return pages;
  }

  Uri imageUri(int page) {
    _validatePage(page);
    return Uri.parse('$imageBaseUrl/$page.png');
  }

  Future<File?> cachedPageFile(int page) async {
    _validatePage(page);
    final file = File(
      '${(await _directory).path}${Platform.pathSeparator}${page.toString().padLeft(3, '0')}.png',
    );
    if (!await file.exists() || await file.length() == 0) return null;
    return file;
  }

  Future<File> loadPage(int page) async {
    _validatePage(page);
    final cached = await cachedPageFile(page);
    if (cached != null) return cached;
    return _inFlightPages
        .putIfAbsent(page, () => _downloadPage(page))
        .whenComplete(
          () => _inFlightPages.remove(page),
        );
  }

  Future<File> _downloadPage(int page) async {
    final response =
        await _client.get(imageUri(page)).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw HttpException(
        'Mushaf page request failed (${response.statusCode}).',
        uri: imageUri(page),
      );
    }
    if (!_isPng(response.bodyBytes)) {
      throw const FormatException('Faylka Mushafka ma aha PNG sax ah.');
    }

    final directory = await _directory;
    final finalFile = File(
      '${directory.path}${Platform.pathSeparator}${page.toString().padLeft(3, '0')}.png',
    );
    final partialFile = File('${finalFile.path}.part');
    try {
      await partialFile.writeAsBytes(response.bodyBytes, flush: true);
      return await partialFile.rename(finalFile.path);
    } on FileSystemException {
      if (await finalFile.exists()) await finalFile.delete();
      return partialFile.rename(finalFile.path);
    }
  }

  Future<int> cachedPageCount() async {
    final directory = await _directory;
    var count = 0;
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is File &&
          RegExp(r'^\d{3}\.png$').hasMatch(entity.uri.pathSegments.last) &&
          await entity.length() > 0) {
        count++;
      }
    }
    return count.clamp(0, pageCount);
  }

  Future<void> refreshCacheProgress() async {
    if (_downloadTask != null) return;
    final count = await cachedPageCount();
    if (_downloadTask != null) return;
    _publish(MushafDownloadProgress(
      downloaded: count,
      currentPage: count == pageCount ? pageCount : 0,
      status: count == pageCount
          ? MushafDownloadStatus.completed
          : MushafDownloadStatus.idle,
    ));
  }

  Future<void> downloadAll() {
    final active = _downloadTask;
    if (active != null) return active;
    final task = _downloadAllPages();
    _downloadTask = task;
    return task.whenComplete(() {
      if (identical(_downloadTask, task)) _downloadTask = null;
    });
  }

  Future<void> _downloadAllPages() async {
    _pauseRequested = false;
    var completed = await cachedPageCount();
    _publish(MushafDownloadProgress(
      downloaded: completed,
      status: MushafDownloadStatus.running,
    ));
    try {
      for (var page = 1; page <= pageCount; page++) {
        await _waitUntilResumed();
        if (await cachedPageFile(page) != null) continue;
        _publish(MushafDownloadProgress(
          downloaded: completed,
          currentPage: page,
          status: MushafDownloadStatus.running,
        ));
        await loadPage(page);
        completed++;
        _publish(MushafDownloadProgress(
          downloaded: completed,
          currentPage: page,
          status: _pauseRequested
              ? MushafDownloadStatus.paused
              : MushafDownloadStatus.running,
        ));
      }
      _publish(const MushafDownloadProgress(
        downloaded: pageCount,
        currentPage: pageCount,
        status: MushafDownloadStatus.completed,
      ));
    } catch (error) {
      _publish(MushafDownloadProgress(
        downloaded: completed,
        currentPage: _progress.currentPage,
        failedPage: _progress.currentPage,
        error: error.toString(),
        status: MushafDownloadStatus.failed,
      ));
      rethrow;
    }
  }

  void pauseDownload() {
    if (_downloadTask == null ||
        _progress.status != MushafDownloadStatus.running) {
      return;
    }
    _pauseRequested = true;
    _resumeCompleter ??= Completer<void>();
    _publish(MushafDownloadProgress(
      downloaded: _progress.downloaded,
      currentPage: _progress.currentPage,
      status: MushafDownloadStatus.paused,
    ));
  }

  void resumeDownload() {
    if (!_pauseRequested) return;
    _pauseRequested = false;
    _publish(MushafDownloadProgress(
      downloaded: _progress.downloaded,
      currentPage: _progress.currentPage,
      status: MushafDownloadStatus.running,
    ));
    final completer = _resumeCompleter;
    _resumeCompleter = null;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  Future<void> _waitUntilResumed() async {
    while (_pauseRequested) {
      _resumeCompleter ??= Completer<void>();
      await _resumeCompleter!.future;
    }
  }

  void _publish(MushafDownloadProgress value) {
    _progress = value;
    notifyListeners();
  }

  bool _isPng(List<int> bytes) =>
      bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0d &&
      bytes[5] == 0x0a &&
      bytes[6] == 0x1a &&
      bytes[7] == 0x0a;

  void _validatePage(int page) {
    if (page < 1 || page > pageCount) {
      throw RangeError.range(page, 1, pageCount, 'page');
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
