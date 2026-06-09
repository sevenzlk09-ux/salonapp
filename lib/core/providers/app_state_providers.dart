import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// themeModeProvider — Tracks the active ThemeMode (dark or light)
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.light; // defaults to light mode
});

/// localeProvider — Tracks the active language code ('en', 'ur', 'hi', 'zh')
final localeProvider = StateProvider<String>((ref) {
  return 'en'; // defaults to English
});
