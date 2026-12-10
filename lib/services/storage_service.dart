import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/islamic_models.dart';
import '../utils/hijri_utils.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _validPrayerKeys = {
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  };

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme & Haptics
  bool get darkMode => _prefs.getBool('dark_mode') ?? false;
  Future<void> setDarkMode(bool v) => _prefs.setBool('dark_mode', v);

  bool get hapticsEnabled => _prefs.getBool('haptics') ?? true;
  Future<void> setHapticsEnabled(bool v) => _prefs.setBool('haptics', v);

  // Prayer City & Calculation Method
  String get cityId => _prefs.getString('prayer_city_id') ?? 'mogadishu';
  Future<void> setCityId(String id) => _prefs.setString('prayer_city_id', id);

  String get calcMethod => _prefs.getString('prayer_method') ?? 'mwl';
  Future<void> setCalcMethod(String m) => _prefs.setString('prayer_method', m);

  bool get hanafiAsr => _prefs.getBool('prayer_hanafi_asr') ?? false;
  Future<void> setHanafiAsr(bool value) =>
      _prefs.setBool('prayer_hanafi_asr', value);

  // Notifications
  bool get adanNotifEnabled => _prefs.getBool('notif_adan') ?? true;
  Future<void> setAdanNotifEnabled(bool v) => _prefs.setBool('notif_adan', v);

  bool get adhkarNotifEnabled => _prefs.getBool('notif_adhkar') ?? true;
  Future<void> setAdhkarNotifEnabled(bool v) =>
      _prefs.setBool('notif_adhkar', v);

  bool get challengeNotifEnabled => _prefs.getBool('notif_challenge') ?? true;
  Future<void> setChallengeNotifEnabled(bool v) =>
      _prefs.setBool('notif_challenge', v);

  int get hijriDateAdjustment =>
      (_prefs.getInt('hijri_date_adjustment') ?? 0).clamp(-1, 1);

  Future<void> setHijriDateAdjustment(int adjustment) {
    if (adjustment < -1 || adjustment > 1) {
      throw ArgumentError.value(adjustment, 'adjustment', 'Use -1, 0, or +1.');
    }
    return _prefs.setInt('hijri_date_adjustment', adjustment);
  }

  // Tasbih
  int getTodayDhikrCount() =>
      _prefs.getInt('dhikr_day_${dateKey(DateTime.now())}') ?? 0;

  int getTotalDhikrCount() => _prefs
      .getKeys()
      .where((key) => key.startsWith('dhikr_day_'))
      .fold(0, (total, key) => total + (_prefs.getInt(key) ?? 0));

  List<DhikrDay> getDhikrHistory({int days = 30}) {
    final today = DateTime.now();
    return [
      for (var offset = days - 1; offset >= 0; offset--)
        () {
          final day = DateTime(today.year, today.month, today.day - offset);
          return DhikrDay(
            day,
            _prefs.getInt('dhikr_day_${dateKey(day)}') ?? 0,
          );
        }(),
    ];
  }

  Future<void> incrementTodayDhikr() async {
    final k = 'dhikr_day_${dateKey(DateTime.now())}';
    await _prefs.setInt(k, (_prefs.getInt(k) ?? 0) + 1);
  }

  Set<int> getFavoriteDhikrIndices() =>
      (_prefs.getStringList('tasbih_favorites') ?? [])
          .map(int.tryParse)
          .whereType<int>()
          .toSet();

  Future<void> setFavoriteDhikrIndices(Set<int> indices) =>
      _prefs.setStringList(
        'tasbih_favorites',
        indices.map((index) => index.toString()).toList(),
      );

  List<CustomDhikr> getCustomDhikrs() {
    final raw = _prefs.getString('custom_dhikrs');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(CustomDhikr.fromJson)
          .where((item) =>
              item.id.isNotEmpty && item.name.isNotEmpty && item.target > 0)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomDhikr(CustomDhikr item) async {
    final items = {for (final value in getCustomDhikrs()) value.id: value};
    items[item.id] = item;
    await _prefs.setString(
      'custom_dhikrs',
      jsonEncode(items.values.map((value) => value.toJson()).toList()),
    );
  }

  Future<void> removeCustomDhikr(String id) async {
    final items = getCustomDhikrs()..removeWhere((item) => item.id == id);
    await _prefs.setString(
      'custom_dhikrs',
      jsonEncode(items.map((item) => item.toJson()).toList()),
    );
    await _prefs.remove('custom_dhikr_count_$id');
    await _prefs.remove('custom_dhikr_favorite_$id');
    if (_prefs.getString('selected_dhikr_id') == 'custom:$id') {
      await _prefs.remove('selected_dhikr_id');
    }
  }

  int getCustomDhikrCount(String id) =>
      _prefs.getInt('custom_dhikr_count_$id') ?? 0;

  Future<void> setCustomDhikrCount(String id, int value) =>
      _prefs.setInt('custom_dhikr_count_$id', value);

  bool isCustomDhikrFavorite(String id) =>
      _prefs.getBool('custom_dhikr_favorite_$id') ?? false;

  Future<void> setCustomDhikrFavorite(String id, bool favorite) =>
      _prefs.setBool('custom_dhikr_favorite_$id', favorite);

  bool get tasbihSoundEnabled => _prefs.getBool('tasbih_sound') ?? false;
  Future<void> setTasbihSoundEnabled(bool enabled) =>
      _prefs.setBool('tasbih_sound', enabled);

  String? get selectedDhikrId => _prefs.getString('selected_dhikr_id');
  Future<void> setSelectedDhikrId(String id) =>
      _prefs.setString('selected_dhikr_id', id);

  Set<String> getFavoriteDuaKeys() =>
      (_prefs.getStringList('dua_favorites') ?? []).toSet();

  Future<void> setFavoriteDuaKeys(Set<String> keys) =>
      _prefs.setStringList('dua_favorites', keys.toList());

  Set<String> getFavoriteAdhkarIds() =>
      (_prefs.getStringList('adhkar_favorites') ?? []).toSet();

  Future<void> setFavoriteAdhkarIds(Set<String> ids) =>
      _prefs.setStringList('adhkar_favorites', ids.toList());

  Set<String> getFavoriteKnowledgeNames() =>
      (_prefs.getStringList('knowledge_name_favorites') ?? []).toSet();

  Future<void> setFavoriteKnowledgeNames(Set<String> names) =>
      _prefs.setStringList('knowledge_name_favorites', names.toList());

  List<Map<String, dynamic>> getIslamicQuizHistory() {
    final raw = _prefs.getString('islamic_quiz_history');
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .where((attempt) =>
              attempt['level'] is String &&
              attempt['score'] is int &&
              attempt['total'] is int &&
              attempt['date'] is String &&
              (attempt['total'] as int) > 0 &&
              (attempt['score'] as int) >= 0 &&
              (attempt['score'] as int) <= (attempt['total'] as int))
          .take(100)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveIslamicQuizAttempt({
    required String level,
    required int score,
    required int total,
    DateTime? date,
  }) async {
    if (level.trim().isEmpty || total <= 0 || score < 0 || score > total) {
      throw ArgumentError('Invalid Islamic quiz attempt.');
    }
    final history = getIslamicQuizHistory();
    history.insert(0, {
      'level': level,
      'score': score,
      'total': total,
      'date': (date ?? DateTime.now()).toIso8601String(),
    });
    await _prefs.setString(
      'islamic_quiz_history',
      jsonEncode(history.take(100).toList()),
    );
  }

  // Personal prayer completion records, keyed by local calendar date.
  Map<String, Set<String>> _readPrayerTracker() {
    final raw = _prefs.getString('prayer_tracker');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final records = <String, Set<String>>{};
      for (final entry in decoded.entries) {
        final date = DateTime.tryParse(entry.key);
        if (date == null || dateKey(date) != entry.key) continue;
        final values = entry.value;
        if (values is! List) continue;
        final prayers =
            values.whereType<String>().where(_validPrayerKeys.contains).toSet();
        if (prayers.isNotEmpty) records[entry.key] = prayers;
      }
      return records;
    } catch (_) {
      return {};
    }
  }

  Set<String> getPrayerCompletions(DateTime date) =>
      _readPrayerTracker()[dateKey(date)] ?? <String>{};

  Future<void> setPrayerCompleted(
      DateTime date, String prayerKey, bool completed) async {
    if (!_validPrayerKeys.contains(prayerKey)) {
      throw ArgumentError.value(prayerKey, 'prayerKey', 'Unknown prayer.');
    }
    final records = _readPrayerTracker();
    final key = dateKey(date);
    final prayers = records.putIfAbsent(key, () => <String>{});
    if (completed) {
      prayers.add(prayerKey);
    } else {
      prayers.remove(prayerKey);
    }
    if (prayers.isEmpty) records.remove(key);
    await _prefs.setString(
      'prayer_tracker',
      jsonEncode(records.map((day, values) => MapEntry(day, values.toList()))),
    );
  }

  Map<String, Set<String>> getPrayerRecordsBetween(
      DateTime start, DateTime end) {
    final records = _readPrayerTracker();
    final result = <String, Set<String>>{};
    for (var day = DateTime(start.year, start.month, start.day);
        !day.isAfter(end);
        day = day.add(const Duration(days: 1))) {
      final key = dateKey(day);
      result[key] = records[key] ?? <String>{};
    }
    return result;
  }

  int getDhikrItemCount(int index) => _prefs.getInt('dhikr_item_$index') ?? 0;
  Future<void> setDhikrItemCount(int index, int value) =>
      _prefs.setInt('dhikr_item_$index', value);

  int getSelectedDhikrIndex() => _prefs.getInt('selected_dhikr_idx') ?? 0;
  Future<void> setSelectedDhikrIndex(int idx) =>
      _prefs.setInt('selected_dhikr_idx', idx);

  // Adhkar Sabax & Masaa (reset daily by dateKey)
  int getAdhkarProgress(String id) {
    final key = 'adhkar_${dateKey(DateTime.now())}_$id';
    return _prefs.getInt(key) ?? 0;
  }

  Future<void> setAdhkarProgress(String id, int count) {
    final key = 'adhkar_${dateKey(DateTime.now())}_$id';
    return _prefs.setInt(key, count);
  }

  // Quran
  int get lastReadSurah => _prefs.getInt('quran_last_surah') ?? 1;
  Future<void> setLastReadSurah(int surahNumber) =>
      _prefs.setInt('quran_last_surah', surahNumber);

  int get lastReadAyah => _prefs.getInt('quran_last_ayah') ?? 1;

  Future<void> setLastReadPosition(int surahNumber, int ayahNumber) async {
    await _prefs.setInt('quran_last_surah', surahNumber);
    await _prefs.setInt('quran_last_ayah', ayahNumber);
  }

  String get quranAudioEdition =>
      _prefs.getString('quran_audio_edition') ?? 'ar.alafasy';

  Future<void> setQuranAudioEdition(String edition) =>
      _prefs.setString('quran_audio_edition', edition);

  List<QuranBookmark> getQuranBookmarks() {
    final raw = _prefs.getString('quran_bookmarks');
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final valid = <String, QuranBookmark>{};
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final bookmark = QuranBookmark.fromJson(item);
        if (bookmark.surahNumber >= 1 &&
            bookmark.surahNumber <= 114 &&
            (bookmark.ayahNumber == null || bookmark.ayahNumber! > 0)) {
          valid[bookmark.id] = bookmark;
        }
      }
      return valid.values.toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveQuranBookmark(QuranBookmark bookmark) async {
    final bookmarks = {for (final b in getQuranBookmarks()) b.id: b};
    bookmarks[bookmark.id] = bookmark;
    await _prefs.setString(
      'quran_bookmarks',
      jsonEncode(bookmarks.values.map((b) => b.toJson()).toList()),
    );
  }

  Future<void> removeQuranBookmark(String id) async {
    final bookmarks = getQuranBookmarks()..removeWhere((b) => b.id == id);
    await _prefs.setString(
      'quran_bookmarks',
      jsonEncode(bookmarks.map((b) => b.toJson()).toList()),
    );
  }

  bool hasQuranBookmark(int surahNumber, [int? ayahNumber]) =>
      getQuranBookmarks().any(
          (b) => b.surahNumber == surahNumber && b.ayahNumber == ayahNumber);

  List<QuranAyahFavorite> getQuranAyahFavorites() {
    final raw = _prefs.getString('quran_ayah_favorites');
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final favorites = <String, QuranAyahFavorite>{};
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final favorite = QuranAyahFavorite.fromJson(item);
        if (favorite.surahNumber >= 1 &&
            favorite.surahNumber <= 114 &&
            favorite.ayahNumber > 0 &&
            favorite.surahName.trim().isNotEmpty &&
            favorite.arabic.trim().isNotEmpty) {
          favorites[favorite.id] = favorite;
        }
      }
      return favorites.values.toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveQuranAyahFavorite(QuranAyahFavorite favorite) async {
    final favorites = {
      for (final item in getQuranAyahFavorites()) item.id: item,
    };
    favorites[favorite.id] = favorite;
    await _prefs.setString(
      'quran_ayah_favorites',
      jsonEncode(favorites.values.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> removeQuranAyahFavorite(String id) async {
    final favorites = getQuranAyahFavorites()
      ..removeWhere((favorite) => favorite.id == id);
    await _prefs.setString(
      'quran_ayah_favorites',
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
  }

  bool isQuranAyahFavorite(int surahNumber, int ayahNumber) =>
      getQuranAyahFavorites().any((favorite) =>
          favorite.surahNumber == surahNumber &&
          favorite.ayahNumber == ayahNumber);

  double get quranFontSize => _prefs.getDouble('quran_font_size') ?? 26.0;
  Future<void> setQuranFontSize(double size) =>
      _prefs.setDouble('quran_font_size', size);

  bool get showQuranTranslation =>
      _prefs.getBool('quran_show_translation') ?? true;
  Future<void> setShowQuranTranslation(bool v) =>
      _prefs.setBool('quran_show_translation', v);

  int get lastMushafPage =>
      (_prefs.getInt('quran_last_mushaf_page') ?? 1).clamp(1, 604);

  Future<void> setLastMushafPage(int page) {
    if (page < 1 || page > 604) {
      throw ArgumentError.value(page, 'page', 'Mushaf page must be 1–604.');
    }
    return _prefs.setInt('quran_last_mushaf_page', page);
  }

  List<AyahItem>? getCachedSurah(int surahNumber) {
    final raw = _prefs.getString('surah_cache_$surahNumber');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AyahItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> removeCachedSurah(int surahNumber) =>
      _prefs.remove('surah_cache_$surahNumber');

  Future<void> cacheSurah(int surahNumber, List<AyahItem> ayahs) {
    final encoded = jsonEncode(ayahs.map((e) => e.toJson()).toList());
    return _prefs.setString('surah_cache_$surahNumber', encoded);
  }

  // 90-Day Challenge
  Set<int> getCompletedChallengeDays() {
    return (_prefs.getStringList('jabra_challenge') ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toSet();
  }

  Future<void> setCompletedChallengeDays(Set<int> days) {
    return _prefs.setStringList(
      'jabra_challenge',
      days.map((e) => e.toString()).toList(),
    );
  }

  DateTime? getChallengeStartDate() {
    final s = _prefs.getString('challenge_start');
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> setChallengeStartDate(DateTime date) =>
      _prefs.setString('challenge_start', date.toIso8601String());

  Future<void> clearChallenge() async {
    await _prefs.remove('jabra_challenge');
    await _prefs.remove('challenge_start');
    await _prefs.remove('challenge_habits_${dateKey(DateTime.now())}');
  }

  Set<int> getTodayChallengeHabits() {
    final raw =
        _prefs.getStringList('challenge_habits_${dateKey(DateTime.now())}') ??
            [];
    return raw.map((e) => int.tryParse(e) ?? -1).where((e) => e >= 0).toSet();
  }

  Future<void> setTodayChallengeHabits(Set<int> indices) {
    return _prefs.setStringList(
      'challenge_habits_${dateKey(DateTime.now())}',
      indices.map((e) => e.toString()).toList(),
    );
  }
}
