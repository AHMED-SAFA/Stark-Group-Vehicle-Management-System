import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/dashboard_remote_datasource.dart';
import 'data/datasources/driver_remote_datasource.dart';
import 'data/datasources/vehicle_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'data/repositories/driver_repository_impl.dart';
import 'data/repositories/vehicle_repository_impl.dart';
import 'presentation/app/vms_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final client = DioClient(sharedPreferences: preferences);
  final authRepository = AuthRepositoryImpl(
    dataSource: AuthRemoteDataSource(dio: client.dio),
    preferences: preferences,
  );
  final vehicleRepository = VehicleRepositoryImpl(
    dataSource: VehicleRemoteDataSource(dio: client.dio),
  );
  final driverRepository = DriverRepositoryImpl(
    dataSource: DriverRemoteDataSource(dio: client.dio),
  );
  final dashboardRepository = DashboardRepositoryImpl(
    dataSource: DashboardRemoteDataSource(dio: client.dio),
  );

  runApp(VmsApp(
    authRepository: authRepository,
    vehicleRepository: vehicleRepository,
    driverRepository: driverRepository,
    dashboardRepository: dashboardRepository,
  ));
}
