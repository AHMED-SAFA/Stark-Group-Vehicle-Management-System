import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/paged_result.dart';
import '../models/driver_model.dart';

class DriverRemoteDataSource {
  final Dio _dio;

  DriverRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  Future<PagedResult<DriverModel>> getDrivers({
    String query = '',
    String? status,
    int page = 0,
    int size = 10,
    String sortBy = 'id',
    String sortDir = 'desc',
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'size': size,
      'sortBy': sortBy,
      'sortDir': sortDir,
    };
    if (query.trim().isNotEmpty) params['query'] = query.trim();
    if (status != null && status.isNotEmpty) params['status'] = status;

    final response = await _dio.get(
      ApiConstants.drivers,
      queryParameters: params,
    );
    final apiResponse = response.data as Map<String, dynamic>;

    if (apiResponse['success'] == true && apiResponse['data'] != null) {
      final data = apiResponse['data'] as Map<String, dynamic>;
      final content = (data['content'] as List<dynamic>? ?? const [])
          .map((json) => DriverModel.fromJson(json as Map<String, dynamic>))
          .toList();
      return PagedResult<DriverModel>(
        content: content,
        page: (data['page'] as num?)?.toInt() ?? 0,
        size: (data['size'] as num?)?.toInt() ?? size,
        totalElements: (data['totalElements'] as num?)?.toInt() ?? content.length,
        totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
        first: data['first'] as bool? ?? true,
        last: data['last'] as bool? ?? true,
      );
    }
    return PagedResult<DriverModel>.empty();
  }

  Future<List<DriverModel>> getAllDrivers() async {
    final response = await _dio.get(ApiConstants.allDrivers);
    final apiResponse = response.data as Map<String, dynamic>;
    final list = apiResponse['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DriverModel> createDriver(DriverModel driver) async {
    final response = await _dio.post(
      ApiConstants.drivers,
      data: driver.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return DriverModel.fromJson(apiResponse['data'] as Map<String, dynamic>);
  }

  Future<DriverModel> updateDriver(int id, DriverModel driver) async {
    final response = await _dio.put(
      ApiConstants.driverById(id),
      data: driver.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return DriverModel.fromJson(apiResponse['data'] as Map<String, dynamic>);
  }

  Future<void> deleteDriver(int id) async {
    await _dio.delete(ApiConstants.driverById(id));
  }
}
