import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/auth_provider.dart';
import 'providers/patient_provider.dart';
import 'providers/intubation_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/patient/patient_list_screen.dart';
import 'screens/patient/patient_form_screen.dart';
import 'screens/patient/patient_detail_screen.dart';
import 'screens/intubation/intubation_form_screen.dart';
import 'screens/intubation/intubation_detail_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IntubApp());
}

class IntubApp extends StatelessWidget {
  const IntubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => IntubationProvider()),
      ],
      child: MaterialApp(
        title: 'IntubApp',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
        routes: {
          '/login': (ctx) => const LoginScreen(),
          '/register': (ctx) => const RegisterScreen(),
          '/dashboard': (ctx) => const DashboardScreen(),
          '/patients': (ctx) => const PatientListScreen(),
          '/patient/new': (ctx) => const PatientFormScreen(),
        },
      ),
    );
  }
}
