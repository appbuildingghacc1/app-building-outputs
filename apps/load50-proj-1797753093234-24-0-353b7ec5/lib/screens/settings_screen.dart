import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
  bool destructive = false,
}) async {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(actionLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

void _showMessage(BuildContext context, String message) {
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Settings')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverList.list(
              children: <Widget>[
                _SectionLabel(text: 'Appearance'),
                const SizedBox(height: 8),
                _SettingsCard(
                  children: <Widget>[
                    _ThemeTile(
                      icon: Icons.brightness_auto,
                      title: 'Follow system',
                      subtitle: 'Match your device setting',
                      selected: store.themeMode == ThemeMode.system,
                      onTap: () => store.setThemeMode(ThemeMode.system),
                    ),
                    const Divider(),
                    _ThemeTile(
                      icon: Icons.light_mode,
                      title: 'Light',
                      subtitle: 'Bright surfaces all day',
                      selected: store.themeMode == ThemeMode.light,
                      onTap: () => store.setThemeMode(ThemeMode.light),
                    ),
                    const Divider(),
                    _ThemeTile(
                      icon: Icons.dark_mode,
                      title: 'Dark',
                      subtitle: 'Calm low-light colours',
                      selected: store.themeMode == ThemeMode.dark,
                      onTap: () => store.setThemeMode(ThemeMode.dark),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionLabel(text: 'Your data'),
                const SizedBox(height: 8),
                _SettingsCard(
                  children: <Widget>[
                    _ActionTile(
                      icon: Icons.cleaning_services_outlined,
                      title: "Clear today's checks",
                      subtitle: 'Uncheck every habit for today only',
                      onTap: () {
                        HapticFeedback.selectionClick();
                        store.clearToday();
                        _showMessage(context, "Today's checklist is fresh");
                      },
                    ),
                    const Divider(),
                    _ActionTile(
                      icon: Icons.restart_alt,
                      title: 'Restore starter habits',
                      subtitle: 'Replace your list with the original four',
                      onTap: () async {
                        final bool ok = await _confirm(
                          context,
                          title: 'Restore starter habits?',
                          message:
                              'Your current habits and their history will be replaced with the starter list.',
                          actionLabel: 'Restore',
                          destructive: true,
                        );
                        if (ok) {
                          store.restoreStarterHabits();
                          _showMessage(context, 'Starter habits restored');
                        }
                      },
                    ),
                    const Divider(),
                    _ActionTile(
                      icon: Icons.delete_outline,
                      title: 'Reset all history',
                      subtitle: 'Keep habits, clear every past check',
                      color: scheme.error,
                      onTap: () async {
                        final bool ok = await _confirm(
                          context,
                          title: 'Reset all history?',
                          message:
                              'Every check from every day will be cleared. Your habits stay in the list. This cannot be undone.',
                          actionLabel: 'Reset',
                          destructive: true,
                        );
                        if (ok) {
                          store.clearHistory();
                          _showMessage(context, 'History cleared');
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionLabel(text: 'About'),
                const SizedBox(height: 8),
                _SettingsCard(
                  children: <Widget>[
                    const ListTile(
                      leading: Icon(Icons.eco_outlined),
                      title: Text('Load 24-0'),
                      subtitle: Text(
                        'A calm daily checklist for the habits that matter.',
                      ),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.lock_outline),
                      title: Text('Private by design'),
                      subtitle: Text(
                        'Everything stays on this device. No account needed.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Version 1.0.0',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: selected ? scheme.primary : scheme.onSurfaceVariant),
      title: Text(title),
      subtitle: Text(subtitle),
      selected: selected,
      trailing: Icon(
        selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected ? scheme.primary : scheme.outline,
        semanticLabel: selected ? 'Selected' : 'Not selected',
      ),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: color ?? scheme.onSurfaceVariant),
      title: Text(
        title,
        style: color == null ? null : TextStyle(color: color),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
