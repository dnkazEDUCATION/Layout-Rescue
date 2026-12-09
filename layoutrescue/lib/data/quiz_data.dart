import 'dart:math' as math;

import '../models/quiz_question_model.dart';

class QuizData {
  QuizData._();

  static const int minPassingScore = 50;

  static const List<String> chapterOrder = [
    'Tipografi',
    'Tata Letak',
    'Komposisi Visual',
  ];

  /// Tracks the current player's best score for each Bab in the active session
  static final Map<String, int> sessionBabScores = {};

  static void resetSessionScores() {
    sessionBabScores.clear();
  }

  static void recordBabScore(String category, int score) {
    final normalized = chapterOrder.firstWhere(
      (c) => c.toLowerCase() == category.toLowerCase(),
      orElse: () => '',
    );
    if (normalized.isEmpty) return;
    final existing = sessionBabScores[normalized];
    if (existing == null || score > existing) {
      sessionBabScores[normalized] = score;
    }
  }

  static int getBabScore(String category) {
    final normalized = chapterOrder.firstWhere(
      (c) => c.toLowerCase() == category.toLowerCase(),
      orElse: () => category,
    );
    return sessionBabScores[normalized] ?? 0;
  }

  /// Total sum of all 3 Bab scores (Bab 1 + Bab 2 + Bab 3)
  static int get totalAllBabScore {
    return chapterOrder.fold<int>(
      0,
      (sum, cat) => sum + (sessionBabScores[cat] ?? 0),
    );
  }

  /// Combined Leaderboard average score across all 3 Babs: (Bab 1 + Bab 2 + Bab 3) / 3
  static int get averageAllBabScore {
    if (chapterOrder.isEmpty) return 0;
    return (totalAllBabScore / chapterOrder.length).round();
  }

  static const List<String> categories = [
    'Tipografi',
    'Tata Letak',
    'Komposisi Visual',
    'Semua Topik',
  ];

  static const Map<String, List<String>> subTopicsByCategory = {
    'Tipografi': ['Fungsi Tipografi', 'Jenis Tipografi', 'Headline'],
    'Tata Letak': ['Hierarchy', 'Alignment', 'White Space'],
    'Komposisi Visual': ['Focal Point', 'Keseimbangan', 'Irama'],
  };

  /// Returns 1-based chapter number (1 = Tipografi, 2 = Tata Letak, 3 = Komposisi Visual)
  static int getChapterNumber(String category) {
    final idx = chapterOrder.indexWhere(
      (c) => c.toLowerCase() == category.toLowerCase(),
    );
    return idx == -1 ? 0 : idx + 1;
  }

  /// Returns the next chapter name in sequence, or null if already at the last chapter
  static String? getNextCategory(String currentCategory) {
    final idx = chapterOrder.indexWhere(
      (c) => c.toLowerCase() == currentCategory.toLowerCase(),
    );
    if (idx == -1 || idx >= chapterOrder.length - 1) return null;
    return chapterOrder[idx + 1];
  }

  /// Returns the next (category, subTopic) pair when playing sub-topic by sub-topic
  static ({String category, String subTopic})? getNextSubTopic(
    String currentCategory,
    String currentSubTopic,
  ) {
    final flat = <({String category, String subTopic})>[];
    for (final cat in chapterOrder) {
      for (final sub in (subTopicsByCategory[cat] ?? const <String>[])) {
        flat.add((category: cat, subTopic: sub));
      }
    }
    final idx = flat.indexWhere(
      (item) =>
          item.category.toLowerCase() == currentCategory.toLowerCase() &&
          item.subTopic.toLowerCase() == currentSubTopic.toLowerCase(),
    );
    if (idx == -1 || idx >= flat.length - 1) return null;
    return flat[idx + 1];
  }

