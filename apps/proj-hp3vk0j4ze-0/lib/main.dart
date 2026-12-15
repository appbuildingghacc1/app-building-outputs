import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'state/car_spot_controller.dart';
import 'state/car_spot_scope.dart';
import 'theme/carspot_theme.dart';

void main() {
  runApp(const CarSpotApp());
}

class CarSpotApp extends StatefulWidget {
  const CarSpotApp({super.key, this.controller});

  final CarSpotController? controller;

  @override
  State<CarSpotApp> createState() => _CarSpotAppState();
}

class _CarSpotAppState extends State<CarSpotApp> {
  late final CarSpotController _controller =
      widget.controller ?? CarSpotController();

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CarSpotScope(
      controller: _controller,
      child: MaterialApp(
        title: 'CarSpot',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: buildCarSpotTheme(Brightness.light),
        darkTheme: buildCarSpotTheme(Brightness.dark),
        home: const AppShell(),
      ),
    );
  }
}
