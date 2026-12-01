import '../entities/driver.dart';
import '../entities/paged_result.dart';

abstract class DriverRepository {
  Future<PagedResult<Driver>> getDrivers({
    String query = '',
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'id',
    String sortDir = 'desc',
  });

  Future<List<Driver>> getAllDrivers();
  Future<Driver> addDriver(Driver driver);
  Future<Driver> updateDriver(Driver driver);
  Future<void> deleteDriver(int id);
}
