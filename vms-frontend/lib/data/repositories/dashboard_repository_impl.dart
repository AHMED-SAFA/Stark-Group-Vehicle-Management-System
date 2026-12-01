import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _dataSource;

  DashboardRepositoryImpl({required DashboardRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<DashboardSummary> getSummary() => _dataSource.getSummary();
}
