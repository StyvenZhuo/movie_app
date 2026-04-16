import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'views/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: CineScopeApp()));
}

class CineScopeApp extends StatelessWidget {
  const CineScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineScope',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F6F2),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B3C5D),
          brightness: Brightness.light,
        ),
        textTheme: Theme.of(context).textTheme.copyWith(
          displaySmall: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
          headlineMedium: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
          titleMedium: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
