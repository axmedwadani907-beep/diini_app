import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/quran_media_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class QuranSearchPage extends StatefulWidget {
  final void Function(int surahNumber, int ayahNumber) onOpenResult;

  const QuranSearchPage({super.key, required this.onOpenResult});

  @override
  State<QuranSearchPage> createState() => _QuranSearchPageState();
}

class _QuranSearchPageState extends State<QuranSearchPage> {
  final _controller = TextEditingController();
  String _edition = 'so.abduh';
  List<QuranSearchResult> _results = [];
  bool _loading = false;
  bool _searched = false;
  String? _error;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _searched = true;
    });
    try {
      final results = await QuranMediaService.instance.search(query, _edition);
      if (mounted) setState(() => _results = results);
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Raadinta waxay u baahan tahay internet. Suradaha hore loo kaydiyey waad akhrin kartaa offline.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Raadinta Quraanka')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  textDirection:
                      _edition == 'quran-uthmani' ? TextDirection.rtl : null,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: _edition == 'quran-uthmani'
                        ? 'Raadi eray Carabi ah'
                        : 'Raadi turjumaadda Soomaaliga',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Raadi',
                      onPressed: _search,
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
                    filled: true,
                    fillColor: cardColor(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'so.abduh',
                      label: Text('Soomaali'),
                      icon: Icon(Icons.translate_rounded),
                    ),
                    ButtonSegment(
                      value: 'quran-uthmani',
                      label: Text('Carabi'),
                      icon: Icon(Icons.language_rounded),
                    ),
                  ],
                  selected: {_edition},
                  onSelectionChanged: (values) {
                    setState(() {
                      _edition = values.first;
                      _searched = false;
                      _results = [];
                      _error = null;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!, textAlign: TextAlign.center))
                    : !_searched
                        ? Center(
                            child: Text(
                              'Geli eray aad ka raadinayso Quraanka.',
                              style: TextStyle(color: subColor(context)),
                            ),
                          )
                        : _results.isEmpty
                            ? Center(
                                child: Text(
                                  'Wax natiijo ah lama helin.',
                                  style: TextStyle(color: subColor(context)),
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                itemCount: _results.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final result = _results[index];
                                  final surah =
                                      surahList[result.surahNumber - 1];
                                  return AppCard(
                                    onTap: () => widget.onOpenResult(
                                      result.surahNumber,
                                      result.ayahNumber,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          '${surah.number}. ${surah.name} • ${result.ayahNumber}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: accentColor(context),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          result.text,
                                          textDirection:
                                              _edition == 'quran-uthmani'
                                                  ? TextDirection.rtl
                                                  : null,
                                          style: TextStyle(
                                            fontSize:
                                                _edition == 'quran-uthmani'
                                                    ? 22
                                                    : 15,
                                            height: 1.7,
                                            color: inkColor(context),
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
