import 'package:flutter/material.dart';

import 'screens/main_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() => runApp(const SolexCareApp());

/// Point d'entrée : crée l'état global et le rend accessible à toute l'application.
class SolexCareApp extends StatefulWidget {
  const SolexCareApp({super.key});

  @override
  State<SolexCareApp> createState() => _SolexCareAppState();
}

class _SolexCareAppState extends State<SolexCareApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'SolexCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MainShell(),
      ),
    );
  }
}
