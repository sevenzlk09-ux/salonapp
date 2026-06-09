import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/app_state_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load();

  // Initialize Supabase client
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(
    // ProviderScope is required by Riverpod — wraps the entire app
    const ProviderScope(
      child: EliteCutsApp(),
    ),
  );
}

class EliteCutsApp extends ConsumerWidget {
  const EliteCutsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final localeCode = ref.watch(localeProvider);

    // Dynamic sync of AppColors toggle based on themeMode
    AppColors.isDarkMode = (themeMode == ThemeMode.dark);

    return MaterialApp.router(
      title: 'Elite Cuts',
      debugShowCheckedModeBanner: false,

      // Multi-theme support
      themeMode: themeMode,
      theme: EliteCutsTheme.light,
      darkTheme: EliteCutsTheme.dark,

      // Internationalisation & RTL setup
      locale: Locale(localeCode),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ur', 'PK'),
        Locale('hi', 'IN'),
        Locale('zh', 'CN'),
      ],

      // GoRouter handles all navigation
      routerConfig: appRouter,
    );
  }
}
