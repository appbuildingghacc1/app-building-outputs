import 'package:flutter/material.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  final List<AppProject> _projects = [];
  int _counter = 0;

  List<AppProject> get projects => List.unmodifiable(_projects);

  AppProject saveProject({
    AppProject? existing,
    required AppTemplate template,
    required String name,
    required String tagline,
    required Color accent,
    required Set<String> features,
  }) {
    final now = DateTime.now();
    if (existing != null) {
      existing
        ..name = name
        ..tagline = tagline
        ..accent = accent
        ..features = {...features}
        ..updatedAt = now;
      _projects.removeWhere((project) => project.id == existing.id);
      _projects.insert(0, existing);
      notifyListeners();
      return existing;
    }

    _counter++;
    final project = AppProject(
      id: 'project-$_counter-${now.microsecondsSinceEpoch}',
      template: template,
      name: name,
      tagline: tagline,
      accent: accent,
      features: {...features},
      updatedAt: now,
    );
    _projects.insert(0, project);
    notifyListeners();
    return project;
  }

  void deleteProject(String id) {
    final before = _projects.length;
    _projects.removeWhere((project) => project.id == id);
    if (_projects.length != before) {
      notifyListeners();
    }
  }
}
