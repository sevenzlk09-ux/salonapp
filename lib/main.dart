import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/theme.dart';
import 'core/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // ProviderScope is required by Riverpod — wraps the entire app
    const ProviderScope(
      child: EliteCutsApp(),
    ),
  );
}

class EliteCutsApp extends StatelessWidget {
  const EliteCutsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Elite Cuts',
      debugShowCheckedModeBanner: false,

      // Full design system applied globally
      theme: EliteCutsTheme.dark,

      // GoRouter handles all navigation
      routerConfig: appRouter,
    );
  }
}
