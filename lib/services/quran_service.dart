import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import 'storage_service.dart';

class QuranService {
  QuranService._();
  static final QuranService instance = QuranService._();

  Future<List<AyahItem>> fetchSurah(int surahNumber) async {
    if (surahNumber < 1 || surahNumber > surahList.length) {
      throw ArgumentError.value(surahNumber, 'surahNumber', 'Invalid Surah');
    }
    final expectedAyahs = surahList[surahNumber - 1].ayahs;
    final storage = StorageService.instance;
    final cached = storage.getCachedSurah(surahNumber);
    if (cached != null) {
      if (_isComplete(cached, expectedAyahs)) return cached;
      await storage.removeCachedSurah(surahNumber);
    }

    final url = Uri.parse(
      'https://api.alquran.cloud/v1/surah/$surahNumber/editions/quran-uthmani,so.abduh',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Suuradda lama soo dejin karin (${response.statusCode})');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('Jawaabta Quraanku ma aha JSON sax ah.');
    }
    if (decoded is! Map<String, dynamic> || decoded['code'] != 200) {
      throw const FormatException('Jawaabta Quraanka lama xaqiijin karin.');
    }

    final data = decoded['data'];
    if (data is! List || data.length != 2) {
      throw const FormatException(
          'Xogta labada qoraal ee Quraanka ma dhammaystirna.');
    }
    final arabicEdition = data[0];
    final somaliEdition = data[1];
    if (arabicEdition is! Map ||
        somaliEdition is! Map ||
        arabicEdition['number'] != surahNumber ||
        somaliEdition['number'] != surahNumber) {
      throw const FormatException('Suuradda jawaabtu lama jaanqaaddo codsiga.');
    }
    final arabicAyahs = arabicEdition['ayahs'];
    final somaliAyahs = somaliEdition['ayahs'];
    if (arabicAyahs is! List ||
        somaliAyahs is! List ||
        arabicAyahs.length != expectedAyahs ||
        somaliAyahs.length != expectedAyahs) {
      throw const FormatException('Tirada aayadaha Suuraddu ma dhammaystirna.');
    }

    final result = <AyahItem>[];
    for (var i = 0; i < expectedAyahs; i++) {
      final ar = arabicAyahs[i];
      final so = somaliAyahs[i];
      if (ar is! Map ||
          so is! Map ||
          ar['numberInSurah'] != i + 1 ||
          so['numberInSurah'] != i + 1 ||
          ar['text'] is! String ||
          (ar['text'] as String).trim().isEmpty ||
          so['text'] is! String ||
          (so['text'] as String).trim().isEmpty) {
        throw FormatException('Aayadda ${i + 1} lama xaqiijin karin.');
      }
      result.add(AyahItem(
        numberInSurah: i + 1,
        arabic: ar['text'] as String,
        somali: so['text'] as String,
      ));
    }

    if (!_isComplete(result, expectedAyahs)) {
      throw const FormatException('Xogta Suuraddu ma gudbin xaqiijinta.');
    }
    await storage.cacheSurah(surahNumber, result);
    return result;
  }

  bool _isComplete(List<AyahItem> ayahs, int expectedCount) =>
      ayahs.length == expectedCount &&
      ayahs.asMap().entries.every((entry) =>
          entry.value.numberInSurah == entry.key + 1 &&
          entry.value.arabic.trim().isNotEmpty &&
          entry.value.somali.trim().isNotEmpty);
}
