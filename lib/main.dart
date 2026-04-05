import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

import 'features/settings/presentation/providers/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: NutriApp(),
    ),
  );
}

class NutriApp extends ConsumerWidget {
  const NutriApp({Key? key}) : super(key: key);

 @override
Widget build(BuildContext context, WidgetRef ref) {
  final router = ref.watch(routerProvider);

  final settings = ref.watch(settingsProvider);

return MaterialApp.router(
  title: 'NutriApp',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: settings.themeMode,

  locale: Locale(settings.language.name),

  supportedLocales: const [
    Locale('es'),
    Locale('en'),
  ],

  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],

  routerConfig: router,
);
}
}
