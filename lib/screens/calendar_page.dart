import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../utils/hijri_utils.dart';
import '../widgets/common_widgets.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  @override
  Widget build(BuildContext context) {
    final now = mogadishuCalendarDate();
    final adjustment = StorageService.instance.hijriDateAdjustment;
    final h = hijriDate(now, adjustment: adjustment);
    final upcoming = upcomingEvents(count: 6, adjustment: adjustment);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taariikhda Hijriga'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Hagaaji taariikhda bisha',
            initialValue: adjustment,
            onSelected: (value) async {
              await StorageService.instance.setHijriDateAdjustment(value);
              if (mounted) setState(() {});
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: -1, child: Text('Hal maalin dib u dhig (−1)')),
              PopupMenuItem(value: 0, child: Text('Xisaabta caadiga ah (0)')),
              PopupMenuItem(
                  value: 1, child: Text('Hal maalin hore u dhig (+1)')),
            ],
            icon: const Icon(Icons.tune_rounded),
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
                const Text(
                  'Taariikhda Maanta',
                  style: TextStyle(color: gold, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  hijriText(h),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  fmtDate(now),
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hagaajinta: ${adjustment > 0 ? '+' : ''}$adjustment maalin',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SectionTitle('Dhacdooyinka Islaamka ee Soo Socda'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < upcoming.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.event_rounded, color: accentColor(context)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                upcoming[i].event.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: inkColor(context),
                                ),
                              ),
                              Text(
                                '${hijriText(hijriDate(upcoming[i].date, adjustment: adjustment))} • ${fmtDate(upcoming[i].date)}',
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
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: gold.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(14),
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
          const SizedBox(height: 10),
          Text(
            'Fiiro gaar ah: Taariikhda Hijrigu waa qiyaas xisaabeed; waxay ku kala duwan tahay aragtida bisha.',
            style: TextStyle(fontSize: 12, color: subColor(context)),
          ),
        ],
      ),
    );
  }
}
