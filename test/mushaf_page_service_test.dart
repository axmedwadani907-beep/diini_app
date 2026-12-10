import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jabra_islamic_app/services/mushaf_page_service.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/5wAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cache;

  setUp(() async {
    cache = await Directory.systemTemp.createTemp('mushaf-pages-');
  });

  tearDown(() async {
    if (await cache.exists()) await cache.delete(recursive: true);
  });

  test('metadata covers the 604 numbered pages and source page mapping',
      () async {
    final service = MushafPageService(
      client: MockClient((_) async => http.Response.bytes(_png, 200)),
      cacheDirectory: cache,
    );
    addTearDown(service.dispose);

    final pages = await service.loadMetadata();

    expect(pages, hasLength(604));
    expect(pages.first.page, 1);
    expect(pages.first.surahName, 'Al-Faatiha');
    expect(pages.first.juz, 1);
    expect(pages.last.page, 604);
    expect(pages.last.juz, 30);
    expect(service.imageUri(1).path, endsWith('/png/1.png'));
    expect(service.imageUri(604).path, endsWith('/png/604.png'));
  });

  test('a page is downloaded once then read from the local cache', () async {
    var requests = 0;
    final service = MushafPageService(
      client: MockClient((request) async {
        requests++;
        expect(request.url.host, 'raw.githubusercontent.com');
        return http.Response.bytes(_png, 200,
            headers: {'content-type': 'image/png'});
      }),
      cacheDirectory: cache,
    );
    addTearDown(service.dispose);

    final first = await service.loadPage(1);
    final second = await service.loadPage(1);

    expect(first.path, second.path);
    expect(await first.readAsBytes(), _png);
    expect(requests, 1);
    await expectLater(service.loadPage(0), throwsRangeError);
    await expectLater(service.loadPage(605), throwsRangeError);
  });

  test('full offline download can pause and resume without redownloading',
      () async {
    for (var page = 1; page < MushafPageService.pageCount - 1; page++) {
      final file = File(
        '${cache.path}${Platform.pathSeparator}${page.toString().padLeft(3, '0')}.png',
      );
      await file.writeAsBytes([1]);
    }
    final requestArrived = Completer<void>();
    final response = Completer<http.Response>();
    var requests = 0;
    final service = MushafPageService(
      client: MockClient((request) {
        requests++;
        if (request.url.path.endsWith('/603.png')) {
          requestArrived.complete();
          return response.future;
        }
        return Future.value(http.Response.bytes(_png, 200));
      }),
      cacheDirectory: cache,
    );
    addTearDown(service.dispose);

    final download = service.downloadAll();
    await requestArrived.future;
    service.pauseDownload();
    response.complete(http.Response.bytes(_png, 200));
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(service.progress.status, MushafDownloadStatus.paused);
    expect(service.progress.downloaded, MushafPageService.pageCount - 1);
    service.resumeDownload();
    await download;

    expect(service.progress.status, MushafDownloadStatus.completed);
    expect(requests, 2);
    expect(await service.cachedPageFile(604), isNotNull);
  });
}
