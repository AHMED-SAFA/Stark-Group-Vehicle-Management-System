import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/repositories/driver_repository_impl.dart';
import '../../data/repositories/vehicle_repository_impl.dart';
import '../../presentation/blocs/auth_cubit.dart';
import '../../presentation/blocs/dashboard_cubit.dart';
import '../../presentation/blocs/driver_cubit.dart';
import '../../presentation/blocs/vehicle_cubit.dart';
import '../../presentation/blocs/vehicle_detail_cubit.dart';
import '../landing/landing_page.dart';
import '../shell/main_shell_page.dart';

class VmsApp extends StatefulWidget {
  final AuthRepositoryImpl authRepository;
  final VehicleRepositoryImpl vehicleRepository;
  final DriverRepositoryImpl driverRepository;
  final DashboardRepositoryImpl dashboardRepository;

  const VmsApp({
    super.key,
    required this.authRepository,
    required this.vehicleRepository,
    required this.driverRepository,
    required this.dashboardRepository,
  });

  @override
  State<VmsApp> createState() => _VmsAppState();
}

class _VmsAppState extends State<VmsApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthCubit(repository: widget.authRepository)..restoreSession(),
        ),
        BlocProvider(
          create: (_) => VehicleCubit(repository: widget.vehicleRepository),
        ),
        BlocProvider(
          create: (_) =>
              VehicleDetailCubit(repository: widget.vehicleRepository),
        ),
        BlocProvider(
          create: (_) => DriverCubit(repository: widget.driverRepository),
        ),
        BlocProvider(
          create: (_) => DashboardCubit(repository: widget.dashboardRepository),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        home: AuthGate(
          isDarkMode: _themeMode == ThemeMode.dark,
          onToggleTheme: () => setState(() {
            _themeMode =
                _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          }),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const AuthGate({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.checking) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == AuthStatus.authenticated) {
          return MainShellPage(
            isDarkMode: isDarkMode,
            onToggleTheme: onToggleTheme,
          );
        }
        return LandingPage(
          isDarkMode: isDarkMode,
          onToggleTheme: onToggleTheme,
        );
      },
    );
  }
}
