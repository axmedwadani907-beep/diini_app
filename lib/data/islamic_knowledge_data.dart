class QuranicName {
  final String arabic;
  final String transliteration;
  final String reference;
  final int ayah;

  const QuranicName(
      this.arabic, this.transliteration, this.reference, this.ayah);
}

class QuranReading {
  final String title;
  final String description;
  final String source;
  final int surah;
  final int ayah;

  const QuranReading({
    required this.title,
    required this.description,
    required this.source,
    required this.surah,
    required this.ayah,
  });
}

class KnowledgeQuestion {
  final String prompt;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  const KnowledgeQuestion({
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
  });
}

const List<QuranicName> namesInAlHashr = [
  QuranicName('اللَّهُ', 'Allah', 'Al-Hashr 59:22', 22),
  QuranicName('عَالِمُ الْغَيْبِ وَالشَّهَادَةِ',
      '‘Alim al-ghayb wa ash-shahadah', 'Al-Hashr 59:22', 22),
  QuranicName('الرَّحْمَٰنُ', 'Ar-Rahman', 'Al-Hashr 59:22', 22),
  QuranicName('الرَّحِيمُ', 'Ar-Rahim', 'Al-Hashr 59:22', 22),
  QuranicName('الْمَلِكُ', 'Al-Malik', 'Al-Hashr 59:23', 23),
  QuranicName('الْقُدُّوسُ', 'Al-Quddus', 'Al-Hashr 59:23', 23),
  QuranicName('السَّلَامُ', 'As-Salam', 'Al-Hashr 59:23', 23),
  QuranicName('الْمُؤْمِنُ', 'Al-Mu’min', 'Al-Hashr 59:23', 23),
  QuranicName('الْمُهَيْمِنُ', 'Al-Muhaymin', 'Al-Hashr 59:23', 23),
  QuranicName('الْعَزِيزُ', 'Al-‘Aziz', 'Al-Hashr 59:23', 23),
  QuranicName('الْجَبَّارُ', 'Al-Jabbar', 'Al-Hashr 59:23', 23),
  QuranicName('الْمُتَكَبِّرُ', 'Al-Mutakabbir', 'Al-Hashr 59:23', 23),
  QuranicName('الْخَالِقُ', 'Al-Khaliq', 'Al-Hashr 59:24', 24),
  QuranicName('الْبَارِئُ', 'Al-Bari', 'Al-Hashr 59:24', 24),
  QuranicName('الْمُصَوِّرُ', 'Al-Musawwir', 'Al-Hashr 59:24', 24),
];

const List<QuranReading> prophetReadings = [
  QuranReading(
    title: 'Aadam عليه السلام',
    description: 'Bilowga qisada Aadam ee Qur’aanka.',
    source: 'Al-Baqarah 2:30',
    surah: 2,
    ayah: 30,
  ),
  QuranReading(
    title: 'Nuux عليه السلام',
    description: 'Qiso ku jirta suurad loogu magac daray Nabi Nuux.',
    source: 'Nuh 71:1',
    surah: 71,
    ayah: 1,
  ),
  QuranReading(
    title: 'Ibraahim عليه السلام',
    description: 'Qur’aanku wuxuu ka warramaa Ibraahim iyo run-sheegnimadiisa.',
    source: 'Maryam 19:41',
    surah: 19,
    ayah: 41,
  ),
  QuranReading(
    title: 'Yuusuf عليه السلام',
    description: 'Bilowga qisada Yuusuf ee suuraddiisa.',
    source: 'Yusuf 12:4',
    surah: 12,
    ayah: 4,
  ),
  QuranReading(
    title: 'Muuse عليه السلام',
    description: 'Bilowga qisada Muuse ee Suurat Taa-Haa.',
    source: 'Taha 20:9',
    surah: 20,
    ayah: 9,
  ),
  QuranReading(
    title: 'Ciise عليه السلام',
    description: 'Aayado ku saabsan bishaarada dhalashada Ciise.',
    source: 'Aal-Cimraan 3:45',
    surah: 3,
    ayah: 45,
  ),
  QuranReading(
    title: 'Muxammad ﷺ',
    description: 'Aayad tilmaamaysa Rasuulka inuu ku dayasho wanaagsan yahay.',
    source: 'Al-Ahzaab 33:21',
    surah: 33,
    ayah: 21,
  ),
];

