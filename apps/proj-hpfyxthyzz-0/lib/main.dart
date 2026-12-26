import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'controller.dart';
import 'screens/home_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/sources_screen.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  runApp(const MujazApp());
}

class MujazApp extends StatefulWidget {
  const MujazApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<MujazApp> createState() => _MujazAppState();
}

class _MujazAppState extends State<MujazApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppController.production();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موجز',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AppShell(controller: _controller),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<NavItemData> _items = <NavItemData>[
    NavItemData(
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
      label: 'لك',
    ),
    NavItemData(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
      label: 'المصادر',
    ),
    NavItemData(
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'المحفوظات',
    ),
  ];

  int _index = 0;

  void _selectTab(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final MujazPalette palette = MujazPalette.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          backgroundColor: palette.background,
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              HomeScreen(
                controller: widget.controller,
                onGoToSources: () => _selectTab(1),
              ),
              SourcesScreen(controller: widget.controller),
              SavedScreen(
                controller: widget.controller,
                onGoHome: () => _selectTab(0),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 8),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TactileNavBar(
                    items: _items,
                    index: _index,
                    onSelected: _selectTab,
                    savedCount: widget.controller.savedCount,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
