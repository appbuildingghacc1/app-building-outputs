import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/library_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/taste_screen.dart';
import 'theme.dart';

void main() {
  runApp(const ReaderApp());
}

class ReaderApp extends StatefulWidget {
  const ReaderApp({super.key, this.state});

  final ReaderState? state;

  @override
  State<ReaderApp> createState() => _ReaderAppState();
}

class _ReaderAppState extends State<ReaderApp> {
  late final ReaderState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? ReaderState();
    _state.loadDemoLibrary();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final accent = _state.accentColor;
        return MaterialApp(
          title: 'قارئي المريح',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(seed: accent, brightness: Brightness.light),
          darkTheme: buildAppTheme(seed: accent, brightness: Brightness.dark),
          themeMode: ThemeMode.system,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: RootShell(state: _state),
        );
      },
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.state});

  final ReaderState state;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _openReader(String documentId) {
    widget.state.selectDocument(documentId);
    setState(() => _index = 1);
  }

  void _selectTab(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _continueFromTaste() {
    setState(() {
      _index = widget.state.selectedDocument != null ? 1 : 0;
    });
  }

  Widget _buildScreen() {
    switch (_index) {
      case 0:
        return LibraryScreen(
          key: const ValueKey<String>('library'),
          state: widget.state,
          onOpenReader: _openReader,
        );
      case 1:
        return ReaderScreen(
          key: const ValueKey<String>('reader'),
          state: widget.state,
          onOpenLibrary: () => _selectTab(0),
          onOpenTaste: () => _selectTab(2),
        );
      default:
        return TasteScreen(
          key: const ValueKey<String>('taste'),
          state: widget.state,
          onContinue: _continueFromTaste,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) {
          setState(() => _index = 0);
        }
      },
      child: ColoredBox(
        color: scheme.surface,
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final curved = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      );
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.025, 0),
                            end: Offset.zero,
                          ).animate(curved),
                          child: child,
                        ),
                      );
                    },
                    child: _buildScreen(),
                  ),
                ),
                NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _selectTab,
                  destinations: const <NavigationDestination>[
                    NavigationDestination(
                      icon: Icon(Icons.local_library_outlined),
                      selectedIcon: Icon(Icons.local_library_rounded),
                      label: 'المكتبة',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.chrome_reader_mode_outlined),
                      selectedIcon: Icon(Icons.chrome_reader_mode_rounded),
                      label: 'القراءة',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.palette_outlined),
                      selectedIcon: Icon(Icons.palette_rounded),
                      label: 'الذوق',
                    ),
                  ],
                ),
              ],
            ),
            if (state.isImporting)
              Positioned.fill(
                child: _ImportOverlay(
                  progress: state.importProgress,
                  stage: state.importStage,
                  scheme: scheme,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ImportOverlay extends StatelessWidget {
  const _ImportOverlay({
    required this.progress,
    required this.stage,
    required this.scheme,
  });

  final double progress;
  final String stage;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = progress.clamp(0.0, 1.0).toDouble();
    final percent = (value * 100).round();

    return Stack(
      children: <Widget>[
        ModalBarrier(
          dismissible: false,
          color: scheme.scrim.withValues(alpha: 0.42),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Semantics(
                liveRegion: true,
                label: 'جارٍ تحويل الملف',
                child: Material(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(28),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ExcludeSemantics(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: scheme.onPrimaryContainer,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'جارٍ تحويل ملفك',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          stage.isEmpty ? 'نقرأ الصفحات ونرتّب النص لك' : stage,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$percent%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
