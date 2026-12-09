import 'package:flutter/material.dart';

import 'screens/control_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'state/controller_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ControladorFpApp());
}

class ControladorFpApp extends StatefulWidget {
  const ControladorFpApp({
    super.key,
    this.state,
    this.autoInit = true,
  });

  final ControllerState? state;
  final bool autoInit;

  @override
  State<ControladorFpApp> createState() => _ControladorFpAppState();
}

class _ControladorFpAppState extends State<ControladorFpApp> {
  late final ControllerState _state;
  late final bool _ownsState = widget.state == null;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? ControllerState();
    if (_ownsState && widget.autoInit) {
      _state.init();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controlador FP • UFMT',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1E88E5),
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF38BDF8),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          final pages = [
            DashboardScreen(state: _state),
            ControlScreen(state: _state),
            SettingsScreen(state: _state),
          ];

          return Scaffold(
            appBar: AppBar(
              title: const Text('Controlador de Fator de Potência'),
              actions: [
                IconButton(
                  tooltip: 'Atualizar agora',
                  onPressed: _state.refreshNow,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            body: pages[_tabIndex],
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.analytics_outlined),
                  selectedIcon: Icon(Icons.analytics),
                  label: 'Monitor',
                ),
                NavigationDestination(
                  icon: Icon(Icons.tune_outlined),
                  selectedIcon: Icon(Icons.tune),
                  label: 'Controle',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Ajustes',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
