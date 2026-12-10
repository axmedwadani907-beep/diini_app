import 'package:flutter/material.dart';

import '../data/islamic_data.dart';
import '../data/islamic_knowledge_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'surah_detail_page.dart';

class IslamicKnowledgePage extends StatefulWidget {
  const IslamicKnowledgePage({super.key});

  @override
  State<IslamicKnowledgePage> createState() => _IslamicKnowledgePageState();
}

class _IslamicKnowledgePageState extends State<IslamicKnowledgePage> {
  String _nameQuery = '';
  String _quizLevel = 'Bilow';
  Map<int, int> _answers = {};
  bool _submitted = false;

  Future<void> _openReading(int surahNumber, int ayahNumber) async {
    if (surahNumber < 1 || surahNumber > surahList.length) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailPage(
          surah: surahList[surahNumber - 1],
          initialAyahNumber: ayahNumber,
        ),
      ),
    );
  }

  Future<void> _toggleNameFavorite(String name) async {
    final names = StorageService.instance.getFavoriteKnowledgeNames();
    if (!names.add(name)) names.remove(name);
    await StorageService.instance.setFavoriteKnowledgeNames(names);
    if (mounted) setState(() {});
  }

  void _setLevel(String value) {
    setState(() {
      _quizLevel = value;
      _answers = {};
      _submitted = false;
    });
  }

  Future<void> _submitQuiz(List<KnowledgeQuestion> questions) async {
    if (_submitted || _answers.length != questions.length) return;
    final score = scoreKnowledgeQuiz(questions, _answers);
    await StorageService.instance.saveIslamicQuizAttempt(
      level: _quizLevel,
      score: score,
      total: questions.length,
    );
    if (mounted) setState(() => _submitted = true);
  }

  @override
  Widget build(BuildContext context) {
    final favoriteNames = StorageService.instance.getFavoriteKnowledgeNames();
    final query = _nameQuery.toLowerCase();
    final visibleNames = namesInAlHashr.where((name) {
      return name.arabic.contains(_nameQuery) ||
          name.transliteration.toLowerCase().contains(query) ||
          name.reference.toLowerCase().contains(query);
    }).toList();
    final questions = knowledgeQuiz[_quizLevel]!;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Barashada Islaamka'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Magacyada Allah'),
              Tab(text: 'Qisooyin'),
              Tab(text: 'Akhris'),
              Tab(text: 'Su’aalo'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              _namesTab(visibleNames, favoriteNames),
              _readingsTab(
                title: 'Qisooyinka Qur’aanka',
                note:
                    'Kuwani waa meelaha laga bilaabi karo akhriska Qur’aanka; ma aha taariikh nololeedyo dhammaystiran.',
                readings: prophetReadings,
              ),
              _readingsTab(
                title: 'Mawduucyo lagu akhristo Qur’aanka',
                note:
                    'Kaarku wuxuu ku furayaa aayadda iyo turjumaadda kaydsan. Casharrada fiqiga ee u baahan faahfaahin culimo dib ayaa loo diyaarinayaa.',
                readings: lessonReadings,
              ),
              _quizTab(questions),
            ],
          ),
        ),
      ),
    );
  }

  Widget _namesTab(List<QuranicName> names, Set<String> favorites) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        TextField(
          onChanged: (value) => setState(() => _nameQuery = value.trim()),
          decoration: InputDecoration(
            hintText: 'Raadi magac',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: cardColor(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _withCardSpacing(AppCard(
          child: Text(
            'Qaybtani waxay muujinaysaa magacyada ku jira Al-Hashr 59:22–24. Liisaska 99-ka magac ee la faafiyo way ku kala duwan yihiin tirinta iyo nisbaynta; halkan looma soo bandhigin liis dhammaystiran oo la isku raacsan yahay. Fur tixraaca si aad u aragto qoraalka Carabiga iyo turjumaadda Soomaaliga.',
            style: TextStyle(color: subColor(context), height: 1.45),
          ),
        )),
        const SectionTitle('Magacyada Qur’aanka ku xusan'),
        if (names.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Magac la raadinayo lama helin.'),
          ),
        for (final name in names)
          _withCardSpacing(AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onTap: () => _openReading(59, name.ayah),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.arabic,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 24,
                          color: accentColor(context),
                        ),
                      ),
                      Text(name.transliteration,
                          style: TextStyle(color: inkColor(context))),
                      Text(name.reference,
                          style: TextStyle(
                              fontSize: 12, color: subColor(context))),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: favorites.contains(name.transliteration)
                      ? 'Ka saar kuwa la jecel yahay'
                      : 'Ku dar kuwa la jecel yahay',
                  onPressed: () => _toggleNameFavorite(name.transliteration),
                  icon: Icon(
                    favorites.contains(name.transliteration)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: favorites.contains(name.transliteration)
                        ? Colors.redAccent
                        : subColor(context),
                  ),
                ),
              ],
            ),
          )),
      ],
    );
  }

  Widget _readingsTab({
    required String title,
    required String note,
    required List<QuranReading> readings,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _withCardSpacing(AppCard(
          child: Text(note,
              style: TextStyle(color: subColor(context), height: 1.45)),
        )),
        SectionTitle(title),
        for (final reading in readings)
          _withCardSpacing(AppCard(
            onTap: () => _openReading(reading.surah, reading.ayah),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: accentColor(context).withValues(alpha: 0.12),
                  child: Icon(Icons.menu_book_rounded,
                      color: accentColor(context)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reading.title,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: inkColor(context))),
                      const SizedBox(height: 4),
                      Text(reading.description,
                          style: TextStyle(color: subColor(context))),
                      const SizedBox(height: 4),
                      Text(reading.source,
                          style: TextStyle(
                              fontSize: 12, color: accentColor(context))),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: subColor(context)),
              ],
            ),
          )),
      ],
    );
  }

  Widget _quizTab(List<KnowledgeQuestion> questions) {
    final history = StorageService.instance.getIslamicQuizHistory();
    final score = scoreKnowledgeQuiz(questions, _answers);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text('Dooro heerka su’aalaha:'),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Bilow', label: Text('Bilow')),
            ButtonSegment(value: 'Dhexe', label: Text('Dhexe')),
            ButtonSegment(value: 'Sare', label: Text('Sare')),
          ],
          selected: {_quizLevel},
          onSelectionChanged: (values) => _setLevel(values.first),
        ),
        const SizedBox(height: 10),
        _withCardSpacing(AppCard(
          child: Text(
            'Su’aalahani waxay ku saabsan yihiin tixraacyada iyo tusmada Qur’aanka; ma aha xukun fiqi ah.',
            style: TextStyle(color: subColor(context)),
          ),
        )),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
              'Jawaabaha la doortay: ${_answers.length}/${questions.length}'),
        ),
        for (var index = 0; index < questions.length; index++)
          _questionCard(index, questions[index]),
        FilledButton.icon(
          onPressed: _submitted || _answers.length != questions.length
              ? null
              : () => _submitQuiz(questions),
          icon: const Icon(Icons.check_rounded),
          label: Text(_submitted ? 'Natiijada waa la kaydiyey' : 'Dhammee'),
        ),
        if (_submitted)
          _withCardSpacing(AppCard(
            child: Text(
              'Waxaad saxday $score ka mid ah ${questions.length}.',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: accentColor(context),
              ),
            ),
          )),
        if (history.isNotEmpty) ...[
          const SectionTitle('Natiijooyinkii u dambeeyey'),
          for (final attempt in history.take(5))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(
                  '${attempt['level']} • ${attempt['score']}/${attempt['total']}'),
              subtitle: Text('${attempt['date']}'),
            ),
        ],
      ],
    );
  }

  Widget _questionCard(int index, KnowledgeQuestion question) {
    final selected = _answers[index];
    return _withCardSpacing(AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${index + 1}. ${question.prompt}',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: inkColor(context))),
          RadioGroup<int>(
            groupValue: selected,
            onChanged: (value) {
              if (!_submitted && value != null) {
                setState(() => _answers[index] = value);
              }
            },
            child: Column(
              children: [
                for (var choice = 0; choice < question.choices.length; choice++)
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    enabled: !_submitted,
                    title: Text(question.choices[choice]),
                    value: choice,
                  ),
              ],
            ),
          ),
          if (_submitted) ...[
            Text(
              selected == question.answerIndex
                  ? 'Jawaabtu waa sax.'
                  : 'Jawaabta saxda ah: ${question.choices[question.answerIndex]}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected == question.answerIndex
                    ? emerald
                    : Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 4),
            Text(question.explanation,
                style: TextStyle(color: subColor(context))),
          ],
        ],
      ),
    ));
  }

  Widget _withCardSpacing(Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: child,
      );
}
