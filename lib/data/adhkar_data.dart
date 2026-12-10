import '../models/islamic_models.dart';

const List<AdhkarItem> morningAdhkar = [
  AdhkarItem(
    id: 'm_kursi',
    title: 'Aayatul Kursi',
    arabic:
        'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
    translit:
        'Allaahu laa ilaaha illaa huwal xayyul qayyuum, laa ta\'khudhuhuu sinatun wa laa nawm...',
    meaning:
        'Qofkii subaxda akhriya waxaa laga ilaaliyaa shaydaanka ilaa fiidka.',
    count: 1,
  ),
  AdhkarItem(
    id: 'm_ikhlas',
    title: 'Suuradda Al-Ikhlaas, Al-Falaq & An-Naas',
    arabic:
        'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    translit: 'Qul huwallaahu axad... (iyo Al-Falaq iyo An-Naas)',
    meaning:
        'Akhri saddexda Qul saddex jeer subax kasta; waxay kaaga filnaanayaan wax kasta.',
    count: 3,
  ),
  AdhkarItem(
    id: 'm_asbahnaa',
    title: 'Asbahnaa wa Asbahal Mulku Lillaah',
    arabic:
        'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    translit:
        'Asbaxnaa wa asbaxal mulku lillaah, walxamdulillaah, laa ilaaha illallaahu waxdahuu laa shariika lah, lahul mulku wa lahul xamdu wa huwa calaa kulli shay\'in qadiir',
    meaning:
        'Waan waabariisannay iyadoo boqortooyadu Allah u sugnaatay, mahadna Allah ayaa iska leh.',
    count: 1,
  ),
  AdhkarItem(
    id: 'm_sayyid',
    title: 'Sayyidul Istighfaar',
    arabic:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    translit:
        'Allaahumma anta rabbii laa ilaaha illaa ant, khalaqtanii wa ana cabduk, wa ana calaa cahdika wa wacdika mastadactu...',
    meaning:
        'Allahow adigaa Rabbigay ah, ilaah kale ma jiro adiga mooyee; ii dambi dhaaf maxaa yeelay adiga mooyee cid kale dambiyada ma dhaafto.',
    count: 1,
  ),
  AdhkarItem(
    id: 'm_bismillah',
    title: 'Bismillaahil-ladhii Laa Yadurru',
    arabic:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    translit:
        'Bismillaahil-ladhii laa yadurru macasmihii shay\'un fil ardi wa laa fis-samaa\'i wa huwas-samiicul caliim',
    meaning:
        'Magaca Allah ayaan ku bilaabayaa kan aanay waxba dhibin magaciisa dhulka iyo samadaba.',
    count: 3,
  ),
  AdhkarItem(
    id: 'm_raditu',
    title: 'Radiitu Billaahi Rabbaa',
    arabic:
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
    translit:
        'Radiitu billaahi rabbaa, wa bil-islaami diinaa, wa bi-Muxammadin ﷺ nabiyyaa',
    meaning:
        'Waxaan ku raalli noqday Allah inuu Rabbigay yahay, Islaamku diintayda yahay, Nabi Muxammadna ﷺ nabigayga yahay.',
    count: 3,
  ),
  AdhkarItem(
    id: 'm_hasbiyallah',
    title: 'Xasbiyallaahu Laa Ilaaha Illaa Huwa',
    arabic:
        'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    translit:
        'Xasbiyallaahu laa ilaaha illaa huwa calayhi tawakkaltu wa huwa rabbul carshil cadiim',
    meaning:
        'Allah ayaa igu filan, ilaah kale ma jiro isaga mooyee, isaga ayaan talo saartay.',
    count: 7,
  ),
  AdhkarItem(
    id: 'm_subhanallah',
    title: 'Subxaanallaahi wa Bixamdihi',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    translit: 'Subxaanallaahi wa bixamdihi',
    meaning:
        'Qofkii subaxda 100 jeer yidhaahda dambiyadiisa waa la dhaafaa xataa haddii ay badda xumbadeeda le\'eg yihiin.',
    count: 100,
  ),
];

const List<AdhkarItem> eveningAdhkar = [
  AdhkarItem(
    id: 'e_kursi',
    title: 'Aayatul Kursi',
    arabic:
        'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
    translit:
        'Allaahu laa ilaaha illaa huwal xayyul qayyuum, laa ta\'khudhuhuu sinatun wa laa nawm...',
    meaning:
        'Qofkii fiidka akhriya waxaa laga ilaaliyaa shaydaanka ilaa waaberiga.',
    count: 1,
  ),
  AdhkarItem(
    id: 'e_ikhlas',
    title: 'Suuradda Al-Ikhlaas, Al-Falaq & An-Naas',
    arabic:
        'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    translit: 'Qul huwallaahu axad... (iyo Al-Falaq iyo An-Naas)',
    meaning:
        'Akhri saddexda Qul saddex jeer fiid kasta; waxay kaaga filnaanayaan shar kasta.',
    count: 3,
  ),
  AdhkarItem(
    id: 'e_amsaynaa',
    title: 'Amsaynaa wa Amsal Mulku Lillaah',
    arabic:
        'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    translit:
        'Amsaynaa wa amsal mulku lillaah, walxamdulillaah, laa ilaaha illallaahu waxdahuu laa shariika lah...',
    meaning:
        'Waan galabaysannay iyadoo boqortooyadu Allah u sugnaatay, mahadna Allah ayaa iska leh.',
    count: 1,
  ),
  AdhkarItem(
    id: 'e_sayyid',
    title: 'Sayyidul Istighfaar',
    arabic:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    translit:
        'Allaahumma anta rabbii laa ilaaha illaa ant, khalaqtanii wa ana cabduk...',
    meaning:
        'Allahow adigaa Rabbigay ah, ii dambi dhaaf maxaa yeelay adiga mooyee cid kale dambiyada ma dhaafto.',
    count: 1,
  ),
  AdhkarItem(
    id: 'e_bismillah',
    title: 'Bismillaahil-ladhii Laa Yadurru',
    arabic:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    translit:
        'Bismillaahil-ladhii laa yadurru macasmihii shay\'un fil ardi wa laa fis-samaa\'i wa huwas-samiicul caliim',
    meaning:
        'Magaca Allah ayaan ku magan galayaa kan aanay waxba dhibin magaciisa dhulka iyo samadaba.',
    count: 3,
  ),
  AdhkarItem(
    id: 'e_acuudhu',
    title: 'Acuudhu bi Kalimaatillaahit-Taammaat',
    arabic:
        'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    translit: 'Acuudhu bi kalimaatillaahit-taammaati min sharri maa khalaq',
    meaning:
        'Waxaan ka magan galayaa erayada Allah ee dhammaystiran sharka wixii uu abuuray.',
    count: 3,
  ),
  AdhkarItem(
    id: 'e_hasbiyallah',
    title: 'Xasbiyallaahu Laa Ilaaha Illaa Huwa',
    arabic:
        'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    translit:
        'Xasbiyallaahu laa ilaaha illaa huwa calayhi tawakkaltu wa huwa rabbul carshil cadiim',
    meaning:
        'Allah ayaa igu filan, ilaah kale ma jiro isaga mooyee, isaga ayaan talo saartay.',
    count: 7,
  ),
  AdhkarItem(
    id: 'e_subhanallah',
    title: 'Subxaanallaahi wa Bixamdihi',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    translit: 'Subxaanallaahi wa bixamdihi',
    meaning:
        'Qofkii fiidka 100 jeer yidhaahda dambiyadiisa waa la dhaafaa.',
    count: 100,
  ),
];
