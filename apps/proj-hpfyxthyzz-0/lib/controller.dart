import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'key_value_store.dart';
import 'models.dart';
import 'rss_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required FeedRepository feed,
    required KeyValueStore store,
    List<FeedSource> sources = defaultFeedSources,
  })  : _feed = feed,
        _store = store,
        _sources = List<FeedSource>.unmodifiable(sources);

  factory AppController.production() {
    return AppController(feed: RssService(), store: SharedPrefsStore());
  }

  static const String _keySaved = 'mujaz.saved.v1';
  static const String _keyInterests = 'mujaz.interests.v1';
  static const String _keyDisabledSources = 'mujaz.disabled_sources.v1';
  static const String _keyFontScale = 'mujaz.font_scale.v1';

  static const String _unavailable = 'feed_unavailable';

  final FeedRepository _feed;
  final KeyValueStore _store;
  final List<FeedSource> _sources;

  final Map<String, List<Article>> _bySource = <String, List<Article>>{};
  final Map<String, bool> _failedSources = <String, bool>{};
  final Set<String> _disabledSourceIds = <String>{};
  final Set<NewsCategory> _interests = <NewsCategory>{};
  final List<Article> _saved = <Article>[];

  double _fontScale = 1.0;
  bool _isLoading = true;
  bool _initialized = false;
  bool _hasCompletedOnce = false;
  bool _disposed = false;
  String? _error;
  DateTime? _lastUpdated;
  Future<void>? _activeRefresh;

  bool get isLoading => _isLoading;

  bool get hasCompletedOnce => _hasCompletedOnce;

  String? get error => _error;

  DateTime? get lastUpdated => _lastUpdated;

  bool get isPersonalized => _interests.isNotEmpty;

  Set<NewsCategory> get interests => Set<NewsCategory>.unmodifiable(_interests);

  List<Article> get savedArticles => List<Article>.unmodifiable(_saved);

  int get savedCount => _saved.length;

  double get fontScale => _fontScale;

  List<FeedSource> get sources => _sources;

  int get enabledSourceCount =>
      _sources.where((FeedSource source) => isSourceEnabled(source.id)).length;

  int get disabledSourceCount =>
      _sources.where((FeedSource source) => !isSourceEnabled(source.id)).length;

  int get activeSourceCount => _sources
      .where((FeedSource source) =>
          isSourceEnabled(source.id) &&
          (_bySource[source.id]?.isNotEmpty ?? false))
      .length;

  List<FeedSource> get failedEnabledSources => _sources
      .where((FeedSource source) =>
          isSourceEnabled(source.id) && sourceFailed(source.id))
      .toList(growable: false);

  bool isSourceEnabled(String id) => !_disabledSourceIds.contains(id);

  bool sourceFailed(String id) => _failedSources[id] ?? false;

  int sourceArticleCount(String id) => _bySource[id]?.length ?? 0;

  bool isSaved(String id) => _saved.any((Article article) => article.id == id);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await _restorePreferences();
    await refresh();
  }

  Future<void> _restorePreferences() async {
    try {
      final String? raw = await _store.read(_keySaved);
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final Object? item in decoded) {
            if (item is Map) {
              final Article article =
                  Article.fromJson(Map<String, dynamic>.from(item));
              if (article.id.isNotEmpty &&
                  article.title.isNotEmpty &&
                  !_saved.any((Article saved) => saved.id == article.id)) {
                _saved.add(article);
              }
            }
          }
        }
      }
    } catch (_) {
      // Corrupt saved data is ignored and rebuilt as the user saves stories.
    }

    try {
      final String? raw = await _store.read(_keyInterests);
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is List) {
          _interests
            ..clear()
            ..addAll(decoded
                .whereType<String>()
                .map(_categoryFromName)
                .whereType<NewsCategory>());
        }
      }
    } catch (_) {
      // Keep default interests.
    }

    try {
      final String? raw = await _store.read(_keyDisabledSources);
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is List) {
          final Set<String> validIds =
              _sources.map((FeedSource source) => source.id).toSet();
          _disabledSourceIds
            ..clear()
            ..addAll(decoded.whereType<String>().where(validIds.contains));
        }
      }
    } catch (_) {
      // Keep every source enabled.
    }

    try {
      final String? raw = await _store.read(_keyFontScale);
      final double? parsed = double.tryParse(raw ?? '');
      if (parsed != null) _fontScale = _clampFontScale(parsed);
    } catch (_) {
      // Keep the default reading size.
    }

    _safeNotify();
  }

  NewsCategory? _categoryFromName(String name) {
    for (final NewsCategory category in NewsCategory.values) {
      if (category.name == name) return category;
    }
    return null;
  }

  double _clampFontScale(double value) {
    final double rounded = (value * 100).round() / 100;
    if (rounded < 0.9) return 0.9;
    if (rounded > 1.5) return 1.5;
    return rounded;
  }

  Future<void> refresh() {
    if (_activeRefresh != null) return _activeRefresh!;
    final Future<void> future = _runRefresh();
    _activeRefresh = future;
    return future.whenComplete(() {
      if (identical(_activeRefresh, future)) _activeRefresh = null;
    });
  }

  Future<void> _runRefresh() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    List<FeedFetchResult> results;
    try {
      results = await _feed.fetchAll(_sources);
    } catch (_) {
      results = _sources
          .map((FeedSource source) => FeedFetchResult(
              source: source, articles: const <Article>[], failed: true))
          .toList();
    }

    for (final FeedFetchResult result in results) {
      if (result.failed) {
        _failedSources[result.source.id] = true;
      } else {
        _failedSources.remove(result.source.id);
        _bySource[result.source.id] =
            List<Article>.unmodifiable(result.articles);
      }
    }

    _lastUpdated = DateTime.now();
    _hasCompletedOnce = true;
    _isLoading = false;

    final bool hasVisible = visibleArticles().isNotEmpty;
    final bool anyEnabledSuccess = results.any(
      (FeedFetchResult result) =>
          isSourceEnabled(result.source.id) &&
          !result.failed &&
          result.articles.isNotEmpty,
    );
    final bool hasEnabledCached = _sources.any(
      (FeedSource source) =>
          isSourceEnabled(source.id) &&
          (_bySource[source.id]?.isNotEmpty ?? false),
    );

    if (enabledSourceCount > 0 &&
        !hasVisible &&
        !hasEnabledCached &&
        !anyEnabledSuccess) {
      _error = _unavailable;
    } else {
      _error = null;
    }
    _safeNotify();
  }

  List<Article> visibleArticles({NewsCategory? category}) {
    final List<Article> collected = <Article>[];
    final Set<String> seenIds = <String>{};
    final Set<String> seenTitles = <String>{};

    for (final FeedSource source in _sources) {
      if (!isSourceEnabled(source.id)) continue;
      final List<Article>? articles = _bySource[source.id];
      if (articles == null) continue;
      for (final Article article in articles) {
        if (category != null && article.category != category) continue;
        final String titleKey = _titleKey(article.title);
        if (!seenIds.add(article.id)) continue;
        if (titleKey.isNotEmpty && !seenTitles.add(titleKey)) continue;
        collected.add(article);
      }
    }

    if (category != null) {
      collected.sort(
          (Article a, Article b) => b.publishedAt.compareTo(a.publishedAt));
      return collected;
    }

    final DateTime now = DateTime.now().toUtc();
    final Set<NewsCategory> savedCategories =
        _saved.map((Article article) => article.category).toSet();
    final Map<String, double> scores = <String, double>{};
    for (final Article article in collected) {
      final double hours = now.difference(article.publishedAt).inMinutes / 60.0;
      double recency = 48.0 - hours * 0.6;
      if (recency < 0) recency = 0;
      double score = recency;
      if (_interests.contains(article.category)) score += 60;
      if (savedCategories.contains(article.category)) score += 6;
      scores[article.id] = score;
    }

    collected.sort((Article a, Article b) {
      final int byScore = (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0);
      if (byScore != 0) return byScore;
      return b.publishedAt.compareTo(a.publishedAt);
    });
    return collected;
  }

  String _titleKey(String title) {
    String normalized = title.toLowerCase();
    normalized = normalized.replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '');
    normalized =
        normalized.replaceAll(RegExp(r'[^a-z0-9\u0621-\u064A]+'), ' ').trim();
    if (normalized.startsWith('عاجل ')) {
      normalized = normalized.substring(6).trim();
    }
    return normalized;
  }

  bool toggleSaved(Article article) {
    final int index =
        _saved.indexWhere((Article saved) => saved.id == article.id);
    final bool nowSaved;
    if (index >= 0) {
      _saved.removeAt(index);
      nowSaved = false;
    } else {
      _saved.insert(0, article);
      nowSaved = true;
    }
    _safeNotify();
    unawaited(_persistSaved());
    return nowSaved;
  }

  void restoreSaved(Article article) {
    if (isSaved(article.id)) return;
    _saved.insert(0, article);
    _safeNotify();
    unawaited(_persistSaved());
  }

  Future<void> _persistSaved() async {
    try {
      await _store.write(
        _keySaved,
        jsonEncode(_saved.map((Article article) => article.toJson()).toList()),
      );
    } catch (_) {
      // Saving remains available for this session even if storage is unavailable.
    }
  }

  void setInterests(Iterable<NewsCategory> categories) {
    final Set<NewsCategory> next = categories.toSet();
    if (setEquals(_interests, next)) return;
    _interests
      ..clear()
      ..addAll(next);
    _safeNotify();
    unawaited(_persistInterests());
  }

  Future<void> _persistInterests() async {
    try {
      await _store.write(
        _keyInterests,
        jsonEncode(
            _interests.map((NewsCategory category) => category.name).toList()),
      );
    } catch (_) {
      // Keep the in-memory selection.
    }
  }

  void setSourceEnabled(String id, bool enabled) {
    final bool changed =
        enabled ? _disabledSourceIds.remove(id) : _disabledSourceIds.add(id);
    if (!changed) return;
    _safeNotify();
    unawaited(_persistDisabledSources());
  }

  void enableAllSources() {
    if (_disabledSourceIds.isEmpty) return;
    _disabledSourceIds.clear();
    _safeNotify();
    unawaited(_persistDisabledSources());
  }

  Future<void> _persistDisabledSources() async {
    try {
      await _store.write(
          _keyDisabledSources, jsonEncode(_disabledSourceIds.toList()));
    } catch (_) {
      // Keep the in-memory source selection.
    }
  }

  void setFontScale(double value) {
    final double next = _clampFontScale(value);
    if (next == _fontScale) return;
    _fontScale = next;
    _safeNotify();
    unawaited(_persistFontScale());
  }

  Future<void> _persistFontScale() async {
    try {
      await _store.write(_keyFontScale, _fontScale.toString());
    } catch (_) {
      // Keep the in-memory reading size.
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
