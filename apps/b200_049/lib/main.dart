import 'package:flutter/material.dart';

import 'data/recipe_store.dart';
import 'screens/recipe_list_screen.dart';

void main() {
  runApp(RecipeBoxApp(store: RecipeStore()));
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key, required this.store});

  final RecipeStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_049',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE07A5F),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE07A5F),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(store: store),
    );
  }
}
