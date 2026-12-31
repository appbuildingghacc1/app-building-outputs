import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../helpers.dart';
import '../models.dart';
import 'preview_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.appState,
    this.project,
    required this.template,
  });

  final AppState appState;
  final AppProject? project;
  final AppTemplate template;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _nameController;
  late final TextEditingController _taglineController;
  late final List<String> _availableFeatures;
  late Color _accent;
  late Set<String> _features;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    final template = widget.template;
    _nameController = TextEditingController(text: project?.name ?? template.name);
    _taglineController = TextEditingController(
      text: project?.tagline ?? template.tagline,
    );
    _accent = project?.accent ?? template.color;
    _features = {...(project?.features ?? template.features)};
    _availableFeatures = [
      ...template.features,
      ..._features.where((feature) => !template.features.contains(feature)),
    ];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  String get _effectiveTagline {
    final value = _taglineController.text.trim();
    return value.isEmpty ? widget.template.tagline : value;
  }

  bool _validateName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      HapticFeedback.lightImpact();
      setState(() => _nameError = 'أدخل اسماً للتطبيق');
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
      return false;
    }
    if (_nameError != null) {
      setState(() => _nameError = null);
    }
    return true;
  }

  void _save() {
    if (!_validateName()) return;
    widget.appState.saveProject(
      existing: widget.project,
      template: widget.template,
      name: _nameController.text.trim(),
      tagline: _effectiveTagline,
      accent: _accent,
      features: _features,
    );
    HapticFeedback.mediumImpact();
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openPreview() async {
    if (!_validateName()) return;
    HapticFeedback.selectionClick();
    final draft = AppProject(
      id: widget.project?.id ?? 'preview',
      template: widget.template,
      name: _nameController.text.trim(),
      tagline: _effectiveTagline,
      accent: _accent,
      features: {..._features},
      updatedAt: DateTime.now(),
    );
    final shouldSave = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PreviewScreen(project: draft)),
    );
    if (shouldSave == true && mounted) {
      _save();
    }
  }

  Future<void> _addFeature() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('ميزة جديدة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 20,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'مثال: دفع سريع',
              prefixIcon: Icon(Icons.add_circle_outline_rounded),
            ),
            onSubmitted: (text) {
              Navigator.of(dialogContext).pop(text.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(controller.text.trim());
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    setState(() {
      if (!_availableFeatures.contains(value)) {
        _availableFeatures.add(value);
      }
      _features.add(value);
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accentTint = readableAccent(context, widget.template.color);
    final isNew = widget.project == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'مشروع جديد' : 'تعديل المشروع'),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: TextButton(
              onPressed: _save,
              child: const Text('حفظ'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: accentTint.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          widget.template.icon,
                          color: accentTint,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'القالب الأساسي',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.template.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'اسم التطبيق',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'مثال: متجري الصغير',
                    errorText: _nameError,
                    prefixIcon: const Icon(Icons.title_rounded),
                  ),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'الوصف المختصر',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _taglineController,
                  maxLines: 2,
                  maxLength: 80,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'جملة قصيرة تظهر تحت اسم التطبيق',
                    helperText: 'اتركه فارغاً لاستخدام وصف القالب',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'اللون الرئيسي',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final choice in accentChoices)
                      _AccentDot(
                        choice: choice,
                        selected: _accent == choice.color,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _accent = choice.color);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'المزايا',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'اختر المزايا التي ستظهر في تطبيقك، أو أضف ميزة خاصة بك.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final feature in _availableFeatures)
                      FilterChip(
                        label: Text(feature),
                        selected: _features.contains(feature),
                        onSelected: (selected) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (selected) {
                              _features.add(feature);
                            } else {
                              _features.remove(feature);
                            }
                          });
                        },
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('إضافة ميزة'),
                      onPressed: _addFeature,
                    ),
                  ],
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openPreview,
                    icon: const Icon(Icons.visibility_rounded),
                    label: const Text('معاينة التطبيق'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final AccentChoice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: 'اللون ${choice.name}',
      child: Tooltip(
        message: choice.name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: choice.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? scheme.onSurface
                        : scheme.outlineVariant.withValues(alpha: 0.6),
                    width: selected ? 3 : 1,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                choice.name,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
