enum NewsCategory { general, world, business, tech, sport, culture }

extension NewsCategoryLabel on NewsCategory {
  String get label {
    switch (this) {
      case NewsCategory.general:
        return 'عام';
      case NewsCategory.world:
        return 'عالم';
      case NewsCategory.business:
        return 'اقتصاد';
      case NewsCategory.tech:
        return 'تقنية';
      case NewsCategory.sport:
        return 'رياضة';
      case NewsCategory.culture:
        return 'ثقافة';
    }
  }
}

class FeedSource {
  const FeedSource({
    required this.id,
    required this.name,
    required this.feedUrl,
    required this.category,
    required this.monogram,
    this.limit = 8,
  });

  final String id;
  final String name;
  final String feedUrl;
  final NewsCategory category;
  final String monogram;
  final int limit;
}

class Article {
  const Article({
    required this.id,
    required this.sourceId,
    required this.sourceName,
    required this.sourceMonogram,
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
    required this.link,
    required this.publishedAt,
  });

  final String id;
  final String sourceId;
  final String sourceName;
  final String sourceMonogram;
  final NewsCategory category;
  final String title;
  final String summary;
  final String body;
  final String link;
  final DateTime publishedAt;

  int get readingMinutes {
    final words = body
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
    final estimate = (words / 170).ceil();
    if (estimate < 1) return 1;
    if (estimate > 60) return 60;
    return estimate;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'sourceId': sourceId,
      'sourceName': sourceName,
      'sourceMonogram': sourceMonogram,
      'category': category.name,
      'title': title,
      'summary': summary,
      'body': body,
      'link': link,
      'publishedAt': publishedAt.toUtc().toIso8601String(),
    };
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'];
    final category = NewsCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => NewsCategory.general,
    );
    final publishedRaw = json['publishedAt'];
    final published =
        publishedRaw is String ? DateTime.tryParse(publishedRaw) : null;
    return Article(
      id: _asString(json['id']),
      sourceId: _asString(json['sourceId']),
      sourceName: _asString(json['sourceName']),
      sourceMonogram: _asString(json['sourceMonogram'], fallback: 'م'),
      category: category,
      title: _asString(json['title']),
      summary: _asString(json['summary']),
      body: _asString(json['body']),
      link: _asString(json['link']),
      publishedAt:
          (published ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))
              .toUtc(),
    );
  }

  static String _asString(Object? value, {String fallback = ''}) {
    return value is String ? value : fallback;
  }
}

class FeedFetchResult {
  const FeedFetchResult({
    required this.source,
    required this.articles,
    this.failed = false,
  });

  final FeedSource source;
  final List<Article> articles;
  final bool failed;
}

abstract class FeedRepository {
  Future<List<FeedFetchResult>> fetchAll(List<FeedSource> sources);
}

const List<FeedSource> defaultFeedSources = <FeedSource>[
  FeedSource(
    id: 'aljazeera',
    name: 'الجزيرة نت',
    feedUrl:
        'https://www.aljazeera.net/aljazeerarss/a7c186be-1baa-4bd4-9d80-a84db769f779/73d0e1b4-532f-45ef-b135-bfdff8b8cab9',
    category: NewsCategory.general,
    monogram: 'ج',
    limit: 8,
  ),
  FeedSource(
    id: 'bbc-arabic',
    name: 'بي بي سي عربي',
    feedUrl: 'https://feeds.bbci.co.uk/arabic/rss.xml',
    category: NewsCategory.general,
    monogram: 'ب',
    limit: 8,
  ),
  FeedSource(
    id: 'sky-main',
    name: 'سكاي نيوز عربية',
    feedUrl: 'https://www.skynewsarabia.com/rss',
    category: NewsCategory.general,
    monogram: 'س',
    limit: 8,
  ),
  FeedSource(
    id: 'dw-arabic',
    name: 'دويتشه فيله',
    feedUrl: 'https://rss.dw.com/rdf/rss-ar-all',
    category: NewsCategory.general,
    monogram: 'د',
    limit: 8,
  ),
  FeedSource(
    id: 'france24',
    name: 'فرانس 24',
    feedUrl: 'https://www.france24.com/ar/rss',
    category: NewsCategory.world,
    monogram: 'ف',
    limit: 8,
  ),
  FeedSource(
    id: 'cnn-arabic',
    name: 'سي إن إن بالعربية',
    feedUrl: 'https://arabic.cnn.com/api/v1/rss/rss.xml',
    category: NewsCategory.world,
    monogram: 'C',
    limit: 8,
  ),
  FeedSource(
    id: 'sky-world',
    name: 'سكاي نيوز: العالم',
    feedUrl: 'https://www.skynewsarabia.com/rss/world.xml',
    category: NewsCategory.world,
    monogram: 'س',
    limit: 8,
  ),
  FeedSource(
    id: 'sky-business',
    name: 'سكاي نيوز: الاقتصاد',
    feedUrl: 'https://www.skynewsarabia.com/rss/business.xml',
    category: NewsCategory.business,
    monogram: 'س',
    limit: 8,
  ),
  FeedSource(
    id: 'amwal',
    name: 'أموال الغد',
    feedUrl: 'https://www.amwalalghad.com/feed',
    category: NewsCategory.business,
    monogram: 'أ',
    limit: 8,
  ),
  FeedSource(
    id: 'sky-tech',
    name: 'سكاي نيوز: التقنية',
    feedUrl: 'https://www.skynewsarabia.com/rss/technology.xml',
    category: NewsCategory.tech,
    monogram: 'س',
    limit: 8,
  ),
  FeedSource(
    id: 'tech-wd',
    name: 'عالم التقنية',
    feedUrl: 'https://www.tech-wd.com/wd/feed/',
    category: NewsCategory.tech,
    monogram: 'ع',
    limit: 8,
  ),
  FeedSource(
    id: 'arageek',
    name: 'أراجيك',
    feedUrl: 'https://www.arageek.com/feed',
    category: NewsCategory.tech,
    monogram: 'أ',
    limit: 8,
  ),
  FeedSource(
    id: 'sky-sport',
    name: 'سكاي نيوز: الرياضة',
    feedUrl: 'https://www.skynewsarabia.com/rss/sport.xml',
    category: NewsCategory.sport,
    monogram: 'س',
    limit: 10,
  ),
  FeedSource(
    id: 'sky-culture',
    name: 'سكاي نيوز: فنون',
    feedUrl: 'https://www.skynewsarabia.com/rss/varieties.xml',
    category: NewsCategory.culture,
    monogram: 'س',
    limit: 8,
  ),
];
