import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_store.dart';

void main() => runApp(const RecipeBoxApp());

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  late final RecipeStore _store = RecipeStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFFB5542D);

    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(store: _store),
    );
  }
}
