import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/auth_service.dart';
import '../entries/entries_screen.dart';
import '../trucks/trucks_screen.dart';
import '../admin/dashboard_screen.dart';
import '../reports/reports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.user;

    final screens = [
      if (user?.isAdmin == true) const DashboardScreen(),
      const EntriesScreen(),
      const TrucksScreen(),
      const ReportsScreen(),
    ];

    final navItems = [
      if (user?.isAdmin == true)
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.list_alt_outlined),
        activeIcon: Icon(Icons.list_alt),
        label: 'Registros',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.local_shipping_outlined),
        activeIcon: Icon(Icons.local_shipping),
        label: 'Camiones',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.assessment_outlined),
        activeIcon: Icon(Icons.assessment),
        label: 'Reportes',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(_currentIndex, user?.isAdmin == true)),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(user?.nombre ?? ''),
                  subtitle: Text(user?.rol?.toUpperCase() ?? ''),
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout, color: AppTheme.errorColor),
                  title: Text('Cerrar Sesión',
                      style: TextStyle(color: AppTheme.errorColor)),
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'logout') {
                auth.logout();
              }
            },
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        items: navItems,
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, '/entry-form');
              },
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  String _getTitle(int index, bool isAdmin) {
    if (isAdmin) {
      switch (index) {
        case 0:
          return 'Dashboard';
        case 1:
          return 'Registros';
        case 2:
          return 'Camiones';
        case 3:
          return 'Reportes';
        default:
          return 'Grain Transport';
      }
    }
    switch (index) {
      case 0:
        return 'Registros';
      case 1:
        return 'Camiones';
      case 2:
        return 'Reportes';
      default:
        return 'Grain Transport';
    }
  }
}
