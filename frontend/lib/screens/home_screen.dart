import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:outbreak_dashboard/providers/auth_provider.dart';
import 'package:outbreak_dashboard/providers/alert_provider.dart';
import 'package:outbreak_dashboard/screens/dashboard_screen.dart';
import 'package:outbreak_dashboard/screens/map_screen.dart';
import 'package:outbreak_dashboard/screens/data_input_screen.dart';
import 'package:outbreak_dashboard/screens/prediction_screen.dart';
import 'package:outbreak_dashboard/screens/alerts_screen.dart';
import 'package:outbreak_dashboard/screens/auth/login_screen.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    MapScreen(),
    DataInputScreen(),
    PredictionScreen(),
    AlertsScreen(),
  ];

  final List<String> _titles = const [
    'Dashboard',
    'Hotspot Map',
    'Data Entry',
    'Predictions',
    'Alerts',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.health_and_safety_rounded,
                size: 22, color: Colors.white),
          ),
        ),
        actions: [
          // Alert badge
          Consumer<AlertProvider>(
            builder: (_, alertProv, __) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => setState(() => _currentIndex = 4),
                  ),
                  if (alertProv.unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.danger,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${alertProv.unreadCount}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // Logout
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            color: AppTheme.card,
            onSelected: (val) {
              if (val == 'logout') {
                Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppTheme.danger, size: 20),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_rounded),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline_rounded),
              label: 'Data',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_rounded),
              label: 'Predict',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.warning_amber_rounded),
              label: 'Alerts',
            ),
          ],
        ),
      ),
    );
  }
}
