import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/config/app_config.dart';
import 'package:roomverse_ai/core/di/injection_container.dart';
import 'package:roomverse_ai/presentation/routes/app_router.dart';
import 'package:roomverse_ai/presentation/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await AppConfig.initialize();
  await initializeDependencies();
  
  runApp(
    const ProviderScope(
      child: RoomVerseApp(),
    ),
  );
}

class RoomVerseApp extends ConsumerWidget {
  const RoomVerseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'RoomVerse AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: const [],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('es', 'ES'),
        Locale('fr', 'FR'),
        Locale('de', 'DE'),
        Locale('ja', 'JP'),
        Locale('ko', 'KR'),
        Locale('zh', 'CN'),
      ],
    );
  }
}