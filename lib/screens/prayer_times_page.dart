import 'dart:async';

import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/hijri_utils.dart';
import '../widgets/common_widgets.dart';
import 'prayer_tracker_page.dart';

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration diff) {
    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    return '${h}saac ${m}daq';
  }

  Future<void> _pickCity() async {
    final current = StorageService.instance.cityId;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return RadioGroup<String>(
          groupValue: current,
          onChanged: (val) async {
            if (val == null) return;
            await StorageService.instance.setCityId(val);
            await NotificationService.instance.rescheduleAllFromSettings();
            if (ctx.mounted) Navigator.pop(ctx);
            if (mounted) setState(() {});
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              const ListTile(
                title: Text(
                  'Dooro Magaalada',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              for (final c in cityLocations)
                RadioListTile<String>(
                  value: c.id,
                  title: Text('${c.name}, ${c.country}'),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = PrayerService.instance.getCurrentCity();
    final entries = PrayerService.instance.getEntries();
    final nextPrayer = PrayerService.instance.getNextPrayer();
    final remaining = nextPrayer.time.difference(DateTime.now());
    final h = hijriDate(
      mogadishuCalendarDate(),
      adjustment: StorageService.instance.hijriDateAdjustment,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Waqtiyada Salaadda (Adan)'),
        actions: [
          IconButton(
            tooltip: 'Diiwaanka Salaadda',
            icon: const Icon(Icons.checklist_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PrayerTrackerPage(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.location_on_rounded),
            tooltip: 'Dooro Magaalada',
            onPressed: _pickCity,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [darkGreen, emerald],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: gold, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '${city.name}, ${city.country}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: _pickCity,
                      child: const Text(
                        'Beddel',
                        style: TextStyle(color: gold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Salaadda Xigta',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      nextPrayer.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      fmtTime(nextPrayer.time),
                      style: const TextStyle(
                        color: gold,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Waxaa hadhay: ${_formatCountdown(remaining.isNegative ? Duration.zero : remaining)} • ${hijriText(h)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SectionTitle('Jadwalka Salaadaha Maanta'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  Builder(
                    builder: (context) {
                      final e = entries[i];
                      final isNext = e.key == nextPrayer.key;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Icon(
                              e.isAdhanPrayer
                                  ? Icons.mosque_rounded
                                  : Icons.wb_sunny_outlined,
                              color: isNext ? gold : accentColor(context),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                e.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isNext
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: inkColor(context),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isNext
                                    ? gold.withValues(alpha: 0.28)
                                    : accentColor(context)
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                fmtTime(e.time),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: inkColor(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Icon(Icons.notifications_active_rounded,
                    color: accentColor(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    StorageService.instance.adanNotifEnabled
                        ? 'Ogeysiiska Aadaanka waa shidan yahay (waad ka beddeli kartaa Settings).'
                        : 'Ogeysiiska Aadaanka waa dansan yahay (ka shid Settings).',
                    style: TextStyle(fontSize: 13, color: subColor(context)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
