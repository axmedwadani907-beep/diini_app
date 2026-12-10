import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jabra_islamic_app/services/quran_media_service.dart';

void main() {
  test('audio manifest requests are cached for the Surah and edition',
      () async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return http.Response(
        jsonEncode({
          'code': 200,
          'data': {
            'number': 1,
            'ayahs': [
              {
                'numberInSurah': 1,
                'audio':
                    'https://cdn.islamic.network/quran/audio/128/ar.alafasy/1.mp3',
              },
              {
                'numberInSurah': 2,
                'audio':
                    'https://cdn.islamic.network/quran/audio/128/ar.alafasy/2.mp3',
              },
            ],
            'edition': {'identifier': 'ar.alafasy'},
          },
        }),
        200,
      );
    });
    final media = QuranMediaService(client: client);

    final first = await media.fetchSurahAudio(1, 'ar.alafasy');
    final second = await media.fetchSurahAudio(1, 'ar.alafasy');

    expect(first, hasLength(2));
    expect(first[0].path, endsWith('/1.mp3'));
    expect(first[1].path, endsWith('/2.mp3'));
    expect(second, first);
    expect(requestCount, 1);
  });

  test('reciter discovery is cached separately from starting playback',
      () async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      return http.Response(
        jsonEncode({
          'code': 200,
          'data': [
            {
              'format': 'audio',
              'type': 'versebyverse',
              'language': 'ar',
              'identifier': 'ar.alafasy',
              'englishName': 'Alafasy',
              'name': 'Alafasy',
            },
          ],
        }),
        200,
      );
    });
    final media = QuranMediaService(client: client);

    final reciters = await media.fetchReciters();
    final cachedReciters = await media.fetchReciters();

    expect(reciters.single.identifier, 'ar.alafasy');
    expect(cachedReciters, reciters);
    expect(requestCount, 1);
  });
}
