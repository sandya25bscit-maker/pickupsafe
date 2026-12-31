import 'package:material_ui/material_ui.dart';

import 'providers/pickup_safe_provider.dart';
import 'screens/admin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/driver_screen.dart';
import 'screens/parent_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/teacher_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/background_3d.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final PickupSafeProvider _provider = PickupSafeProvider();
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onChanged);
  }

  @override
  void dispose() {
    _provider.removeListener(_onChanged);
    _provider.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _toggleThemeMode(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    setState(() {
      _themeMode =
          brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  static const _titles = <String>[
    'PickupSafe',
    'Parent Portal',
    'Driver Console',
    'Class Teacher',
    'School Admin',
  ];

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        provider: _provider,
        onSelectTab: (index) => setState(() => _selectedIndex = index),
      ),
      ParentScreen(provider: _provider),
      DriverScreen(provider: _provider),
      TeacherScreen(provider: _provider),
      AdminScreen(provider: _provider),
    ];

    return MaterialApp(
      title: 'PickupSafe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : Builder(
        builder: (innerContext) {
          final isDark = Theme.of(innerContext).brightness == Brightness.dark;
          return Scaffold(
            appBar: AppBar(
              title: Text(_titles[_selectedIndex]),
              actions: [
                IconButton(
                  tooltip:
                      isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => _toggleThemeMode(innerContext),
                ),
              ],
            ),
            body: Background3D(
              child: IndexedStack(index: _selectedIndex, children: destinations),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.family_restroom_outlined),
                  selectedIcon: Icon(Icons.family_restroom),
                  label: 'Parents',
                ),
                NavigationDestination(
                  icon: Icon(Icons.directions_bus_outlined),
                  selectedIcon: Icon(Icons.directions_bus),
                  label: 'Driver',
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school),
                  label: 'Teacher',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings),
                  label: 'Admin',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
