import 'package:adhan/adhan.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import 'storage_service.dart';

class PrayerEntry {
  final String key;
  final String name;
  final DateTime time;
  final bool isAdhanPrayer;

  const PrayerEntry({
    required this.key,
    required this.name,
    required this.time,
    this.isAdhanPrayer = true,
  });
}

class PrayerService {
  PrayerService._();
  static final PrayerService instance = PrayerService._();

  CityLocation getCurrentCity() {
    final id = StorageService.instance.cityId;
    return cityLocations.firstWhere(
      (c) => c.id == id,
      orElse: () => cityLocations.first,
    );
  }

  CalculationParameters _getParams() {
    final method = StorageService.instance.calcMethod;
    CalculationParameters params;
    switch (method) {
      case 'umm_al_qura':
        params = CalculationMethod.umm_al_qura.getParameters();
        break;
      case 'egyptian':
        params = CalculationMethod.egyptian.getParameters();
        break;
      case 'karachi':
        params = CalculationMethod.karachi.getParameters();
        break;
      case 'isna':
        params = CalculationMethod.north_america.getParameters();
        break;
      case 'mwl':
      default:
        params = CalculationMethod.muslim_world_league.getParameters();
        break;
    }
    params.madhab =
        StorageService.instance.hanafiAsr ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  PrayerTimes getPrayerTimes([DateTime? date]) {
    final city = getCurrentCity();
    final coords = Coordinates(city.latitude, city.longitude);
    final d = date ?? DateTime.now();
    return PrayerTimes(
      coords,
      DateComponents(d.year, d.month, d.day),
      _getParams(),
    );
  }

  List<PrayerEntry> getEntries([DateTime? date]) {
    final pt = getPrayerTimes(date);
    return [
      PrayerEntry(key: 'fajr', name: 'Subax (Fajr)', time: pt.fajr),
      PrayerEntry(
        key: 'sunrise',
        name: 'Qorrax-soo-bax',
        time: pt.sunrise,
        isAdhanPrayer: false,
      ),
      PrayerEntry(key: 'dhuhr', name: 'Duhur', time: pt.dhuhr),
      PrayerEntry(key: 'asr', name: 'Casar', time: pt.asr),
      PrayerEntry(key: 'maghrib', name: 'Maqrib', time: pt.maghrib),
      PrayerEntry(key: 'isha', name: 'Cishe', time: pt.isha),
    ];
  }

  PrayerEntry getNextPrayer() {
    final now = DateTime.now();
    final today = getEntries(now).where((e) => e.isAdhanPrayer).toList();
    for (final entry in today) {
      if (entry.time.isAfter(now)) {
        return entry;
      }
    }
    final tomorrow = getEntries(now.add(const Duration(days: 1)))
        .where((e) => e.isAdhanPrayer)
        .first;
    return tomorrow;
  }

  static String methodLabel(String method) {
    switch (method) {
      case 'umm_al_qura':
        return 'Umm al-Qura (Makkah)';
      case 'egyptian':
        return 'Egyptian General Authority';
      case 'karachi':
        return 'University of Karachi';
      case 'isna':
        return 'ISNA (North America)';
      case 'mwl':
      default:
        return 'Muslim World League';
    }
  }
}
