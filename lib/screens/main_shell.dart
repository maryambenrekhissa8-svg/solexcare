import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'energie_screen.dart';
import 'installation_screen.dart';
import 'maintenance_screen.dart';
import 'profil_screen.dart';

/// Structure principale : 5 onglets + barre de navigation du bas.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _onglet = 0;

  void _allerA(int index) => setState(() => _onglet = index);

  @override
  Widget build(BuildContext context) {
    final nbActives = AppScope.of(context).interventionsActives.length;

    final ecrans = <Widget>[
      DashboardScreen(onNavigate: _allerA),
      const InstallationScreen(),
      const EnergieScreen(),
      const MaintenanceScreen(),
      const ProfilScreen(),
    ];

    return Scaffold(
      // IndexedStack conserve l'état (défilement, filtres) de chaque onglet.
      body: IndexedStack(index: _onglet, children: ecrans),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _onglet,
          onDestinationSelected: _allerA,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Accueil',
            ),
            const NavigationDestination(
              icon: Icon(Icons.solar_power_outlined),
              selectedIcon: Icon(Icons.solar_power),
              label: 'Installation',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt),
              label: 'Énergie',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: nbActives > 0,
                label: Text('$nbActives'),
                backgroundColor: AppColors.secondary,
                child: const Icon(Icons.build_outlined),
              ),
              selectedIcon: const Icon(Icons.build_rounded),
              label: 'Maintenance',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
