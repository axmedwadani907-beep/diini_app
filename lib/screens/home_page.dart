import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../services/prayer_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/hijri_utils.dart';
import '../widgets/common_widgets.dart';
import 'calendar_page.dart';
import 'dua_page.dart';
import 'settings_page.dart';
import 'tasbih_page.dart';
import 'qibla_page.dart';
import 'islamic_knowledge_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const HomePage({super.key, required this.onNavigate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int todayDhikr = 0;
  int daysDone = 0;
  int streak = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final storage = StorageService.instance;
    final done = storage.getCompletedChallengeDays();
    final start = storage.getChallengeStartDate();
    setState(() {
      todayDhikr = storage.getTodayDhikrCount();
      daysDone = done.length;
      streak = computeStreak(done, start);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final adjustment = StorageService.instance.hijriDateAdjustment;
    final h = hijriDate(mogadishuCalendarDate(now), adjustment: adjustment);
    final doy = dayOfYear(now);
    final verse = verses[doy % verses.length];
    final dhikrOfDay = dhikrs[doy % dhikrs.length];
    final upcoming = upcomingEvents(adjustment: adjustment);
    final nextPrayer = PrayerService.instance.getNextPrayer();
    final city = PrayerService.instance.getCurrentCity();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'JABRA',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 4),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Taariikhda Hijriga',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarPage()),
              ).then((_) {
                if (mounted) setState(() {});
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Dejinta',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
              _load();
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            // ---------- HERO ----------
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [darkGreen, emerald],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: emerald.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  children: [
                    Positioned(
                      right: -24,
                      top: -24,
                      child: Icon(
                        Icons.mosque,
                        size: 160,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            greeting(),
                            style: const TextStyle(color: gold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Assalaamu Calaykum',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(color: Colors.white, fontSize: 22),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chip(Icons.nights_stay_rounded, hijriText(h)),
                              _chip(Icons.today_rounded, fmtDate(now)),
                              _chip(
                                Icons.mosque_rounded,
                                '${nextPrayer.name} • ${fmtTime(nextPrayer.time)} (${city.name})',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- STATS ----------
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.touch_app_rounded,
                    value: '$todayDhikr',
                    label: 'Dhikr maanta',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '$streak',
                    label: 'Maalmo isku xigta',
                    color: const Color(0xFFE67E22),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.emoji_events_rounded,
                    value: '$daysDone/90',
                    label: 'Challenge',
                    color: gold,
                  ),
                ),
              ],
            ),

            // ---------- VERSE ----------
            const SectionTitle('Aayadda Maanta'),
            AppCard(
              child: Column(
                children: [
                  Icon(Icons.format_quote_rounded,
                      color: gold.withValues(alpha: 0.9), size: 30),
                  Text(
                    verse.arabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.9,
                      color: inkColor(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    verse.meaning,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: subColor(context), height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    verse.ref,
                    style: TextStyle(
                      color: accentColor(context),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // ---------- DHIKR OF THE DAY ----------
            const SectionTitle('Dhikr-ka Maanta'),
            AppCard(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TasbihPage()),
                );
                _load();
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dhikrOfDay.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: inkColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dhikrOfDay.meaning,
                          style: TextStyle(
                            fontSize: 12,
                            color: subColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    dhikrOfDay.arabic,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontSize: 20, color: accentColor(context)),
                  ),
                ],
              ),
            ),

            // ---------- QUICK ACTIONS ----------
            const SectionTitle('Sahan Degdeg ah'),
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth < 320
                    ? 1
                    : constraints.maxWidth >= 680
                        ? 3
                        : 2;
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 130 * textScale + 26,
                  children: [
                    ActionTile(
                      icon: Icons.menu_book_rounded,
                      title: 'Quraanka Kariimka',
                      subtitle: '114 Suuradood & Somali',
                      onTap: () => widget.onNavigate(1),
                    ),
                    ActionTile(
                      icon: Icons.access_time_filled_rounded,
                      title: 'Waqtiyada Salaadda',
                      subtitle: 'Aadaan & xusuusin',
                      onTap: () => widget.onNavigate(2),
                    ),
                    ActionTile(
                      icon: Icons.wb_twilight_rounded,
                      title: 'Adkaar Sabax & Masaa',
                      subtitle: 'Subaxda & Fiidka',
                      onTap: () => widget.onNavigate(3),
                    ),
                    ActionTile(
                      icon: Icons.touch_app_rounded,
                      title: 'Tasbiix',
                      subtitle: 'Tirso dhikr-kaaga',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TasbihPage()),
                        );
                        _load();
                      },
                    ),
                    ActionTile(
                      icon: Icons.volunteer_activism,
                      title: 'Ducooyin',
                      subtitle: 'Ducooyin maalinle ah',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DuaPage()),
                        );
                      },
                    ),
                    ActionTile(
                      icon: Icons.calendar_month_rounded,
                      title: 'Taariikhda',
                      subtitle: 'Hijri & dhacdooyin',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CalendarPage()),
                        );
                      },
                    ),
                    ActionTile(
                      icon: Icons.explore_rounded,
                      title: 'Qiblada',
                      subtitle: 'Jihada Kacbada',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QiblaPage()),
                        );
                      },
                    ),
                    ActionTile(
                      icon: Icons.school_rounded,
                      title: 'Barashada Islaamka',
                      subtitle: 'Qur’aan, qisooyin & su’aalo',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const IslamicKnowledgePage(),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),

            // ---------- UPCOMING EVENTS ----------
            if (upcoming.isNotEmpty) ...[
              const SectionTitle('Dhacdooyinka Soo Socda'),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < upcoming.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Icon(Icons.event_rounded,
                                color: accentColor(context), size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    upcoming[i].event.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: inkColor(context),
                                    ),
                                  ),
                                  Text(
                                    fmtDate(upcoming[i].date),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: subColor(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                daysAwayText(upcoming[i].daysAway),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: inkColor(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Taariikhdu waa qiyaas; waxay ku kala duwan tahay aragtida bisha.',
                style: TextStyle(fontSize: 11, color: subColor(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: gold, size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              softWrap: true,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