const List<QuranReading> lessonReadings = [
  QuranReading(
    title: 'Magacyada quruxda badan ee Allah',
    description: 'Akhri aayadaha ay magacyadani ku xusan yihiin.',
    source: 'Al-Hashr 59:22–24',
    surah: 59,
    ayah: 22,
  ),
  QuranReading(
    title: 'Wuduu iyo daahirnimo',
    description: 'Aayadda wuduuga iyo daahirinta ee Qur’aanka.',
    source: 'Al-Maa’idah 5:6',
    surah: 5,
    ayah: 6,
  ),
  QuranReading(
    title: 'Soonka Ramadaan',
    description: 'Akhri aayadaha ka hadlaya soonka.',
    source: 'Al-Baqarah 2:183',
    surah: 2,
    ayah: 183,
  ),
  QuranReading(
    title: 'Salaadda iyo cibaadada',
    description: 'Akhri aayadaha amraya salaadda iyo xuska Allah.',
    source: 'Al-Baqarah 2:43',
    surah: 2,
    ayah: 43,
  ),
  QuranReading(
    title: 'Xajka',
    description: 'Akhri aayadda waajibnimada Xajka.',
    source: 'Aal-Cimraan 3:97',
    surah: 3,
    ayah: 97,
  ),
  QuranReading(
    title: 'Akhlaaqda iyo walaaltinimada',
    description: 'Akhri tilmaamaha ku jira Suurat al-Xujuraat.',
    source: 'Al-Xujuraat 49:10–12',
    surah: 49,
    ayah: 10,
  ),
  QuranReading(
    title: 'Xalaasha iyo cuntada wanaagsan',
    description: 'Akhri tilmaanta ku saabsan waxa dhulka ku xalaasha ah.',
    source: 'Al-Baqarah 2:168',
    surah: 2,
    ayah: 168,
  ),
];

const Map<String, List<KnowledgeQuestion>> knowledgeQuiz = {
  'Bilow': [
    KnowledgeQuestion(
      prompt: 'Suuraddee ayaa loogu magac daray Nabi Yuusuf عليه السلام?',
      choices: ['Maryam', 'Yusuf', 'Ibrahim'],
      answerIndex: 1,
      explanation: 'Suuradda Yuusuf waa suuradda 12-aad ee liiska Qur’aanka.',
    ),
    KnowledgeQuestion(
      prompt: 'Suuradda Nuux waa lambarkee?',
      choices: ['71', '19', '12'],
      answerIndex: 0,
      explanation: 'Suuradda Nuux (Nuh) waa suuradda 71-aad.',
    ),
    KnowledgeQuestion(
      prompt: 'Aayadaha magacyada ku xusan 59:22–24 waxay ku jiraan suuraddee?',
      choices: ['Al-Hashr', 'Al-Mulk', 'Al-Fath'],
      answerIndex: 0,
      explanation: 'Tixraaca 59:22–24 waa Suurat al-Hashr.',
    ),
  ],
  'Dhexe': [
    KnowledgeQuestion(
      prompt: 'Maryam 19:16 waxay ka bilaabataa qisada qofkee?',
      choices: [
        'Maryam رضي الله عنها',
        'Aadam عليه السلام',
        'Nuux عليه السلام'
      ],
      answerIndex: 0,
      explanation: 'Aayadda 19:16 waxay tilmaamaysaa Maryam.',
    ),
    KnowledgeQuestion(
      prompt: 'Suurat Taa-Haa waa suuradda lambarkee?',
      choices: ['20', '33', '49'],
      answerIndex: 0,
      explanation: 'Taa-Haa waa suuradda 20-aad.',
    ),
    KnowledgeQuestion(
      prompt: 'Aayadda tusaalaha wanaagsan ee Rasuulka ﷺ waa tixraacee?',
      choices: ['33:21', '5:6', '71:1'],
      answerIndex: 0,
      explanation: 'Aayaddaas waxay ku jirtaa Al-Ahzaab 33:21.',
    ),
  ],
  'Sare': [
    KnowledgeQuestion(
      prompt: 'Aayadda wuduuga ee ku jirta Suurat al-Maa’idah waa tee?',
      choices: ['5:6', '5:32', '4:43'],
      answerIndex: 0,
      explanation: 'Qur’aanka wuxuu wuduuga ku xusay Al-Maa’idah 5:6.',
    ),
    KnowledgeQuestion(
      prompt: 'Aayadaha bilowga ah ee soonka Ramadaan waxay ka bilaabmaan?',
      choices: ['2:183', '3:97', '49:10'],
      answerIndex: 0,
      explanation: 'Aayadaha soonku waxay ka bilaabmaan Al-Baqarah 2:183.',
    ),
    KnowledgeQuestion(
      prompt: 'Walaaltinimada mu’miniinta waxaa lagu sheegay?',
      choices: ['49:10', '20:9', '12:4'],
      answerIndex: 0,
      explanation: 'Al-Xujuraat 49:10 waxay xustaa walaaltinimada mu’miniinta.',
    ),
  ],
};

int scoreKnowledgeQuiz(
  List<KnowledgeQuestion> questions,
  Map<int, int> answers,
) =>
    [
      for (var index = 0; index < questions.length; index++)
        if (answers[index] == questions[index].answerIndex) index,
    ].length;
