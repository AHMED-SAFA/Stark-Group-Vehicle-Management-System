import '../../domain/entities/driver.dart';
import '../../domain/entities/paged_result.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_remote_datasource.dart';
import '../models/driver_model.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSource _dataSource;

  DriverRepositoryImpl({required DriverRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<Driver>> getDrivers({
    String query = '',
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'id',
    String sortDir = 'desc',
  }) =>
      _dataSource.getDrivers(
        query: query,
        status: status,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );

  @override
  Future<List<Driver>> getAllDrivers() => _dataSource.getAllDrivers();

  @override
  Future<Driver> addDriver(Driver driver) =>
      _dataSource.createDriver(DriverModel.fromEntity(driver));

  @override
  Future<Driver> updateDriver(Driver driver) {
    final id = driver.id;
    if (id == null) {
      throw ArgumentError('A driver id is required for updates.');
    }
    return _dataSource.updateDriver(id, DriverModel.fromEntity(driver));
  }

  @override
  Future<void> deleteDriver(int id) => _dataSource.deleteDriver(id);
}
