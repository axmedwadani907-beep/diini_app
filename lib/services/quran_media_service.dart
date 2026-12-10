import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/islamic_models.dart';

class QuranMediaService {
  QuranMediaService({http.Client? client}) : _client = client ?? http.Client();

  static final QuranMediaService instance = QuranMediaService();

  final http.Client _client;
  final Map<String, Future<List<QuranAudioEdition>>> _reciterRequests = {};
  final Map<String, Future<List<Uri>>> _surahAudioRequests = {};

  Future<List<QuranAudioEdition>> fetchReciters() {
    return _reciterRequests.putIfAbsent('audio-versebyverse', () async {
      final response = await _client
          .get(Uri.https('api.alquran.cloud', '/v1/edition', {
            'format': 'audio',
            'type': 'versebyverse',
          }))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception("Liiska qura'a lama helin (${response.statusCode}).");
      }
      final body = jsonDecode(response.body);
      if (body is! Map || body['code'] != 200 || body['data'] is! List) {
        throw const FormatException("Jawaabta liiska qura'a lama xaqiijin.");
      }
      final editions = (body['data'] as List)
          .whereType<Map>()
          .where((edition) =>
              edition['format'] == 'audio' &&
              edition['type'] == 'versebyverse' &&
              edition['language'] == 'ar' &&
              edition['identifier'] is String &&
              edition['englishName'] is String)
          .map((edition) => QuranAudioEdition(
                identifier: edition['identifier'] as String,
                arabicName: edition['name'] as String? ?? '',
                englishName: edition['englishName'] as String,
              ))
          .toList()
        ..sort((a, b) => a.englishName.compareTo(b.englishName));
      if (editions.isEmpty) {
        throw const FormatException("Liiska qura'a wax natiijo ah ma hayo.");
      }
      return editions;
    }).catchError((Object error) {
      _reciterRequests.remove('audio-versebyverse');
      throw error;
    });
  }

  Future<List<Uri>> fetchSurahAudio(int surahNumber, String edition) {
    final key = '$surahNumber:$edition';
    return _surahAudioRequests.putIfAbsent(key, () async {
      final response = await _client
          .get(
              Uri.https('api.alquran.cloud', '/v1/surah/$surahNumber/$edition'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('Codka suuradda lama helin (${response.statusCode}).');
      }
      final body = jsonDecode(response.body);
      final data = body is Map ? body['data'] : null;
      final ayahs = data is Map ? data['ayahs'] : null;
      final editionData = data is Map ? data['edition'] : null;
      if (body is! Map ||
          body['code'] != 200 ||
          data is! Map ||
          data['number'] != surahNumber ||
          ayahs is! List ||
          editionData is! Map ||
          editionData['identifier'] != edition) {
        throw const FormatException('Codka suuraddu ma gudbin xaqiijinta.');
      }
      final urls = <Uri>[];
      for (var i = 0; i < ayahs.length; i++) {
        final ayah = ayahs[i];
        final rawUrl = ayah is Map ? ayah['audio'] : null;
        final uri = rawUrl is String ? Uri.tryParse(rawUrl) : null;
        if (ayah is! Map ||
            ayah['numberInSurah'] != i + 1 ||
            uri == null ||
            uri.scheme != 'https' ||
            uri.host != 'cdn.islamic.network' ||
            !uri.path.endsWith('.mp3')) {
          throw FormatException('Codka aayadda ${i + 1} lama xaqiijin.');
        }
        urls.add(uri);
      }
      if (urls.isEmpty) throw const FormatException('Suuraddu cod ma leh.');
      return urls;
    }).catchError((Object error) {
      _surahAudioRequests.remove(key);
      throw error;
    });
  }

  Future<List<QuranSearchResult>> search(String query, String edition) async {
    final response = await http
        .get(Uri.parse(
            'https://api.alquran.cloud/v1/search/${Uri.encodeComponent(query)}/all/$edition'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception(
          'Raadinta Quraanka way fashilantay (${response.statusCode}).');
    }
    final body = jsonDecode(response.body);
    final data = body is Map ? body['data'] : null;
    final matches = data is Map ? data['matches'] : null;
    if (body is! Map || body['code'] != 200 || matches is! List) {
      throw const FormatException('Jawaabta raadinta lama xaqiijin.');
    }
    return matches.whereType<Map>().map((match) {
      final surah = match['surah'];
      final number = surah is Map ? surah['number'] : null;
      final ayahNumber = match['numberInSurah'];
      final text = match['text'];
      if (number is! int || ayahNumber is! int || text is! String) {
        throw const FormatException('Natiijada raadinta lama xaqiijin.');
      }
      return QuranSearchResult(
        surahNumber: number,
        ayahNumber: ayahNumber,
        text: text,
      );
    }).toList();
  }
}
