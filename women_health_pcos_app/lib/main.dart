import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'utils/app_theme.dart';
import 'screens/misc/splash_screen.dart';
import 'firebase_options.dart';
import 'screens/home/home_screen.dart';
import 'screens/prediction/pcos_risk_check_screen.dart';
import 'screens/extra/recommendation.dart';
import 'screens/cycle/cycle_tracker_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      routes: {
        '/home': (context) => HomeScreen(),
        '/track': (context) => CycleTrackerScreen(),
        '/risk': (context) => PCOSRiskCheckScreen(),
        '/recommendation': (context) => RecommendationScreen(),
        '/profile': (context) => HomeScreen(),
      },

      theme: AppTheme.lightTheme,

      home: const SplashScreen(),
    );
  }
}
