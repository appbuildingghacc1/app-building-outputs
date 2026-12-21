import 'package:flutter/material.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.icon,
  });

  final String id;
  final String title;
  final IconData icon;
}
