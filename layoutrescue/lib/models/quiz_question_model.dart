enum QuizType {
  pemahaman, // Soal 1: Pemahaman
  analisis,  // Soal 2: Analisis
  simulasi,  // Soal 3: Simulasi
}

class PosterPreviewModel {
  final String label; // "Poster A", "Poster B"
  final String title;
  final String subtitle;
  final String alignment; // "left", "center", "scattered"
  final bool hasGoodHierarchy;
  final bool hasGoodContrast;
  final String notes;
  final String? imageAsset;

  const PosterPreviewModel({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.alignment,
    required this.hasGoodHierarchy,
    required this.hasGoodContrast,
    required this.notes,
    this.imageAsset,
  });
}

class QuizQuestionModel {
  final String id;
  final QuizType type;
  final String category; // 'Tipografi', 'Tata Letak', 'Komposisi Visual'
  final String subTopic; // e.g. 'Fungsi Tipografi', 'Jenis Tipografi', 'Headline', etc.
  final String question;
  final String? scenario;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? wrongExplanation;
  final String? backgroundImageAsset;
  final PosterPreviewModel? posterA;
  final PosterPreviewModel? posterB;

  const QuizQuestionModel({
    required this.id,
    required this.type,
    required this.category,
    this.subTopic = '',
    required this.question,
    this.scenario,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.wrongExplanation,
    this.backgroundImageAsset,
    this.posterA,
    this.posterB,
  });
}
