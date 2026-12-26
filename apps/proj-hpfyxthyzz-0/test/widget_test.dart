import 'package:flutter_app/controller.dart';
import 'package:flutter_app/key_value_store.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFeedRepository implements FeedRepository {
  _FakeFeedRepository(this.articles);

  final List<Article> articles;

  @override
  Future<List<FeedFetchResult>> fetchAll(List<FeedSource> sources) async {
    return <FeedFetchResult>[
      FeedFetchResult(source: sources.first, articles: articles),
    ];
  }
}

void main() {
  testWidgets('shows the personal brief and navigates between tabs',
      (WidgetTester tester) async {
    final FeedSource source = defaultFeedSources.first;
    final DateTime now = DateTime.now().toUtc();
    final List<Article> articles = <Article>[
      Article(
        id: 'story-1',
        sourceId: source.id,
        sourceName: source.name,
        sourceMonogram: source.monogram,
        category: NewsCategory.general,
        title: 'قرار جديد لتنظيم العمل عن بُعد في القطاع الحكومي',
        summary:
            'تفاصيل القرار الجديد وأثره على موظفي القطاع الحكومي خلال الأشهر المقبلة.',
        body:
            'تفاصيل القرار الجديد وأثره على موظفي القطاع الحكومي خلال الأشهر المقبلة، مع توضيح آلية التطبيق في الجهات الحكومية.',
        link: 'https://example.com/story-1',
        publishedAt: now.subtract(const Duration(minutes: 12)),
      ),
      Article(
        id: 'story-2',
        sourceId: 'sky-business',
        sourceName: 'سكاي نيوز: الاقتصاد',
        sourceMonogram: 'س',
        category: NewsCategory.business,
        title: 'الأسواق الخليجية تغلق مرتفعة مع صعود قطاع الطاقة',
        summary:
            'أسواق المال الخليجية تنهي الجلسة على ارتفاع بدعم من أسهم الطاقة والبنوك.',
        body:
            'أسواق المال الخليجية تنهي الجلسة على ارتفاع بدعم من أسهم الطاقة والبنوك، وسط تداولات نشطة.',
        link: 'https://example.com/story-2',
        publishedAt: now.subtract(const Duration(minutes: 35)),
      ),
      Article(
        id: 'story-3',
        sourceId: 'sky-tech',
        sourceName: 'سكاي نيوز: التقنية',
        sourceMonogram: 'س',
        category: NewsCategory.tech,
        title: 'هاتف جديد بشاشة قابلة للطي يصل إلى الأسواق قريبًا',
        summary:
            'الشركة تكشف عن موعد طرح هاتفها القابل للطي مع مواصفات محسّنة للبطارية.',
        body:
            'الشركة تكشف عن موعد طرح هاتفها القابل للطي مع مواصفات محسّنة للبطارية وكاميرا أكثر تطورًا.',
        link: 'https://example.com/story-3',
        publishedAt: now.subtract(const Duration(hours: 1)),
      ),
      Article(
        id: 'story-4',
        sourceId: 'sky-sport',
        sourceName: 'سكاي نيوز: الرياضة',
        sourceMonogram: 'س',
        category: NewsCategory.sport,
        title: 'فوز ثمين يقرب الفريق من صدارة جدول الدوري',
        summary:
            'الفريق يحقق فوزًا ثمينًا في الجولة الأخيرة ويقلص الفارق مع المتصدر.',
        body:
            'الفريق يحقق فوزًا ثمينًا في الجولة الأخيرة ويقلص الفارق مع المتصدر قبل مواجهة قمة مرتقبة.',
        link: 'https://example.com/story-4',
        publishedAt: now.subtract(const Duration(hours: 2)),
      ),
      Article(
        id: 'story-5',
        sourceId: 'sky-world',
        sourceName: 'سكاي نيوز: العالم',
        sourceMonogram: 'س',
        category: NewsCategory.world,
        title: 'محادثات إقليمية لخفض التصعيد في المنطقة',
        summary:
            'جولة جديدة من المحادثات الإقليمية تبحث سبل خفض التصعيد وتثبيت التهدئة.',
        body:
            'جولة جديدة من المحادثات الإقليمية تبحث سبل خفض التصعيد وتثبيت التهدئة، وفق ما أعلنته مصادر دبلوماسية.',
        link: 'https://example.com/story-5',
        publishedAt: now.subtract(const Duration(hours: 3)),
      ),
    ];

    final AppController controller = AppController(
      feed: _FakeFeedRepository(articles),
      store: MemoryKeyValueStore(),
      sources: <FeedSource>[source],
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(MujazApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('موجزك اليوم'), findsOneWidget);
    expect(find.text('قرار جديد لتنظيم العمل عن بُعد في القطاع الحكومي'),
        findsOneWidget);
    expect(find.text('كل الأخبار'), findsOneWidget);

    await tester.tap(find.text('المصادر'));
    await tester.pumpAndSettle();
    expect(find.text('اهتماماتك'), findsOneWidget);

    await tester.tap(find.text('المحفوظات'));
    await tester.pumpAndSettle();
    expect(find.text('لا شيء محفوظ بعد'), findsOneWidget);
  });
}
