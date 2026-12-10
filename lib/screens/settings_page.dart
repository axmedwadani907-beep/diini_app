import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _storage = StorageService.instance;

  Future<void> _updateNotifications() async {
    await NotificationService.instance.rescheduleAllFromSettings();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final city = PrayerService.instance.getCurrentCity();
    final methods = ['mwl', 'umm_al_qura', 'egyptian', 'karachi', 'isna'];

    return Scaffold(
      appBar: AppBar(title: const Text('Dejinta (Settings)')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          const SectionTitle('Muuqaalka & Dareenka'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Habka Madow (Dark Mode)'),
                  secondary: const Icon(Icons.dark_mode_rounded),
                  value: themeNotifier.value == ThemeMode.dark,
                  onChanged: (v) async {
                    themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light;
                    await _storage.setDarkMode(v);
                    setState(() {});
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Gariirka (Haptics)'),
                  secondary: const Icon(Icons.vibration_rounded),
                  value: hapticsNotifier.value,
                  onChanged: (v) async {
                    hapticsNotifier.value = v;
                    await _storage.setHapticsEnabled(v);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SectionTitle('Ogeysiisyada (Notifications)'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Ogeysiiska Aadaanka (5 Salaadood)'),
                  subtitle: Text('Magaalada: ${city.name}'),
                  secondary: const Icon(Icons.mosque_rounded),
                  value: _storage.adanNotifEnabled,
                  onChanged: (v) async {
                    if (v &&
                        !await NotificationService.instance
                            .requestNotificationPermission()) {
                      return;
                    }
                    await _storage.setAdanNotifEnabled(v);
                    await _updateNotifications();
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Adkaar Sabax & Masaa'),
                  subtitle: const Text('Subax 05:30 AM • Fiid 05:30 PM'),
                  secondary: const Icon(Icons.wb_twilight_rounded),
                  value: _storage.adhkarNotifEnabled,
                  onChanged: (v) async {
                    if (v &&
                        !await NotificationService.instance
                            .requestNotificationPermission()) {
                      return;
                    }
                    await _storage.setAdhkarNotifEnabled(v);
                    await _updateNotifications();
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Xusuusinta 90 Maalin Challenge'),
                  subtitle: const Text('Maalin kasta 08:00 PM'),
                  secondary: const Icon(Icons.flag_rounded),
                  value: _storage.challengeNotifEnabled,
                  onChanged: (v) async {
                    if (v &&
                        !await NotificationService.instance
                            .requestNotificationPermission()) {
                      return;
                    }
                    await _storage.setChallengeNotifEnabled(v);
                    await _updateNotifications();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_rounded),
                  title: const Text('Tijaabi Ogeysiiska'),
                  subtitle: const Text('Dir ogeysiis tijaabo ah hadda'),
                  onTap: () async {
                    await NotificationService.instance.showTestNotification();
                  },
                ),
              ],
            ),
          ),
          const SectionTitle('Xisaabinta Salaadda'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: const Text('Magaalada'),
                  subtitle: Text('${city.name}, ${city.country}'),
                  trailing: DropdownButton<String>(
                    value: city.id,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final c in cityLocations)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (val) async {
                      if (val == null) return;
                      await _storage.setCityId(val);
                      await _updateNotifications();
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calculate_rounded),
                  title: const Text('Habka Xisaabinta'),
                  subtitle:
                      Text(PrayerService.methodLabel(_storage.calcMethod)),
                  trailing: DropdownButton<String>(
                    value: _storage.calcMethod,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final m in methods)
                        DropdownMenuItem(
                          value: m,
                          child: Text(m.toUpperCase()),
                        ),
                    ],
                    onChanged: (val) async {
                      if (val == null) return;
                      await _storage.setCalcMethod(val);
                      await _updateNotifications();
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Xisaabta Casarka Hanafi'),
                  subtitle: const Text(
                    'Dooro Hanafi ama xisaabta caadiga ah ee Casarka',
                  ),
                  secondary: const Icon(Icons.access_time_filled_rounded),
                  value: _storage.hanafiAsr,
                  onChanged: (value) async {
                    await _storage.setHanafiAsr(value);
                    await _updateNotifications();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
