import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../formatters.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'reader_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onGoHome,
  });

  final AppController controller;
  final VoidCallback onGoHome;

  void _openArticle(BuildContext context, Article article) {
    HapticFeedback.selectionClick();
    openReader(context, controller, article);
  }

  void _removeArticle(BuildContext context, Article article) {
    toggleSavedWithFeedback(controller, article);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('أُزيلت من المحفوظات'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            HapticFeedback.selectionClick();
            controller.restoreSaved(article);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<Article> saved = controller.savedArticles;

    return ScreenFrame(
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'اقرأ على مهلك',
                  style: text.labelMedium?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'المحفوظات',
                  style: text.displayLarge?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  saved.isEmpty
                      ? 'قصصك المحفوظة للرجوع إليها في أي وقت.'
                      : '${savedCountLabel(saved.length)} بانتظارك. اقرأها على مهلك في أي وقت.',
                  style: text.bodySmall?.copyWith(
                    fontSize: 13.5,
                    height: 1.65,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: saved.isEmpty
                ? LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: constraints.maxHeight),
                          child: StateView(
                            icon: Icons.bookmark_border_rounded,
                            title: 'لا شيء محفوظ بعد',
                            message:
                                'اضغط علامة الحفظ في أي قصة، وستجدها هنا في أي وقت، حتى دون اتصال.',
                            actionLabel: 'تصفّح الموجز',
                            actionIcon: Icons.auto_awesome_rounded,
                            onAction: onGoHome,
                          ),
                        ),
                      );
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: saved.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Article article = saved[index];
                      return ArticleCard(
                        key: ValueKey<String>(article.id),
                        article: article,
                        saved: true,
                        onTap: () => _openArticle(context, article),
                        onToggleSave: () => _removeArticle(context, article),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
