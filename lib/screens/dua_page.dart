import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class DuaPage extends StatefulWidget {
  const DuaPage({super.key});

  @override
  State<DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<DuaPage> {
  String _selectedCategory = 'Dhammaan';
  String _query = '';
  bool _favoritesOnly = false;

  String _key(Dua dua) => '${dua.category}|${dua.arabic}';

  String _shareText(Dua dua) =>
      '${dua.category}\n${dua.arabic}\n${dua.translit}\n${dua.meaning}\n\nTixraac lama kaydin; nuxurkani wuxuu u baahan yahay dib-u-eegis.';

  Future<void> _copy(Dua dua) async {
    await Clipboard.setData(ClipboardData(text: _shareText(dua)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ducada waa la koobiyey'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _share(Dua dua) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      title: 'Ducada',
      text: _shareText(dua),
      sharePositionOrigin:
          box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  Future<void> _toggleFavorite(Dua dua) async {
    final favorites = StorageService.instance.getFavoriteDuaKeys();
    final key = _key(dua);
    if (!favorites.add(key)) favorites.remove(key);
    await StorageService.instance.setFavoriteDuaKeys(favorites);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final favorites = StorageService.instance.getFavoriteDuaKeys();
    final categories = [
      'Dhammaan',
      ...{for (final dua in duas) dua.category}
    ];
    final query = _query.toLowerCase();
    final filtered = duas.where((dua) {
      final categoryMatches =
          _selectedCategory == 'Dhammaan' || dua.category == _selectedCategory;
      final favoriteMatches = !_favoritesOnly || favorites.contains(_key(dua));
      final queryMatches = query.isEmpty ||
          dua.category.toLowerCase().contains(query) ||
          dua.arabic.contains(_query) ||
          dua.translit.toLowerCase().contains(query) ||
          dua.meaning.toLowerCase().contains(query);
      return categoryMatches && favoriteMatches && queryMatches;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ducooyin'),
        actions: [
          IconButton(
            tooltip:
                _favoritesOnly ? 'Tus dhammaan' : 'Tus kuwa la jecel yahay',
            icon: Icon(_favoritesOnly
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Raadi duco',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: cardColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return ChoiceChip(
                  label: Text(cat),
                  selected: cat == _selectedCategory,
                  selectedColor: gold.withValues(alpha: 0.35),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _favoritesOnly && favorites.isEmpty
                          ? 'Weli duco aad calaamadisay ma jirto.'
                          : 'Natiijo lama helin.',
                      style: TextStyle(color: subColor(context)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final dua = filtered[index];
                      final isFavorite = favorites.contains(_key(dua));
                      return AppCard(
                        onTap: () => _copy(dua),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: gold.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    dua.category,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: inkColor(context),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: isFavorite
                                      ? 'Ka saar kuwa la jecel yahay'
                                      : 'Ku dar kuwa la jecel yahay',
                                  onPressed: () => _toggleFavorite(dua),
                                  icon: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: isFavorite
                                        ? Colors.redAccent
                                        : subColor(context),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'La wadaag',
                                  onPressed: () => _share(dua),
                                  icon: Icon(Icons.share_rounded,
                                      color: subColor(context)),
                                ),
                                Icon(Icons.copy_rounded,
                                    size: 16, color: subColor(context)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              dua.arabic,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 22,
                                height: 1.85,
                                color: inkColor(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dua.translit,
                              style: TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: accentColor(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dua.meaning,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: subColor(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tixraac lama kaydin; nuxurkani wuxuu u baahan yahay dib-u-eegis.',
                              style: TextStyle(
                                  fontSize: 11, color: subColor(context)),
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