  static List<QuizQuestionModel> getQuestions({
    String? category,
    String? subTopic,
    bool shuffle = false,
    math.Random? random,
  }) {
    final result = sampleQuestions.where((q) {
      if (category != null &&
          category.isNotEmpty &&
          category != 'Semua Topik' &&
          q.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (subTopic != null &&
          subTopic.isNotEmpty &&
          subTopic != 'Semua Sub-Bab' &&
          q.subTopic.toLowerCase() != subTopic.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();

    if (shuffle && result.length > 1) {
      result.shuffle(random ?? math.Random());
    }
    return result;
  }

  /// Complete 27 questions (9 Sub-Bab x 3 Soal: Pemahaman, Analisis, Simulasi)
  /// with exact poster designs from Promed Asset & high fladey game fix.pdf
  static final List<QuizQuestionModel> sampleQuestions = [
    // =========================================================================
    // BAB 1: TIPOGRAFI — SUB-BAB 1: FUNGSI TIPOGRAFI (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'typo_fungsi_1',
      type: QuizType.pemahaman,
      category: 'Tipografi',
      subTopic: 'Fungsi Tipografi',
      scenario: 'Quizz Fungsi Tipografi • Soal 1 - Pemahaman',
      question: 'Menurutmu, apa fungsi utama tipografi dalam desain?',
      options: [
        'Membuat desain menjadi penuh dengan tulisan',
        'Membuat tulisan mudah dibaca dan membantu menyampaikan pesan',
      ],
      correctIndex: 1,
      explanation:
          'Tipografi membantu membuat tulisan mudah dibaca sekaligus menyampaikan informasi dan pesan dalam desain.',
      wrongExplanation:
          'Tipografi bukan sekadar membuat desain terlihat penuh. Tujuannya adalah membuat tulisan jelas, mudah dibaca, dan mampu menyampaikan pesan.',
    ),
    const QuizQuestionModel(
      id: 'typo_fungsi_2',
      type: QuizType.analisis,
      category: 'Tipografi',
      subTopic: 'Fungsi Tipografi',
      scenario: 'Quizz Fungsi Tipografi • Soal 2 - Analisis',
      question:
          'Kamu diminta membuat poster promo yang membuat orang langsung mengetahui informasi utamanya. Poster mana yang menggunakan fungsi tipografi dengan lebih tepat?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Poster B membuat informasi “PROMO 50%” lebih menonjol dibandingkan informasi lainnya.',
      wrongExplanation:
          'Informasi utama seharusnya lebih mudah ditemukan oleh pembaca. Ukuran dan ketebalan huruf dapat digunakan untuk membuat informasi tersebut lebih menonjol.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'SEMUA MENU PILIHAN HARI INI!',
        subtitle: 'DISKON 50% — BERLAKU SAMPAI PUKUL 21.00 WIB',
        alignment: 'center',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Teks pendukung dibuat besar, sedangkan info diskon 50% sangat kecil.',
        imageAsset: 'assets/images/posters/typo_fungsi_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'DISKON 50% HARI INI!',
        subtitle: 'SEMUA MENU PILIHAN — BERLAKU SAMPAI PUKUL 21.00 WIB',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Info utama "DISKON 50% HARI INI!" dibuat paling besar dan tegas.',
        imageAsset: 'assets/images/posters/typo_fungsi_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'typo_fungsi_3',
      type: QuizType.simulasi,
      category: 'Tipografi',
      subTopic: 'Fungsi Tipografi',
      scenario:
          'Misi Desain: Buat Poster Promo!\nKamu sedang membuat poster untuk sebuah kedai makanan.\nInformasi yang harus dimasukkan:\n• DISKON 50%\n• Semua Menu\n• Berlaku Hari Ini\nKamu ingin orang yang melihat poster langsung mengetahui promo utamanya.',
      question: 'Bagaimana kamu akan mengatur teksnya?',
      options: [
        'Pilihan A',
        'Pilihan B',
      ],
      correctIndex: 0,
      explanation:
          'Kamu berhasil menggunakan tipografi untuk menunjukkan informasi yang paling penting. Dengan membuat “DISKON 50%” lebih besar dan tebal, mata pembaca akan melihat informasi tersebut terlebih dahulu.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      backgroundImageAsset: 'assets/images/posters/typo_fungsi_3_bg.jpg',
      posterA: PosterPreviewModel(
        label: 'A.',
        title: 'DISKON 50%',
        subtitle: 'SEMUA MENU • BERLAKU HARI INI SAJA',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Promo utama DISKON 50% langsung terlihat pertama kali.',
        imageAsset: 'assets/images/posters/typo_fungsi_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'B.',
        title: 'BERLAKU HARI INI!',
        subtitle: 'SEMUA MENU • Diskon 50% (kecil di pojok)',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Keterangan waktu lebih besar daripada info diskon utamanya.',
        imageAsset: 'assets/images/posters/typo_fungsi_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 1: TIPOGRAFI — SUB-BAB 2: JENIS TIPOGRAFI / FONT (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'typo_jenis_1',
      type: QuizType.pemahaman,
      category: 'Tipografi',
      subTopic: 'Jenis Tipografi',
      scenario: 'Quizz Jenis Tipografi • Soal 1 - Pemahaman',
      question: 'Font yang tidak memiliki kait pada ujung huruf disebut...',
      options: [
        'Serif',
        'Sans-Serif',
      ],
      correctIndex: 1,
      explanation:
          'Sans Serif tidak memiliki kait pada ujung huruf. Jenis font ini sering memberikan kesan modern, sederhana, dan bersih.',
      wrongExplanation:
          'Belum tepat! 👀\nCoba ingat kembali: font Sans Serif tidak memiliki kait pada ujung huruf.',
    ),
    const QuizQuestionModel(
      id: 'typo_jenis_2',
      type: QuizType.analisis,
      category: 'Tipografi',
      subTopic: 'Jenis Tipografi',
      scenario:
          'Kamu diminta membuat poster untuk sebuah acara seminar sekolah.\nDesainnya ingin terlihat:\nProfesional • Modern • Bersih • Mudah Dibaca',
      question: 'Jenis font mana yang paling sesuai untuk digunakan?',
      options: [
        'A. Script',
        'B. Sans-Serif',
      ],
      correctIndex: 1,
      explanation:
          'Sans Serif memiliki bentuk yang sederhana dan bersih sehingga cocok untuk desain yang ingin terlihat modern, profesional, dan mudah dibaca. Ingat, pemilihan font harus disesuaikan dengan karakter desainnya.',
      wrongExplanation:
          'Belum tepat! 👀\nCoba perhatikan karakter desainnya. Seminar membutuhkan kesan yang jelas, bersih, dan profesional. Jenis font tertentu lebih sesuai untuk karakter tersebut.',
      posterA: PosterPreviewModel(
        label: 'A. Script',
        title: 'SEMINAR KEORGANISASI',
        subtitle: 'SMA INDONESIA (Script)',
        alignment: 'left',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Font Script huruf besar semua sulit dibaca untuk acara formal.',
        imageAsset: 'assets/images/posters/typo_jenis_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'B. Sans-Serif',
        title: 'SEMINAR KEORGANISASI',
        subtitle: 'SMA INDONESIA (Sans-Serif)',
        alignment: 'left',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Tegas, profesional, modern, dan sangat mudah dibaca.',
        imageAsset: 'assets/images/posters/typo_jenis_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'typo_jenis_3',
      type: QuizType.simulasi,
      category: 'Tipografi',
      subTopic: 'Jenis Tipografi',
      scenario:
          'PILIH FONT YANG TEPAT!\nKamu sedang membuat poster untuk sebuah festival seni sekolah.\nFestival ini ingin memiliki kesan:\n🎨 Kreatif • ✨ Unik • 🎉 Menarik perhatian',
      question:
          'Font mana yang paling sesuai untuk headline poster festival seni tersebut?',
      options: [
        'A. Serif (Garamond)',
        'B. Display (Blueberry)',
      ],
      correctIndex: 1,
      explanation:
          'MISI BERHASIL! 🎉\nDisplay cocok digunakan karena bentuknya unik dan mencolok, sehingga dapat menarik perhatian untuk sebuah headline. Tapi ingat! Font Display biasanya lebih cocok untuk judul atau teks pendek, bukan untuk paragraf panjang.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'A. Serif (Garamond)',
        title: 'FESTIVAL SENI SEKOLAH',
        subtitle: 'Kesan formal dan klasik',
        alignment: 'left',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Terlalu kaku untuk tema festival seni kreatif.',
        imageAsset: 'assets/images/posters/typo_jenis_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'B. Display (Blueberry)',
        title: 'FESTIVAL SENI SEKOLAH',
        subtitle: 'Bentuk huruf ekspresif, kreatif, unik',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Sangat cocok untuk headline poster acara seni yang meriah.',
        imageAsset: 'assets/images/posters/typo_jenis_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 1: TIPOGRAFI — SUB-BAB 3: HEADLINE (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'typo_headline_1',
      type: QuizType.pemahaman,
      category: 'Tipografi',
      subTopic: 'Headline',
      scenario: 'Quizz Headline • Soal 1 - Pemahaman',
      question: 'Apa fungsi utama dari headline dalam sebuah desain?',
      options: [
        'Menjadi informasi utama yang menarik perhatian',
        'Membuat semua teks berukuran sama',
      ],
      correctIndex: 0,
      explanation:
          'Betul! 🎉\nHeadline berfungsi untuk menarik perhatian sekaligus menyampaikan informasi utama dalam desain.',
      wrongExplanation:
          'Belum tepat! 👀\nHeadline bukan sekadar tulisan untuk memenuhi desain. Headline harus membantu orang mengetahui pesan utama dengan cepat.',
    ),
    const QuizQuestionModel(
      id: 'typo_headline_2',
      type: QuizType.analisis,
      category: 'Tipografi',
      subTopic: 'Headline',
      scenario: 'Quizz Headline • Soal 2 - Analisis',
      question:
          'Menurutmu, poster mana yang menggunakan headline dengan lebih tepat?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Benar! 🎯\nPada Poster B, headline langsung terlihat sebagai informasi utama. Perbedaan ukuran juga membantu mata mengetahui mana yang harus dibaca terlebih dahulu.',
      wrongExplanation:
          'Coba lihat lagi 👀\nHeadline seharusnya membantu menunjukkan informasi yang paling penting. Karena itu, headline perlu dibuat lebih menonjol dibandingkan informasi pendukung.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'We Are Hiring (kecil di pojok)',
        subtitle: 'OPEN POSITION',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Teks "We Are Hiring" terlalu kecil dan miring di pojok kiri.',
        imageAsset: 'assets/images/posters/typo_headline_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'We Are Hiring',
        subtitle: 'JOIN OUR PROFESSIONAL TEAM!',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Headline "We Are Hiring" besar, jelas, dan langsung menarik perhatian.',
        imageAsset: 'assets/images/posters/typo_headline_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'typo_headline_3',
      type: QuizType.simulasi,
      category: 'Tipografi',
      subTopic: 'Headline',
      scenario:
          'Kamu diminta membuat poster untuk acara:\nFESTIVAL DESAIN DKV\n20 Oktober 2026 • Aula Sekolah\nTujuannya adalah membuat orang langsung tahu nama acaranya ketika melihat poster.',
      question: 'Pilih desain headline yang paling tepat!',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 0,
      explanation:
          'Mantap! 🎨🔥\nHeadline “FESTIVAL DESAIN DKV” menjadi bagian yang paling menonjol karena merupakan informasi utama. Tanggal dan lokasi tetap terlihat, tetapi dibuat lebih kecil sebagai informasi pendukung.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'Festival Desain',
        subtitle: 'Desain Komunikasi Visual',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Nama acara "Festival Desain" menjadi headline utama yang paling menonjol.',
        imageAsset: 'assets/images/posters/typo_headline_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'Desain Komunikasi Visual',
        subtitle: 'Festival Desain (kecil di pojok)',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Nama acara "Festival Desain" terlalu kecil sehingga terlewatkan.',
        imageAsset: 'assets/images/posters/typo_headline_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 2: TATA LETAK — SUB-BAB 1: HIERARCHY (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'layout_hierarchy_1',
      type: QuizType.pemahaman,
      category: 'Tata Letak',
      subTopic: 'Hierarchy',
      scenario: 'Quizz Hierarchy • Soal 1 - Pemahaman',
      question: 'Apa tujuan utama hierarchy dalam sebuah desain?',
      options: [
        'Menunjukkan urutan kepentingan informasi',
        'Membuat semua elemen memiliki ukuran yang sama',
      ],
      correctIndex: 0,
      explanation:
          'Betul! 🎯\nHierarchy membantu menunjukkan informasi mana yang paling penting, sehingga mata dapat mengikuti isi desain dengan lebih mudah.',
      wrongExplanation:
          'Belum tepat! 👀\nHierarchy bukan tentang membuat desain menjadi lebih ramai. Hierarchy digunakan untuk menunjukkan tingkat kepentingan setiap elemen dalam desain.',
    ),
    const QuizQuestionModel(
      id: 'layout_hierarchy_2',
      type: QuizType.analisis,
      category: 'Tata Letak',
      subTopic: 'Hierarchy',
      scenario: 'Quizz Hierarchy • Soal 2 - Analisis',
      question: 'Poster mana yang memiliki hierarchy yang lebih jelas?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Benar! 👀✨\nPoster B memiliki hierarchy yang lebih jelas karena informasi “DISKON 50%” dibuat paling menonjol. Mata akan melihat informasi utama terlebih dahulu, kemudian membaca informasi pendukung.',
      wrongExplanation:
          'Coba perhatikan ukuran dan penekanannya lagi! 👀\nKalau semua elemen terlihat sama penting, mata akan kesulitan menentukan informasi mana yang harus dibaca terlebih dahulu.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'PROMO MAKANAN DISKON 50% HARI INI!',
        subtitle: 'Semua teks memiliki ukuran dan ketebalan yang hampir sama.',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Semua teks memiliki ukuran dan ketebalan yang hampir sama.',
        imageAsset: 'assets/images/posters/layout_hierarchy_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'DISKON 50%',
        subtitle: 'PROMO MAKANAN • BERLAKU HARI INI!',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Informasi diskon dibuat paling besar dan menonjol.',
        imageAsset: 'assets/images/posters/layout_hierarchy_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'layout_hierarchy_3',
      type: QuizType.simulasi,
      category: 'Tata Letak',
      subTopic: 'Hierarchy',
      scenario:
          'Kamu diminta membuat poster untuk sebuah acara:\nWORKSHOP DESAIN GRAFIS\nBelajar Dasar Adobe Illustrator • Sabtu, 20 Oktober • Aula Sekolah\nTujuannya adalah membuat orang langsung mengetahui nama acara terlebih dahulu.',
      question: 'Pilih susunan yang memiliki hierarchy paling jelas:',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Mantap! 🎯🎨\nPilihan B memiliki hierarchy yang jelas:\nNama acara → paling penting\nMateri workshop → informasi pendukung\nTanggal → informasi tambahan\nDengan begitu, orang bisa memahami isi poster secara bertahap tanpa kebingungan.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'BELAJAR DASAR ADOBE ILLUSTRATOR',
        subtitle: 'Workshop Desain Grafis',
        alignment: 'left',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Materi workshop dibuat lebih besar daripada nama acaranya.',
        imageAsset: 'assets/images/posters/layout_hierarchy_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'WORKSHOP DESAIN GRAFIS',
        subtitle: 'Belajar dasar Adobe Illustration',
        alignment: 'left',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Nama acara paling besar, diikuti subjudul materi dan detail waktu.',
        imageAsset: 'assets/images/posters/layout_hierarchy_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 2: TATA LETAK — SUB-BAB 2: ALIGNMENT (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'layout_alignment_1',
      type: QuizType.pemahaman,
      category: 'Tata Letak',
      subTopic: 'Alignment',
      scenario: 'Quizz Alignment • Soal 1 - Pemahaman',
      question: 'Apa fungsi utama alignment dalam desain?',
      options: [
        'Membuat elemen terlihat rapi dan terstruktur',
        'Membuat desain menjadi penuh',
      ],
      correctIndex: 0,
      explanation:
          'Betul! 🎯\nAlignment membantu menyusun elemen agar terlihat rapi, teratur, dan saling terhubung.',
      wrongExplanation:
          'Belum tepat! 👀\nAlignment bukan tentang menambah warna atau ukuran. Alignment digunakan untuk mengatur posisi elemen agar lebih terstruktur.',
    ),
    const QuizQuestionModel(
      id: 'layout_alignment_2',
      type: QuizType.analisis,
      category: 'Tata Letak',
      subTopic: 'Alignment',
      scenario: 'Quizz Alignment • Soal 2 - Analisis',
      question: 'Poster mana yang menggunakan alignment dengan lebih baik?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 0,
      explanation:
          'Benar! ✨\nPada Poster A, elemen-elemen memiliki posisi yang lebih teratur dan mengikuti garis yang jelas. Hal ini membuat desain terasa lebih rapi dan mudah diikuti.',
      wrongExplanation:
          'Coba lihat posisi setiap elemennya lagi 👀\nAlignment membantu elemen memiliki hubungan posisi yang jelas. Kalau setiap elemen ditempatkan tanpa mengikuti struktur, desain bisa terlihat berantakan.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'ART FEST',
        subtitle: 'EVERY MASTERPIECE STARTS HERE',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Semua elemen disusun sejajar dan simetris mengikuti garis tengah yang rapi.',
        imageAsset: 'assets/images/posters/layout_alignment_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'OPEN POSITION',
        subtitle: 'We Are Hiring',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Posisi teks tidak sejajar dan terkesan diletakkan secara acak.',
        imageAsset: 'assets/images/posters/layout_alignment_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'layout_alignment_3',
      type: QuizType.simulasi,
      category: 'Tata Letak',
      subTopic: 'Alignment',
      scenario:
          'Kamu mendapatkan poster dengan informasi:\nLOMBA DESAIN POSTER\nTema: Lingkungan • Pendaftaran: 1–10 November • Tempat: Ruang Multimedia',
      question:
          'Pilihlah susunan yang membuat informasi tersebut terlihat rapi dan mudah dibaca!',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 0,
      explanation:
          'Mantap! 🎯📐\nPilihan A memiliki alignment yang jelas karena setiap informasi mengikuti satu garis yang sama. Hasilnya, informasi lebih mudah dibaca dan desain terlihat lebih rapi serta terstruktur.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'Lomba Desain Poster',
        subtitle: 'Rata tengah rapi',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Seluruh baris teks sejajar rata tengah secara konsisten.',
        imageAsset: 'assets/images/posters/layout_alignment_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'Lomba Desain Poster',
        subtitle: 'Tidak sejajar',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Baris teks menjorok tidak beraturan ke kiri dan kanan.',
        imageAsset: 'assets/images/posters/layout_alignment_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 2: TATA LETAK — SUB-BAB 3: WHITE SPACE (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'layout_whitespace_1',
      type: QuizType.pemahaman,
      category: 'Tata Letak',
      subTopic: 'White Space',
      scenario: 'Quizz White Space • Soal 1 - Pemahaman',
      question: 'Apa fungsi utama white space dalam desain?',
      options: [
        'Mengisi semua ruang kosong pada desain',
        'Membuat desain terasa lebih lega dan mudah dipahami',
      ],
      correctIndex: 1,
      explanation:
          'Benar! ✨\nWhite space membantu desain terasa lebih lega, rapi, dan membuat informasi lebih mudah dipahami.',
      wrongExplanation:
          'Belum tepat! 👀\nWhite space bukan ruang yang harus diisi. Justru ruang kosong membantu desain terlihat lebih nyaman dan tidak membingungkan.',
    ),
    const QuizQuestionModel(
      id: 'layout_whitespace_2',
      type: QuizType.analisis,
      category: 'Tata Letak',
      subTopic: 'White Space',
      scenario: 'Quizz White Space • Soal 2 - Analisis',
      question: 'Poster mana yang menggunakan white space dengan lebih baik?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Tepat! 👀✨\nPoster B memiliki jarak antar elemen yang cukup sehingga informasi lebih mudah dibaca dan desain terasa lebih nyaman dilihat.',
      wrongExplanation:
          'Coba perhatikan jarak antar elemennya 👀\nJika elemen terlalu berdekatan, mata akan lebih cepat lelah dan informasi menjadi sulit dipahami.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'PROMO COFFEE',
        subtitle: 'Elemen terlalu berdekatan',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Elemen saling bertumpukan tanpa ruang bernapas (white space).',
        imageAsset: 'assets/images/posters/layout_whitespace_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'PROMO COFFEE',
        subtitle: 'Jarak antar elemen proporsional',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Jarak antar judul, info tanggal, dan foto kopi proporsional.',
        imageAsset: 'assets/images/posters/layout_whitespace_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'layout_whitespace_3',
      type: QuizType.simulasi,
      category: 'Tata Letak',
      subTopic: 'White Space',
      scenario:
          'PAMERAN KARYA DKV\n10 Oktober 2026 • 02:00 PM – 08:00 PM • Gedung Sebraguna, LT. 4\nTujuanmu adalah membuat poster terlihat rapi dan nyaman dibaca.',
      question: 'Pilih susunan yang menggunakan white space dengan lebih baik:',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 0,
      explanation:
          'Pilihan A menggunakan white space dengan baik karena setiap informasi memiliki ruang yang cukup tanpa membuat desain terasa terlalu kosong. White space membantu mata membaca informasi dengan lebih nyaman.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'PAMERAN KARYA DKV',
        subtitle: 'Jarak merata dan nyaman dibaca',
        alignment: 'left',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Jarak antar kelompok teks dan ikon informasi merata serta nyaman.',
        imageAsset: 'assets/images/posters/layout_whitespace_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'PAMERAN KARYA DKV',
        subtitle: 'Spasi antar elemen kurang proporsional',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Spasi antar elemen terlalu sempit dan tidak proporsional.',
        imageAsset: 'assets/images/posters/layout_whitespace_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 3: KOMPOSISI VISUAL — SUB-BAB 1: FOCAL POINT (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'komp_focal_1',
      type: QuizType.pemahaman,
      category: 'Komposisi Visual',
      subTopic: 'Focal Point',
      scenario: 'Quizz Focal Point • Soal 1 - Pemahaman',
      question: 'Apa yang dimaksud dengan focal point dalam desain?',
      options: [
        'Bagian desain yang memiliki warna paling sedikit',
        'Bagian desain yang paling menarik perhatian',
      ],
      correctIndex: 1,
      explanation:
          'Betul! 🎯\nFocal point adalah bagian yang dibuat paling menonjol sehingga menjadi pusat perhatian dalam desain.',
      wrongExplanation:
          'Belum tepat! 👀\nFocal point bukan berarti semua elemen harus menonjol. Justru focal point adalah bagian tertentu yang menjadi pusat perhatian.',
    ),
    const QuizQuestionModel(
      id: 'komp_focal_2',
      type: QuizType.analisis,
      category: 'Komposisi Visual',
      subTopic: 'Focal Point',
      scenario: 'Quizz Focal Point • Soal 2 - Analisis',
      question: 'Poster mana yang memiliki focal point yang lebih jelas?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Benar! 🍔🎯\nPada Poster B, gambar burger menjadi focal point karena ukurannya lebih besar dan warnanya lebih menonjol. Mata akan cenderung melihat burger terlebih dahulu sebelum melihat informasi lainnya.',
      wrongExplanation:
          'Coba lihat bagian mana yang paling cepat menarik perhatian 👀\nFocal point biasanya dibuat berbeda dari elemen di sekitarnya melalui ukuran, warna, bentuk, atau posisi.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'RIMBERIO BURGER',
        subtitle: 'Burger kecil di bawah',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Tidak ada objek utama yang langsung menyedot perhatian mata.',
        imageAsset: 'assets/images/posters/komp_focal_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'RIMBERIO BURGER',
        subtitle: 'Burger besar sebagai focal point',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Burger langsung menjadi pusat perhatian (focal point) yang kuat.',
        imageAsset: 'assets/images/posters/komp_focal_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'komp_focal_3',
      type: QuizType.simulasi,
      category: 'Komposisi Visual',
      subTopic: 'Focal Point',
      scenario:
          'Kamu sedang membuat poster untuk:\nFESTIVAL KARYA DKV • Pameran hasil karya siswa • 20 Oktober 2026\nKamu ingin gambar karya utama menjadi hal pertama yang dilihat orang.',
      question: 'Pilih desain yang memiliki focal point paling jelas!',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Mantap! 🎯🔥\nPilihan B memiliki focal point yang jelas karena satu gambar karya dibuat paling menonjol. Ukuran dan posisi yang berbeda membuat mata melihat gambar tersebut terlebih dahulu sebelum berpindah ke elemen lainnya.\nTips: Tidak semua elemen harus dibuat menonjol. Kalau semuanya menonjol, justru tidak ada yang benar-benar menjadi pusat perhatian. 👀',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'FESTIVAL KARYA DKV',
        subtitle: 'Semua karya berukuran kecil & sama',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Semua gambar berukuran sama sehingga tidak ada focal point.',
        imageAsset: 'assets/images/posters/komp_focal_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'FESTIVAL KARYA DKV',
        subtitle: 'Karya utama menonjol besar',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Karya utama menonjol tegas sebagai pusat perhatian pertama.',
        imageAsset: 'assets/images/posters/komp_focal_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 3: KOMPOSISI VISUAL — SUB-BAB 2: KESEIMBANGAN (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'komp_balance_1',
      type: QuizType.pemahaman,
      category: 'Komposisi Visual',
      subTopic: 'Keseimbangan',
      scenario: 'Quizz Keseimbangan • Soal 1 - Pemahaman',
      question: 'Apa tujuan utama keseimbangan dalam desain?',
      options: [
        'Membuat semua elemen memiliki ukuran yang sama',
        'Membuat desain terasa stabil dan tidak berat sebelah',
      ],
      correctIndex: 1,
      explanation:
          'Betul! ⚖️✨\nKeseimbangan membuat elemen dalam desain terasa stabil dan nyaman dilihat, sehingga tidak terasa berat hanya di satu sisi.',
      wrongExplanation:
          'Belum tepat! 👀\nKeseimbangan tidak berarti semua elemen harus sama ukuran atau berada di tengah. Yang penting adalah bobot visualnya terasa seimbang.',
    ),
    const QuizQuestionModel(
      id: 'komp_balance_2',
      type: QuizType.analisis,
      category: 'Komposisi Visual',
      subTopic: 'Keseimbangan',
      scenario: 'Quizz Keseimbangan • Soal 2 - Analisis',
      question: 'Poster mana yang memiliki keseimbangan lebih baik?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Benar! 🎯\nPada Poster B, elemen di kedua sisi memiliki bobot visual yang lebih seimbang. Walaupun ukuran dan bentuk elemennya berbeda, desain tetap terasa stabil.',
      wrongExplanation:
          'Coba lihat "berat" visualnya lagi 👀\nKeseimbangan tidak hanya ditentukan oleh jumlah elemen. Ukuran, warna, bentuk, dan posisi juga memengaruhi bobot visual sebuah elemen.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'Sunny Pool Escape',
        subtitle: 'Berat sebelah',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Distribusi elemen terasa berat sebelah dan terjepit.',
        imageAsset: 'assets/images/posters/komp_balance_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'Sunny Pool Escape',
        subtitle: 'Seimbang & stabil',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Bobot visual kiri dan kanan terasa harmonis serta stabil.',
        imageAsset: 'assets/images/posters/komp_balance_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'komp_balance_3',
      type: QuizType.simulasi,
      category: 'Komposisi Visual',
      subTopic: 'Keseimbangan',
      scenario:
          'Kamu sedang membuat poster:\nPAMERAN FOTOGRAFI • 20 Oktober 2026 • Aula Sekolah\nKamu ingin menggunakan keseimbangan asimetris agar desain terasa lebih dinamis.',
      question: 'Pilih susunan yang paling tepat!',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Mantap! ⚖️🎨\nPilihan B menggunakan keseimbangan asimetris. Gambar di kiri memang lebih besar, tetapi elemen teks dan bentuk di kanan memberikan bobot visual yang membuat keseluruhan desain tetap terasa seimbang.\nKunci: Asimetris bukan berarti berantakan. Elemen boleh berbeda, tetapi tetap harus terasa seimbang.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'PAMERAN KARYA FOTOGRAFI',
        subtitle: 'Bobot tidak proporsional',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Area tengah terasa penuh sesak dan bobotnya tidak proporsional.',
        imageAsset: 'assets/images/posters/komp_balance_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'PAMERAN KARYA FOTOGRAFI',
        subtitle: 'Keseimbangan asimetris dinamis',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Keseimbangan asimetris yang dinamis, rapi, dan proporsional.',
        imageAsset: 'assets/images/posters/komp_balance_3_b.jpg',
      ),
    ),

    // =========================================================================
    // BAB 3: KOMPOSISI VISUAL — SUB-BAB 3: IRAMA (Soal 1, 2, 3)
    // =========================================================================
    const QuizQuestionModel(
      id: 'komp_irama_1',
      type: QuizType.pemahaman,
      category: 'Komposisi Visual',
      subTopic: 'Irama',
      scenario: 'Quizz Irama • Soal 1 - Pemahaman',
      question: 'Apa yang dimaksud dengan irama dalam desain?',
      options: [
        'Mengulang elemen tertentu untuk menciptakan pola dan alur visual',
        'Membuat semua elemen memiliki ukuran yang sama',
      ],
      correctIndex: 0,
      explanation:
          'Betul! 🔄🎉\nIrama tercipta melalui pengulangan elemen seperti bentuk, warna, garis, atau gambar sehingga muncul pola yang dapat diikuti mata.',
      wrongExplanation:
          'Belum tepat! 👀\nIrama berkaitan dengan pengulangan dan pola dalam desain. Pengulangan tersebut membantu menciptakan alur visual.',
    ),
    const QuizQuestionModel(
      id: 'komp_irama_2',
      type: QuizType.analisis,
      category: 'Komposisi Visual',
      subTopic: 'Irama',
      scenario: 'Quizz Irama • Soal 2 - Analisis',
      question: 'Poster mana yang menerapkan pengulangan dan irama visual lebih baik?',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 1,
      explanation:
          'Benar! 🎯\nPoster B memiliki irama karena terdapat pengulangan bentuk dan pola yang membuat mata mengikuti alurnya.',
      wrongExplanation:
          'Coba lihat apakah ada elemen yang diulang 👀\nIrama biasanya muncul ketika suatu elemen diulang secara teratur atau berpola.',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'DESAIN GRAFIS',
        subtitle: 'Berbagai bentuk berbeda tanpa pengulangan',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Bentuk balon teks dan lingkaran acak tanpa pengulangan teratur.',
        imageAsset: 'assets/images/posters/komp_irama_2_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'DESAIN GRAFIS',
        subtitle: 'Bentuk ikon berulang dengan jarak teratur',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Deretan 4 ikon (Desain, Ilustrasi, Kreativitas, Digital) berirama rapi.',
        imageAsset: 'assets/images/posters/komp_irama_2_b.jpg',
      ),
    ),
    const QuizQuestionModel(
      id: 'komp_irama_3',
      type: QuizType.simulasi,
      category: 'Komposisi Visual',
      subTopic: 'Irama',
      scenario:
          'Kamu sedang membuat poster untuk:\nFESTIVAL MUSIK SEKOLAH • Sabtu, 20 Oktober • Lapangan Sekolah\nKamu ingin menambahkan elemen dekorasi agar mata mengikuti desain dari atas ke bawah.',
      question: 'Pilih desain yang menggunakan irama dengan baik!',
      options: [
        'Poster A',
        'Poster B',
      ],
      correctIndex: 0,
      explanation:
          'Mantap! 🎵🎯\nPilihan A menggunakan pengulangan simbol musik untuk menciptakan irama visual. Pengulangan tersebut membuat dekorasi terasa memiliki pola dan alur, sehingga mata dapat mengikuti pergerakannya.',
      wrongExplanation:
          'yaahhh kamu kurang tepat nih jawabnya:(\nCoba ulangi lagi dan pilih jawaban yang benar!',
      posterA: PosterPreviewModel(
        label: 'Poster A',
        title: 'FESTIVAL MUSIC SEKOLAH',
        subtitle: 'Alur simbol musik teratur',
        alignment: 'center',
        hasGoodHierarchy: true,
        hasGoodContrast: true,
        notes: 'Pengulangan simbol musik menciptakan pola dan alur pandangan yang jelas.',
        imageAsset: 'assets/images/posters/komp_irama_3_a.jpg',
      ),
      posterB: PosterPreviewModel(
        label: 'Poster B',
        title: 'FESTIVAL MUSIC SEKOLAH',
        subtitle: 'Dekorasi acak',
        alignment: 'scattered',
        hasGoodHierarchy: false,
        hasGoodContrast: false,
        notes: 'Elemen dekorasi tidak berpola sehingga arah pandangan mata terpecah.',
        imageAsset: 'assets/images/posters/komp_irama_3_b.jpg',
      ),
    ),
  ];
}
