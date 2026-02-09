import 'package:expense_trk/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// Screens
import 'screens/add_details_screen.dart';
import 'screens/create_account_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const CashCanvasApp());
}

class CashCanvasApp extends StatelessWidget {
  const CashCanvasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashCanvas',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(fontFamily: 'Roboto', useMaterial3: true),

      // Initial screen
      initialRoute: '/splash',

      // Named routes (ONLY screens without arguments)
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/createScreen': (context) => const CreateAccountScreen(),
        '/dashscreen': (context) => const DashboardScreen(),
        '/addscreen': (context) => const AddDetailsScreen(),
        '/reportscreen': (context) => ReportScreen(),
        '/profilescreen': (context) => ProfileScreen(),
      },
    );
  }
}
