import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PrayerTrackerPage extends StatefulWidget {
  const PrayerTrackerPage({super.key});

  @override
  State<PrayerTrackerPage> createState() => _PrayerTrackerPageState();
}

class _PrayerTrackerPageState extends State<PrayerTrackerPage> {
  static const _prayers = <(String, String, IconData)>[
    ('fajr', 'Subax (Fajr)', Icons.wb_twilight_rounded),
    ('dhuhr', 'Duhur', Icons.wb_sunny_rounded),
    ('asr', 'Casar', Icons.sunny_snowing),
    ('maghrib', 'Maqrib', Icons.wb_twilight_rounded),
    ('isha', 'Cishe', Icons.nights_stay_rounded),
  ];

  DateTime _date = DateUtils.dateOnly(DateTime.now());

  DateTime _weekStart(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - 1));

  int _completedBetween(DateTime start, DateTime end) => StorageService.instance
      .getPrayerRecordsBetween(start, end)
      .values
      .fold(0, (sum, prayers) => sum + prayers.length);

  Future<void> _changeDay(int offset) async {
    final next = DateUtils.dateOnly(_date.add(Duration(days: offset)));
    if (next.isAfter(DateUtils.dateOnly(DateTime.now()))) return;
    setState(() => _date = next);
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (selected != null && mounted) {
      setState(() => _date = DateUtils.dateOnly(selected));
    }
  }

  String _dateLabel(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final completed = StorageService.instance.getPrayerCompletions(_date);
    final weekStart = _weekStart(_date);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final monthStart = DateTime(_date.year, _date.month);
    final today = DateUtils.dateOnly(DateTime.now());
    final canGoNext = _date.isBefore(today);

    return Scaffold(
      appBar: AppBar(title: const Text('Diiwaanka Salaadda')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          AppCard(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Maalintii hore',
                  onPressed: () => _changeDay(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(
                      _date == today
                          ? 'Maanta • ${_dateLabel(_date)}'
                          : _dateLabel(_date),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Maalinta xigta',
                  onPressed: canGoNext ? () => _changeDay(1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Horumarka maalinta',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: inkColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: completed.length / 5),
                const SizedBox(height: 8),
                Text(
                    '${completed.length} ka mid ah 5 salaadood ayaa la calaamadeeyey'),
              ],
            ),
          ),
          const SectionTitle('Salaadaha'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < _prayers.length; index++) ...[
                  if (index > 0) const Divider(height: 1),
                  Builder(builder: (context) {
                    final (key, label, icon) = _prayers[index];
                    final isCompleted = completed.contains(key);
                    return CheckboxListTile(
                      value: isCompleted,
                      controlAffinity: ListTileControlAffinity.trailing,
                      secondary: Icon(icon, color: accentColor(context)),
                      title: Text(label),
                      onChanged: (value) async {
                        await StorageService.instance.setPrayerCompleted(
                          _date,
                          key,
                          value ?? false,
                        );
                        if (mounted) setState(() {});
                      },
                    );
                  }),
                ],
              ],
            ),
          ),
          const SectionTitle('Dulmar'),
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  context,
                  '7 maalmood',
                  _completedBetween(weekStart, weekEnd),
                  '35',
                  Icons.view_week_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _summaryCard(
                  context,
                  'Bishan',
                  _completedBetween(monthStart, _date),
                  '${_date.day * 5}',
                  Icons.calendar_month_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Diiwaankan adiga ayuu kuu gaar yahay. Maalmaha aan waxba lagu qorin lama fasirayo.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: subColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context, String title, int completed,
      String total, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor(context)),
          const SizedBox(height: 8),
          Text('$completed / $total',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: inkColor(context),
              )),
          Text(title, style: TextStyle(color: subColor(context))),
        ],
      ),
    );
  }
}
