import 'package:flutter/material.dart';

import '../data/adhkar_data.dart';
import '../models/islamic_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AdhkarPage extends StatefulWidget {
  const AdhkarPage({super.key});

  @override
  State<AdhkarPage> createState() => _AdhkarPageState();
}

class _AdhkarPageState extends State<AdhkarPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    final isMorning = DateTime.now().hour < 15;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: isMorning ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adkaar Sabax & Masaa'),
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: gold,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.wb_sunny_rounded), text: 'Subax (Sabax)'),
            Tab(icon: Icon(Icons.nights_stay_rounded), text: 'Fiid (Masaa)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AdhkarList(items: morningAdhkar, favoritesOnly: _favoritesOnly),
          _AdhkarList(items: eveningAdhkar, favoritesOnly: _favoritesOnly),
        ],
      ),
    );
  }
}

class _AdhkarList extends StatefulWidget {
  final List<AdhkarItem> items;
  final bool favoritesOnly;

  const _AdhkarList({required this.items, required this.favoritesOnly});

  @override
  State<_AdhkarList> createState() => _AdhkarListState();
}

class _AdhkarListState extends State<_AdhkarList> {
  String _query = '';

  Future<void> _tapItem(AdhkarItem item) async {
    final current = StorageService.instance.getAdhkarProgress(item.id);
    if (current >= item.count) return;
    final next = current + 1;
    haptic(next == item.count);
    await StorageService.instance.setAdhkarProgress(item.id, next);
    if (mounted) setState(() {});
  }

  Future<void> _resetItem(AdhkarItem item) async {
    haptic();
    await StorageService.instance.setAdhkarProgress(item.id, 0);
    if (mounted) setState(() {});
  }

  Future<void> _toggleFavorite(AdhkarItem item) async {
    final favorites = StorageService.instance.getFavoriteAdhkarIds();
    if (!favorites.add(item.id)) favorites.remove(item.id);
    await StorageService.instance.setFavoriteAdhkarIds(favorites);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final favorites = StorageService.instance.getFavoriteAdhkarIds();
    final visibleItems = widget.items.where((item) {
      final matchesFavorite =
          !widget.favoritesOnly || favorites.contains(item.id);
      final query = _query.toLowerCase();
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.arabic.contains(_query) ||
          item.translit.toLowerCase().contains(query) ||
          item.meaning.toLowerCase().contains(query);
      return matchesFavorite && matchesQuery;
    }).toList();
    final completedCount = visibleItems
        .where(
            (e) => StorageService.instance.getAdhkarProgress(e.id) >= e.count)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Raadi adhkaar',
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
        AppCard(
          child: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: accentColor(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Dhammaaday: $completedCount / ${visibleItems.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: inkColor(context),
                  ),
                ),
              ),
              Text(
                'Taabo kaarka si aad u tiriso',
                style: TextStyle(fontSize: 12, color: subColor(context)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (visibleItems.isEmpty)
          Padding(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Text(
                widget.favoritesOnly
                    ? 'Weli adhkaar aad calaamadisay ma jiraan.'
                    : 'Natiijo lama helin.',
                textAlign: TextAlign.center,
                style: TextStyle(color: subColor(context)),
              ),
            ),
          ),
        for (final item in visibleItems) ...[
          Builder(
            builder: (context) {
              final current =
                  StorageService.instance.getAdhkarProgress(item.id);
              final done = current >= item.count;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: () => _tapItem(item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: inkColor(context),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: favorites.contains(item.id)
                                ? 'Ka saar kuwa la jecel yahay'
                                : 'Ku dar kuwa la jecel yahay',
                            onPressed: () => _toggleFavorite(item),
                            icon: Icon(
                              favorites.contains(item.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: favorites.contains(item.id)
                                  ? Colors.redAccent
                                  : subColor(context),
                            ),
                          ),
                          InkWell(
                            onLongPress: () => _resetItem(item),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: done
                                    ? emerald.withValues(alpha: 0.2)
                                    : gold.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                done
                                    ? '✓ $current/${item.count}'
                                    : '$current/${item.count}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: done ? emerald : inkColor(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.arabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.9,
                          color: inkColor(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.translit,
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: accentColor(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.meaning,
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
                          fontSize: 11,
                          color: subColor(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: item.count <= 0
                            ? 0
                            : (current / item.count).clamp(0.0, 1.0),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _resetItem(item),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Dib u bilow tirinta'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
