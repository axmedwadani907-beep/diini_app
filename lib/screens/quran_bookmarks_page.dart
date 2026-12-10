import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class QuranBookmarksPage extends StatefulWidget {
  final void Function(int surahNumber, int? ayahNumber) onOpenBookmark;

  const QuranBookmarksPage({
    super.key,
    required this.onOpenBookmark,
  });

  @override
  State<QuranBookmarksPage> createState() => _QuranBookmarksPageState();
}

class _QuranBookmarksPageState extends State<QuranBookmarksPage> {
  void _remove(QuranBookmark bookmark) async {
    await StorageService.instance.removeQuranBookmark(bookmark.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = StorageService.instance.getQuranBookmarks();
    return Scaffold(
      appBar: AppBar(title: const Text('Aayadaha la kaydiyey')),
      body: bookmarks.isEmpty
          ? Center(
              child: Text(
                'Weli wax bookmark ah ma lihid.',
                style: TextStyle(color: subColor(context)),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bookmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final bookmark = bookmarks[index];
                final surah = surahList[bookmark.surahNumber - 1];
                return AppCard(
                  onTap: () => widget.onOpenBookmark(
                    bookmark.surahNumber,
                    bookmark.ayahNumber,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bookmark_rounded, color: accentColor(context)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bookmark.ayahNumber == null
                                  ? '${surah.number}. ${surah.name} (Suurad)'
                                  : '${surah.number}:${bookmark.ayahNumber} • ${surah.name}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: inkColor(context),
                              ),
                            ),
                            if (bookmark.note.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(bookmark.note,
                                  style: TextStyle(color: subColor(context))),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ka saar bookmark-ka',
                        onPressed: () => _remove(bookmark),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
