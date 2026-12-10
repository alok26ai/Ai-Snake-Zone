import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'splash_screen.dart';
import 'home_page.dart';
import 'snake_encyclopedia.dart';
import 'hospital_info.dart';
import 'myth_vs_fact.dart';
import 'awareness.dart';
import 'conservation_laws.dart';
import 'first_aid.dart';
import 'login.dart';
import 'register.dart';
import 'quiz.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Firebase first
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2) easy_localization
  await EasyLocalization.ensureInitialized();

  // 3) FMTC v10 backend
  await FMTCObjectBoxBackend().initialise();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snake Zone',

      // easy_localization
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      // routes
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/': (_) => const HomePage(),
        '/encyclopedia': (_) => const SnakeListPage(),
        '/hospital': (_) => const HospitalInfoPage(),
        '/myths': (_) => const MythVsFactPage(),
        '/awareness': (_) => const AwarenessPage(),
        '/laws': (_) => const ConservationLawsPage(),
        '/firstaid': (_) => const FirstAidPage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/quiz': (_) => const QuizScreen(),
      },
    );
  }
}
