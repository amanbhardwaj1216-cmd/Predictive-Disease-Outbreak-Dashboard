import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/auth_provider.dart';
import 'package:outbreak_dashboard/providers/dashboard_provider.dart';
import 'package:outbreak_dashboard/providers/data_provider.dart';
import 'package:outbreak_dashboard/providers/prediction_provider.dart';
import 'package:outbreak_dashboard/providers/alert_provider.dart';
import 'package:outbreak_dashboard/screens/splash_screen.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OutbreakDashboardApp());
}

class OutbreakDashboardApp extends StatelessWidget {
  const OutbreakDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
        ChangeNotifierProvider(create: (_) => PredictionProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
      ],
      child: MaterialApp(
        title: 'Outbreak Dashboard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
