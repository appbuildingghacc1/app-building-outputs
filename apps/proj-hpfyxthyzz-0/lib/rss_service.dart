import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'formatters.dart';
import 'models.dart';

class RssService implements FeedRepository {
  static const String _userAgent =
      'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';

  @override
  Future<List<FeedFetchResult>> fetchAll(List<FeedSource> sources) async {
    final http.Client client = http.Client();
    try {
      return await Future.wait<FeedFetchResult>(
        sources.map((FeedSource source) => _fetchOne(client, source)),
      );
    } finally {
      client.close();
    }
  }

  Future<FeedFetchResult> _fetchOne(
      http.Client client, FeedSource source) async {
    try {
      final http.Response response = await client.get(
        Uri.parse(source.feedUrl),
        headers: const <String, String>{
          'User-Agent': _userAgent,
          'Accept':
              'application/rss+xml, application/atom+xml, application/xml;q=0.9, text/xml;q=0.8, */*;q=0.5',
          'Accept-Language': 'ar,en;q=0.7',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return FeedFetchResult(
            source: source, articles: const <Article>[], failed: true);
      }

      final String decoded =
          utf8.decode(response.bodyBytes, allowMalformed: true);
      final List<Article> articles = parseFeedXml(decoded, source);
      if (articles.isEmpty) {
        return FeedFetchResult(
            source: source, articles: const <Article>[], failed: true);
      }
      return FeedFetchResult(source: source, articles: articles);
    } catch (_) {
      return FeedFetchResult(
          source: source, articles: const <Article>[], failed: true);
    }
  }

  List<Article> parseFeedXml(String xmlText, FeedSource source) {
    if (xmlText.trim().isEmpty) return const <Article>[];
    final XmlDocument document = XmlDocument.parse(xmlText);
    final Iterable<XmlElement> nodes =
        document.rootElement.descendantElements.where(
      (XmlElement element) =>
          element.name.local == 'item' || element.name.local == 'entry',
    );
    final Uri baseUri = Uri.parse(source.feedUrl);
    final List<Article> parsed = <Article>[];
    final Set<String> seenIds = <String>{};
    final Set<String> seenLinks = <String>{};

    for (final XmlElement node in nodes) {
      final String title =
          cleanTitle(_childText(node, const <String>['title']));
      if (title.length < 3) continue;

      String rawLink = _extractLink(node);
      if (rawLink.isEmpty) {
        final String guid = _childText(node, const <String>['guid', 'id']);
        if (guid.startsWith('http://') || guid.startsWith('https://')) {
          rawLink = guid;
        }
      }
      if (rawLink.isEmpty) continue;

      String link;
      try {
        link = baseUri.resolve(rawLink.trim()).toString();
      } catch (_) {
        continue;
      }
      if (!link.startsWith('http://') && !link.startsWith('https://')) continue;

      final String guid = _childText(node, const <String>['guid', 'id']);
      final String id =
          '${source.id}-${stableHash(guid.isNotEmpty ? guid : link)}';
      if (!seenIds.add(id) || !seenLinks.add(link)) continue;

      final String dateRaw = _childText(
        node,
        const <String>['pubDate', 'published', 'updated', 'date', 'created'],
      );
      final DateTime publishedAt = parseFeedDate(dateRaw);

      final String descriptionRaw = _childText(
        node,
        const <String>['description', 'summary', 'subtitle'],
      );
      final String contentRaw = _childText(
        node,
        const <String>['encoded', 'content'],
      );
      final String descriptionClean = cleanBodyText(descriptionRaw);
      final String contentClean = cleanBodyText(contentRaw);
      final String body = contentClean.length > descriptionClean.length
          ? contentClean
          : descriptionClean;
      final String summary = makeSummary(
          descriptionClean.isEmpty ? contentClean : descriptionClean, body);

      parsed.add(
        Article(
          id: id,
          sourceId: source.id,
          sourceName: source.name,
          sourceMonogram: source.monogram,
          category: source.category,
          title: title,
          summary: summary,
          body: body.isEmpty ? summary : body,
          link: link,
          publishedAt: publishedAt,
        ),
      );
    }

    parsed
        .sort((Article a, Article b) => b.publishedAt.compareTo(a.publishedAt));
    if (parsed.length > source.limit) {
      return parsed.sublist(0, source.limit);
    }
    return parsed;
  }

  String _childText(XmlElement parent, List<String> localNames) {
    for (final XmlElement child in parent.childElements) {
      if (!localNames.contains(child.name.local)) continue;
      final String text = child.innerText.trim();
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  String _extractLink(XmlElement item) {
    String fallback = '';
    for (final XmlElement child in item.childElements) {
      if (child.name.local != 'link') continue;
      final String? href = child.getAttribute('href');
      if (href != null && href.trim().isNotEmpty) {
        final String? rel = child.getAttribute('rel');
        if (rel == null || rel == 'alternate') return href.trim();
        if (fallback.isEmpty) fallback = href.trim();
      } else {
        final String text = child.innerText.trim();
        if (text.isNotEmpty) return text;
      }
    }
    return fallback;
  }
}
