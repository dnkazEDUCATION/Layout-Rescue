class ComparisonCardModel {
  final String title;
  final String description;
  final String kesan;
  final String contoh;
  final List<String> visualSamples;

  const ComparisonCardModel({
    required this.title,
    required this.description,
    required this.kesan,
    required this.contoh,
    this.visualSamples = const [],
  });
}

class MateriSlide {
  final String title;
  final String? subtitle;
  final List<String> bulletPoints;
  final String? calloutText;
  final String? exampleText;
  final List<ComparisonCardModel>? comparisonCards;
  final String? posterType; // 'dimsum', 'diskon', 'hierarchy_demo', etc.

  const MateriSlide({
    required this.title,
    this.subtitle,
    this.bulletPoints = const [],
    this.calloutText,
    this.exampleText,
    this.comparisonCards,
    this.posterType,
  });
}

class SubTopicModel {
  final String id;
  final String title;
  final String subtitle;
  final List<MateriSlide> slides;

  const SubTopicModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.slides,
  });
}

class ChapterModel {
  final String id;
  final String title;
  final String introText;
  final String calloutText;
  final List<SubTopicModel> subTopics;

  const ChapterModel({
    required this.id,
    required this.title,
    required this.introText,
    required this.calloutText,
    required this.subTopics,
  });
}

