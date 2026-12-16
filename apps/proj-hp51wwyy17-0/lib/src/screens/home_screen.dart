import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_scope.dart';
import '../state/notes_store.dart';
import '../theme/app_theme.dart';
import '../utils/note_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_tile.dart';
import '../widgets/tactile_scale.dart';
import 'note_editor_screen.dart';

enum _NoteAction { edit, delete }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _openEditor([Note? note]) async {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    final saved = await Navigator.of(context).push(noteEditorRoute(note: note));
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('تم حفظ الملاحظة')),
        );
    }
  }

  Future<void> _showNoteActions(Note note) async {
    HapticFeedback.selectionClick();
    final action = await showModalBottomSheet<_NoteAction>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    note.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  leading: Icon(Icons.edit_outlined, color: scheme.onSurface),
                  title: Text('تعديل الملاحظة',
                      style: theme.textTheme.titleMedium),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_NoteAction.edit),
                ),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: scheme.error,
                  ),
                  title: Text(
                    'حذف الملاحظة',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.error),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_NoteAction.delete),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) {
      return;
    }
    if (action == _NoteAction.edit) {
      await _openEditor(note);
    } else if (action == _NoteAction.delete) {
      await _confirmDelete(note);
    }
  }

  Future<void> _confirmDelete(Note note) async {
    final store = NotesScope.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 30,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'حذف الملاحظة؟',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'سيتم حذف «${note.displayTitle}» من هذا الجهاز. '
                  'يمكنك التراجع فورًا بعد الحذف.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(false),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.error,
                          foregroundColor: scheme.onError,
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        child: const Text('حذف'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    HapticFeedback.mediumImpact();
    final persisted = await store.delete(note.id);
    if (!mounted) {
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            persisted
                ? 'تم حذف الملاحظة'
                : 'حُذفت الملاحظة، لكن تعذّر تحديث الحفظ على جهازك',
          ),
          action: SnackBarAction(
            label: 'تراجع',
            onPressed: () {
              store.restore(note);
            },
          ),
        ),
      );
  }

  void _retryLoad() {
    NotesScope.of(context).load();
  }

  @override
  Widget build(BuildContext context) {
    final store = NotesScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = _query.trim();
    final notes = store.search(_query);

    final subtitle = store.isLoading
        ? 'جارٍ تحميل ملاحظاتك…'
        : store.loadFailed
            ? 'تعذّر تحميل الملاحظات'
            : query.isEmpty
                ? formatNoteCount(store.count)
                : 'نتائج البحث: ${notes.length}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملاحظاتي',
                          key: const Key('home_title'),
                          style: theme.textTheme.displaySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          key: const Key('notes_subtitle'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      Icons.edit_note_rounded,
                      size: 28,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                key: const Key('search_field'),
                controller: _searchController,
                focusNode: _searchFocus,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث في ملاحظاتك',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _clearSearch,
                          tooltip: 'مسح البحث',
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            Expanded(
              child: _buildContent(
                context,
                store: store,
                notes: notes,
                query: query,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _NewNoteDock(
        onPressed: () => _openEditor(),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required NotesStore store,
    required List<Note> notes,
    required String query,
  }) {
    if (store.isLoading) {
      return const _NotesSkeleton();
    }

    if (store.loadFailed && store.count == 0) {
      return EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'تعذّر تحميل الملاحظات',
        message: 'حدثت مشكلة أثناء قراءة الملاحظات المحفوظة على جهازك. '
            'حاول مرة أخرى.',
        isError: true,
        action: OutlinedButton.icon(
          onPressed: _retryLoad,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('إعادة المحاولة'),
        ),
      );
    }

    if (store.count == 0) {
      return const EmptyState(
        icon: Icons.edit_note_rounded,
        title: 'لا توجد ملاحظات بعد',
        message: 'ابدأ بتدوين فكرة أو مهمة. اضغط «ملاحظة جديدة» في الأسفل، '
            'وستُحفظ على جهازك.',
      );
    }

    if (notes.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'لا توجد نتائج',
        message: 'لم نجد ملاحظة تطابق «$query». '
            'جرّب كلمة أخرى أو امسح البحث.',
        action: TextButton.icon(
          onPressed: _clearSearch,
          icon: const Icon(Icons.close_rounded),
          label: const Text('مسح البحث'),
        ),
      );
    }

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return Padding(
          key: ValueKey(note.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: NoteTile(
            note: note,
            onTap: () => _openEditor(note),
            onMenu: () => _showNoteActions(note),
          ),
        );
      },
    );
  }
}

class _NewNoteDock extends StatelessWidget {
  const _NewNoteDock({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: TactileScale(
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                key: const Key('new_note_button'),
                onPressed: onPressed,
                icon: const Icon(Icons.add_rounded),
                label: const Text('ملاحظة جديدة'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesSkeleton extends StatelessWidget {
  const _NotesSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'جارٍ تحميل الملاحظات',
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            height: 104,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          );
        },
      ),
    );
  }
}
