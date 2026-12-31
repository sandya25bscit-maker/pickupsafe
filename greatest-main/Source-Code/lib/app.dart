import 'package:material_ui/material_ui.dart';

import 'models/pickup_models.dart';
import 'providers/pickup_safe_provider.dart';
import 'screens/admin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/driver_screen.dart';
import 'screens/login_screen.dart';
import 'screens/parent_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/teacher_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'utils/responsive_layout.dart';
import 'widgets/background_3d.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final PickupSafeProvider _provider = PickupSafeProvider();
  final AuthService _authService = AuthService();
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _isLoggedIn = false;
  AuthSession? _session;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onChanged);
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _session = null;
      _isLoggedIn = false;
      _selectedIndex = 0;
    });
  }

  int _tabForRole(UserRole role) => switch (role) {
        UserRole.parent => 1,
        UserRole.driver => 2,
        UserRole.teacher => 3,
        UserRole.admin => 4,
      };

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
          : !_isLoggedIn
              ? LoginScreen(
                  onLogin: (role) {
                    _provider.setRole(role);
                    setState(() {
                      _session = AuthSession(
                        identifier: role.label.toLowerCase(),
                        displayName: role.label,
                        role: role,
                        loggedInAt: DateTime.now(),
                      );
                      _isLoggedIn = true;
                      _selectedIndex = _tabForRole(role);
                    });
                  },
                )
              : Builder(
        builder: (innerContext) {
          final isDark = Theme.of(innerContext).brightness == Brightness.dark;
          final isTablet = ResponsiveLayout.isTablet(innerContext);
          final bodyContent = Background3D(
            child: ResponsiveLayout.constrain(
              IndexedStack(index: _selectedIndex, children: destinations),
            ),
          );

          return Scaffold(
            appBar: AppBar(
              title: Text(
                _session == null
                    ? _titles[_selectedIndex]
                    : '${_titles[_selectedIndex]} • ${_session!.role.label}',
              ),
              actions: [
                IconButton(
                  tooltip:
                      isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => _toggleThemeMode(innerContext),
                ),
                IconButton(
                  tooltip: 'Profile & Settings',
                  icon: const Icon(Icons.account_circle_outlined),
                  onPressed: () {
                    Navigator.of(innerContext).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileScreen(
                          role: _session?.role ?? _provider.currentRole,
                          initialName:
                              _session?.displayName ?? _provider.currentRole.label,
                          onSignOut: _handleSignOut,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout),
                  onPressed: _handleSignOut,
                ),
              ],
            ),
            body: isTablet
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        labelType: NavigationRailLabelType.all,
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home),
                            label: Text('Home'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.family_restroom_outlined),
                            selectedIcon: Icon(Icons.family_restroom),
                            label: Text('Parents'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.directions_bus_outlined),
                            selectedIcon: Icon(Icons.directions_bus),
                            label: Text('Driver'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.school_outlined),
                            selectedIcon: Icon(Icons.school),
                            label: Text('Teacher'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.admin_panel_settings_outlined),
                            selectedIcon: Icon(Icons.admin_panel_settings),
                            label: Text('Admin'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: bodyContent),
                    ],
                  )
                : bodyContent,
            bottomNavigationBar: isTablet
                ? null
                : NavigationBar(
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
