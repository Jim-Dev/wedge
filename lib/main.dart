import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/screens/home_screen.dart';
import 'package:wenge/utils/theme.dart';

void main() {
  runApp(const ProviderScope(child: WengeApp()));
}

/// Root application widget.
class WengeApp extends StatefulWidget {
  const WengeApp({super.key});

  @override
  State<WengeApp> createState() => _WengeAppState();
}

class _WengeAppState extends State<WengeApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wenge',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: _themeMode,
      home: HomeScreen(onToggleTheme: _toggleTheme),
    );
  }
}
