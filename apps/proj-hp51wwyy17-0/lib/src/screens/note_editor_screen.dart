import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/tactile_scale.dart';

Route<Note> noteEditorRoute({Note? note}) {
  return PageRouteBuilder<Note>(
    pageBuilder: (context, animation, secondaryAnimation) =>
        NoteEditorScreen(note: note),
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.of(context).disableAnimations) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  final FocusNode _bodyFocus = FocusNode();

  bool _saving = false;
  String? _saveError;

  bool get _isNewNote => widget.note == null;

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty ||
      _bodyController.text.trim().isNotEmpty;

  bool get _isDirty {
    final originalTitle = widget.note?.title ?? '';
    final originalBody = widget.note?.body ?? '';
    return _titleController.text.trim() != originalTitle.trim() ||
        _bodyController.text.trim() != originalBody.trim();
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    if (_saving) {
      return;
    }
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تجاهل التعديلات؟'),
          content: const Text(
            'لديك تغييرات لم تُحفظ. إذا خرجت الآن فستفقد هذه التغييرات.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('متابعة التعديل'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('تجاهل'),
            ),
          ],
        );
      },
    );

    if (discard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (!_canSave || _saving) {
      return;
    }
    FocusScope.of(context).unfocus();

    final store = NotesScope.of(context);
    final now = DateTime.now();
    final note = Note(
      id: widget.note?.id ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() {
      _saving = true;
      _saveError = null;
    });

    final saved = await store.save(note);
    if (!mounted) {
      return;
    }

    if (saved) {
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(note);
    } else {
      setState(() {
        _saving = false;
        _saveError = 'تعذّر حفظ الملاحظة على جهازك. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return PopScope<Note>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _handleBack,
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(_isNewNote ? 'ملاحظة جديدة' : 'تعديل الملاحظة'),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: TextField(
                        controller: _titleController,
                        autofocus: _isNewNote,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _bodyFocus.requestFocus(),
                        onChanged: (_) => setState(() => _saveError = null),
                        maxLines: null,
                        style: theme.textTheme.headlineSmall,
                        decoration: InputDecoration(
                          hintText: 'العنوان',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintStyle: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onSurfaceVariant
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                      child: Divider(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _bodyController,
                        focusNode: _bodyFocus,
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        onChanged: (_) => setState(() => _saveError = null),
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
                        decoration: InputDecoration(
                          hintText: 'اكتب ملاحظتك هنا…',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.fromLTRB(20, 12, 20, 24),
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_saveError != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: Text(
                            _saveError!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      TactileScale(
                        child: SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: _canSave && !_saving ? _save : null,
                            icon: _saving
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: scheme.onPrimary,
                                    ),
                                  )
                                : const Icon(Icons.check_rounded),
                            label: Text(
                              _saving ? 'جارٍ الحفظ…' : 'حفظ الملاحظة',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'تُحفظ الملاحظات على جهازك فقط.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
