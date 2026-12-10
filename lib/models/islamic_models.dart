class Dhikr {
  final String arabic;
  final String name;
  final String meaning;
  final int target;

  const Dhikr(this.arabic, this.name, this.meaning, this.target);
}

class CustomDhikr {
  final String id;
  final String name;
  final String arabic;
  final String meaning;
  final int target;

  const CustomDhikr({
    required this.id,
    required this.name,
    required this.arabic,
    required this.meaning,
    required this.target,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'arabic': arabic,
        'meaning': meaning,
        'target': target,
      };

  factory CustomDhikr.fromJson(Map<String, dynamic> json) => CustomDhikr(
        id: json['id'] as String,
        name: json['name'] as String,
        arabic: json['arabic'] as String,
        meaning: json['meaning'] as String? ?? '',
        target: json['target'] as int,
      );
}

class DhikrDay {
  final DateTime date;
  final int count;

  const DhikrDay(this.date, this.count);
}

class Verse {
  final String arabic;
  final String meaning;
  final String ref;

  const Verse(this.arabic, this.meaning, this.ref);
}

class Dua {
  final String category;
  final String arabic;
  final String translit;
  final String meaning;

  const Dua(this.category, this.arabic, this.translit, this.meaning);
}

class AdhkarItem {
  final String id;
  final String title;
  final String arabic;
  final String translit;
  final String meaning;
  final int count;

  const AdhkarItem({
    required this.id,
    required this.title,
    required this.arabic,
    required this.translit,
    required this.meaning,
    required this.count,
  });
}

class SurahInfo {
  final int number;
  final String name;
  final String arabicName;
  final int ayahs;
  final String revelationType;

  const SurahInfo(
    this.number,
    this.name,
    this.arabicName,
    this.ayahs,
    this.revelationType,
  );
}

class AyahItem {
  final int numberInSurah;
  final String arabic;
  final String somali;

  const AyahItem({
    required this.numberInSurah,
    required this.arabic,
    required this.somali,
  });

  Map<String, dynamic> toJson() => {
        'n': numberInSurah,
        'ar': arabic,
        'so': somali,
      };

  factory AyahItem.fromJson(Map<String, dynamic> json) => AyahItem(
        numberInSurah: json['n'] as int,
        arabic: json['ar'] as String,
        somali: json['so'] as String,
      );
}

class QuranBookmark {
  final int surahNumber;
  final int? ayahNumber;
  final String note;

  const QuranBookmark({
    required this.surahNumber,
    this.ayahNumber,
    this.note = '',
  });

  String get id => '$surahNumber:${ayahNumber ?? 0}';

  Map<String, dynamic> toJson() => {
        'surah': surahNumber,
        'ayah': ayahNumber,
        'note': note,
      };

  factory QuranBookmark.fromJson(Map<String, dynamic> json) => QuranBookmark(
        surahNumber: json['surah'] as int,
        ayahNumber: json['ayah'] as int?,
        note: json['note'] as String? ?? '',
      );
}

class QuranAyahFavorite {
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String arabic;

  const QuranAyahFavorite({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.arabic,
  });

  String get id => '$surahNumber:$ayahNumber';

  Map<String, dynamic> toJson() => {
        'surah': surahNumber,
        'ayah': ayahNumber,
        'surahName': surahName,
        'arabic': arabic,
      };

  factory QuranAyahFavorite.fromJson(Map<String, dynamic> json) =>
      QuranAyahFavorite(
        surahNumber: json['surah'] as int,
        ayahNumber: json['ayah'] as int,
        surahName: json['surahName'] as String,
        arabic: json['arabic'] as String,
      );
}

class QuranSearchResult {
  final int surahNumber;
  final int ayahNumber;
  final String text;

  const QuranSearchResult({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
  });
}

class QuranAudioEdition {
  final String identifier;
  final String arabicName;
  final String englishName;

  const QuranAudioEdition({
    required this.identifier,
    required this.arabicName,
    required this.englishName,
  });
}

class CityLocation {
  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const CityLocation({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });
}

class IslamicEvent {
  final int month;
  final int day;
  final String name;

  const IslamicEvent(this.month, this.day, this.name);
}

class UpcomingEvent {
  final IslamicEvent event;
  final DateTime date;
  final int daysAway;

  const UpcomingEvent(this.event, this.date, this.daysAway);
}
