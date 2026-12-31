import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import 'editor_screen.dart';
import 'guide_screen.dart';
import 'projects_screen.dart';
import 'template_gallery.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.appState,
    required this.onShowOnboarding,
  });

  final AppState appState;
  final VoidCallback onShowOnboarding;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  Future<void> _openEditor({AppProject? project, AppTemplate? template}) async {
    final resolvedTemplate = template ?? project!.template;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          appState: widget.appState,
          project: project,
          template: resolvedTemplate,
        ),
      ),
    );
    if (saved == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('تم حفظ المشروع بنجاح'),
          action: SnackBarAction(
            label: 'عرض مشروعي',
            onPressed: () {
              if (mounted) {
                setState(() => _tab = 1);
              }
            },
          ),
        ),
      );
    }
  }

  void _selectTab(int index) {
    HapticFeedback.selectionClick();
    setState(() => _tab = index);
  }

  Widget _projectsIcon(IconData icon, int count) {
    final child = Icon(icon);
    if (count == 0) return child;
    return Badge(label: Text('$count'), child: child);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final count = widget.appState.projects.length;
        return Scaffold(
          body: IndexedStack(
            index: _tab,
            children: [
              TemplateGallery(
                onUseTemplate: (template) => _openEditor(template: template),
              ),
              ProjectsScreen(
                appState: widget.appState,
                onBrowseTemplates: () => _selectTab(0),
                onEdit: (project) => _openEditor(project: project),
              ),
              GuideScreen(
                onStartBuilding: () => _selectTab(0),
                onReplayGuide: widget.onShowOnboarding,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _selectTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'القوالب',
              ),
              NavigationDestination(
                icon: _projectsIcon(Icons.folder_outlined, count),
                selectedIcon: _projectsIcon(Icons.folder_rounded, count),
                label: 'مشاريعي',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'الدليل',
              ),
            ],
          ),
        );
      },
    );
  }
}
