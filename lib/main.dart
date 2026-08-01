import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

import 'features/settings/presentation/providers/settings_provider.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nutri_app/shared/services/nutrition/nutrition_repository.dart';
import 'package:nutri_app/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1️⃣ Cargar variables de entorno (.env)
  await dotenv.load(fileName: '.env');

  // 2️⃣ Inicializar Supabase (con validación)
  final supabaseUrl = dotenv.maybeGet('SUPABASE_URL') ?? '';
  final supabaseKey = dotenv.maybeGet('SUPABASE_ANON_KEY') ?? '';

  if (supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  }

  // 3️⃣ Inicializar Hive
  await Hive.initFlutter();

  // 4️⃣ Initialize Push Notifications
  await AppNotificationService.initialize();

  runApp(const ProviderScope(child: WPNApp()));
}

class WPNApp extends ConsumerWidget {
  const WPNApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'Weightloss Professional Nutrition',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,

      locale: Locale(settings.language.name),

      // 🔥 Los 4 idiomas soportados
      supportedLocales: const [
        Locale('es'),
        Locale('en'),
        Locale('fr'),
        Locale('it'),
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
