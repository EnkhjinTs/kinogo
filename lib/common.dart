import 'package:flutter/material.dart';

const background = Color(0xFF10101C);
const surface = Color(0xFF1C1C30);
const accent = Color(0xFFC0A8FF);

ThemeData buildTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(backgroundColor: background),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: surface),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

void notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String dateLabel(DateTime value) {
  final date = value.toLocal();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}.$month.$day';
}

Widget heading(BuildContext context, String title) {
  return Text(title, style: Theme.of(context).textTheme.titleLarge);
}
