import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../blocs/auth_cubit.dart';
import '../blocs/dashboard_cubit.dart';
import '../blocs/driver_cubit.dart';
import '../blocs/vehicle_cubit.dart';
import '../dashboard/dashboard_page.dart';
import '../drivers/driver_page.dart';
import '../vehicles/vehicle_page.dart';

class MainShellPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MainShellPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardCubit>().loadSummary();
      context.read<VehicleCubit>().loadVehicles();
      context.read<DriverCubit>().loadAllDrivers();
      context.read<DriverCubit>().loadDrivers();
    });
  }

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
    if (index == 0) {
      context.read<DashboardCubit>().loadSummary();
    } else if (index == 1) {
      context.read<VehicleCubit>().loadVehicles();
      context.read<DriverCubit>().loadAllDrivers();
    } else if (index == 2) {
      context.read<DriverCubit>().loadDrivers();
    }
  }

  String get _currentTitle {
    switch (_selectedIndex) {
      case 0:
        return 'Fleet Dashboard';
      case 1:
        return 'Vehicle Management';
      case 2:
        return 'Driver Management';
      default:
        return AppStrings.appTitle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final isWide = MediaQuery.of(context).size.width >= 850;

    final pages = [
      DashboardPage(
        onNavigateToVehicles: () => _onDestinationSelected(1),
        onNavigateToDrivers: () => _onDestinationSelected(2),
      ),
      const VehiclePage(),
      const DriverPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.directions_car_filled_rounded, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _currentTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (auth.username != null && isWide)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Chip(
                avatar: const Icon(Icons.person_outline, size: 16),
                label: Text(auth.username!),
                visualDensity: VisualDensity.compact,
              ),
            ),
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: AppStrings.logout,
            onPressed: () => context.read<AuthCubit>().logout(),
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onDestinationSelected,
              extended: MediaQuery.of(context).size.width >= 1150,
              labelType: MediaQuery.of(context).size.width >= 1150
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIconTheme:
                  const IconThemeData(color: AppColors.primary),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.directions_car_outlined),
                  selectedIcon: Icon(Icons.directions_car),
                  label: Text('Vehicles'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.badge_outlined),
                  selectedIcon: Icon(Icons.badge),
                  label: Text('Drivers'),
                ),
              ],
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onDestinationSelected,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.directions_car_outlined),
                  selectedIcon: Icon(Icons.directions_car),
                  label: 'Vehicles',
                ),
                NavigationDestination(
                  icon: Icon(Icons.badge_outlined),
                  selectedIcon: Icon(Icons.badge),
                  label: 'Drivers',
                ),
              ],
            ),
    );
  }
}
