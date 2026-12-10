import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'quran_bookmarks_page.dart';
import 'mushaf_reader_page.dart';
import 'quran_search_page.dart';
import 'surah_detail_page.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String _query = '';
  late int _lastRead;
  late int _lastReadAyah;
  late int _lastMushafPage;

  @override
  void initState() {
    super.initState();
    _lastRead = StorageService.instance.lastReadSurah;
    _lastReadAyah = StorageService.instance.lastReadAyah;
    _lastMushafPage = StorageService.instance.lastMushafPage;
  }

  Future<void> _openSurah(SurahInfo surah, {int? ayahNumber}) async {
    haptic();
    final targetAyah = ayahNumber ?? 1;
    await StorageService.instance.setLastReadPosition(surah.number, targetAyah);
    if (!mounted) return;
    setState(() {
      _lastRead = surah.number;
      _lastReadAyah = targetAyah;
    });
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailPage(
          surah: surah,
          initialAyahNumber: targetAyah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lastSurah = surahList.firstWhere(
      (s) => s.number == _lastRead,
      orElse: () => surahList.first,
    );

    final filtered = surahList.where((s) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.arabicName.contains(q) ||
          s.number.toString() == q;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quraanka Kariimka'),
        actions: [
          IconButton(
            tooltip: 'Raadi aayado',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuranSearchPage(
                  onOpenResult: (surahNumber, ayahNumber) => _openSurah(
                    surahList[surahNumber - 1],
                    ayahNumber: ayahNumber,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Aayadaha la kaydiyey',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuranBookmarksPage(
                  onOpenBookmark: (surahNumber, ayahNumber) {
                    Navigator.pop(context);
                    _openSurah(
                      surahList[surahNumber - 1],
                      ayahNumber: ayahNumber,
                    );
                  },
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Fur Mushafka Madiina',
            icon: const Icon(Icons.auto_stories_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MushafReaderPage(initialPage: _lastMushafPage),
              ),
            ).then((_) {
              if (mounted) {
                setState(() =>
                    _lastMushafPage = StorageService.instance.lastMushafPage);
              }
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              children: [
                // Last read banner
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [darkGreen, emerald],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ListTile(
                    onTap: () => _openSurah(
                      lastSurah,
                      ayahNumber: _lastReadAyah,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.bookmark_rounded, color: gold),
                    ),
                    title: const Text(
                      'Halkii aad maraysay',
                      style: TextStyle(color: gold, fontSize: 12),
                    ),
                    subtitle: Text(
                      '${lastSurah.number}. ${lastSurah.name} • Aayadda $_lastReadAyah',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Raadi suurad (magac ama lambar)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: cardColor(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final s = filtered[index];
                return AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () => _openSurah(s),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accentColor(context).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${s.number}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: accentColor(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: inkColor(context),
                              ),
                            ),
                            Text(
                              '${s.revelationType} • ${s.ayahs} Aayadood',
                              style: TextStyle(
                                fontSize: 12,
                                color: subColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        s.arabicName,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: accentColor(context),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
