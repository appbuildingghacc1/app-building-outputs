import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_scope.dart';
import 'bank_controller.dart';
import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'theme.dart';
import 'widgets/primitives.dart';

void main() {
  runApp(const SodaBankApp());
}

class SodaBankApp extends StatefulWidget {
  const SodaBankApp({super.key});

  @override
  State<SodaBankApp> createState() => _SodaBankAppState();
}

class _SodaBankAppState extends State<SodaBankApp> {
  late final BankController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BankController();
    _controller.bootstrap();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'SODA BANK',
            debugShowCheckedModeBanner: false,
            theme: SodaTheme.light(),
            darkTheme: SodaTheme.dark(),
            themeMode: _controller.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final theme = Theme.of(context);
              final dark = theme.brightness == Brightness.dark;
              final c = theme.extension<SodaColors>() ??
                  (dark ? SodaColors.dark : SodaColors.light);
              final overlay = (dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: c.background,
                systemNavigationBarDividerColor: Colors.transparent,
                systemNavigationBarIconBrightness:
                    dark ? Brightness.light : Brightness.dark,
              );
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlay,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: AnimatedSwitcher(
              duration: sodaMotion(context, 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _homeFor(_controller),
            ),
          );
        },
      ),
    );
  }

  Widget _homeFor(BankController controller) {
    if (controller.isBootstrapping) {
      return const _BootSplash(key: ValueKey('boot'));
    }
    if (!controller.isAuthenticated) {
      return const AuthScreen(key: ValueKey('auth'));
    }
    return const HomeShell(key: ValueKey('shell'));
  }
}

class _BootSplash extends StatelessWidget {
  const _BootSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.soda;
    final texts = context.texts;
    return Semantics(
      label: 'جارٍ تجهيز SODA BANK',
      child: ExcludeSemantics(
        child: SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [c.cardStart, c.cardEnd],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: CustomPaint(painter: _SplashGlowPainter(c.gold)),
                ),
                SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SodaWordmark(
                          onDark: true,
                          markSize: 88,
                          showTagline: true,
                        ),
                        const SizedBox(height: 36),
                        SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: c.gold,
                            backgroundColor: c.gold.withValues(alpha: 0.18),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'جارٍ تجهيز محفظتك...',
                          style: texts.bodySmall?.copyWith(
                            color: c.cardMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashGlowPainter extends CustomPainter {
  const _SplashGlowPainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          gold.withValues(alpha: 0.16),
          gold.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: size.shortestSide * 0.62),
      );
    canvas.drawCircle(center, size.shortestSide * 0.62, glow);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = gold.withValues(alpha: 0.14);
    canvas.drawCircle(center, size.shortestSide * 0.46, ring);
    canvas.drawCircle(
      center,
      size.shortestSide * 0.68,
      ring..color = gold.withValues(alpha: 0.08),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashGlowPainter oldDelegate) {
    return oldDelegate.gold != gold;
  }
}
