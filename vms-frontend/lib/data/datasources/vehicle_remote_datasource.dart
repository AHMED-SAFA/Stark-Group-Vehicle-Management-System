import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/paged_result.dart';
import '../models/maintenance_record_model.dart';
import '../models/vehicle_document_model.dart';
import '../models/vehicle_model.dart';

class VehicleRemoteDataSource {
  final Dio _dio;

  VehicleRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  Future<PagedResult<VehicleModel>> getVehicles({
    String query = '',
    String? status,
    String? type,
    int? driverId,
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
    if (type != null && type.isNotEmpty) params['type'] = type;
    if (driverId != null) params['driverId'] = driverId;

    final response = await _dio.get(
      ApiConstants.vehicles,
      queryParameters: params,
    );
    final apiResponse = response.data as Map<String, dynamic>;

    if (apiResponse['success'] == true && apiResponse['data'] != null) {
      final data = apiResponse['data'] as Map<String, dynamic>;
      final content = (data['content'] as List<dynamic>? ?? const [])
          .map((json) => VehicleModel.fromJson(json as Map<String, dynamic>))
          .toList();
      return PagedResult<VehicleModel>(
        content: content,
        page: (data['page'] as num?)?.toInt() ?? 0,
        size: (data['size'] as num?)?.toInt() ?? size,
        totalElements: (data['totalElements'] as num?)?.toInt() ?? content.length,
        totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
        first: data['first'] as bool? ?? true,
        last: data['last'] as bool? ?? true,
      );
    }
    return PagedResult<VehicleModel>.empty();
  }

  Future<List<VehicleModel>> getAllVehicles() async {
    final result = await getVehicles(page: 0, size: 100);
    return result.content;
  }

  Future<VehicleModel> getVehicleById(int id) async {
    final response = await _dio.get(ApiConstants.vehicleById(id));
    final apiResponse = response.data as Map<String, dynamic>;

    if (apiResponse['success'] == true && apiResponse['data'] != null) {
      return VehicleModel.fromJson(
        apiResponse['data'] as Map<String, dynamic>,
      );
    }
    throw DioException(
      requestOptions: response.requestOptions,
      message: 'Vehicle not found',
    );
  }

  Future<VehicleModel> createVehicle(VehicleModel vehicle) async {
    final response = await _dio.post(
      ApiConstants.vehicles,
      data: vehicle.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;

    if (apiResponse['success'] == true && apiResponse['data'] != null) {
      return VehicleModel.fromJson(
        apiResponse['data'] as Map<String, dynamic>,
      );
    }
    throw DioException(
      requestOptions: response.requestOptions,
      message: apiResponse['message'] as String? ?? 'Failed to create vehicle',
    );
  }

  Future<VehicleModel> updateVehicle(int id, VehicleModel vehicle) async {
    final response = await _dio.put(
      ApiConstants.vehicleById(id),
      data: vehicle.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;

    if (apiResponse['success'] == true && apiResponse['data'] != null) {
      return VehicleModel.fromJson(
        apiResponse['data'] as Map<String, dynamic>,
      );
    }
    throw DioException(
      requestOptions: response.requestOptions,
      message: apiResponse['message'] as String? ?? 'Failed to update vehicle',
    );
  }

  Future<VehicleModel> updateVehicleStatus(int id, String status) async {
    final response = await _dio.patch(
      ApiConstants.vehicleStatus(id),
      data: {'status': status},
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return VehicleModel.fromJson(apiResponse['data'] as Map<String, dynamic>);
  }

  Future<VehicleModel> assignDriver(int vehicleId, int? driverId) async {
    final response = await _dio.patch(
      ApiConstants.vehicleAssignDriver(vehicleId),
      data: {'driverId': driverId},
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return VehicleModel.fromJson(apiResponse['data'] as Map<String, dynamic>);
  }

  Future<void> deleteVehicle(int id) async {
    await _dio.delete(ApiConstants.vehicleById(id));
  }

  Future<List<VehicleModel>> searchVehicles(String query) async {
    final result = await getVehicles(query: query, page: 0, size: 100);
    return result.content;
  }

  // --- Documents ---

  Future<List<VehicleDocumentModel>> getDocuments(int vehicleId) async {
    final response = await _dio.get(ApiConstants.vehicleDocuments(vehicleId));
    final apiResponse = response.data as Map<String, dynamic>;
    final list = apiResponse['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => VehicleDocumentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<VehicleDocumentModel> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? documentNumber,
    String? title,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? notes,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    final formMap = <String, dynamic>{
      'documentType': documentType,
      'file': MultipartFile.fromBytes(fileBytes, filename: fileName),
    };
    if (documentNumber != null && documentNumber.trim().isNotEmpty) {
      formMap['documentNumber'] = documentNumber.trim();
    }
    if (title != null && title.trim().isNotEmpty) {
      formMap['title'] = title.trim();
    }
    if (issueDate != null) {
      formMap['issueDate'] = issueDate.toIso8601String().split('T').first;
    }
    if (expiryDate != null) {
      formMap['expiryDate'] = expiryDate.toIso8601String().split('T').first;
    }
    if (notes != null && notes.trim().isNotEmpty) {
      formMap['notes'] = notes.trim();
    }

    final response = await _dio.post(
      ApiConstants.vehicleDocuments(vehicleId),
      data: FormData.fromMap(formMap),
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return VehicleDocumentModel.fromJson(
      apiResponse['data'] as Map<String, dynamic>,
    );
  }

  Future<Uint8List> downloadDocumentBytes(int documentId) async {
    final response = await _dio.get<List<int>>(
      ApiConstants.documentDownload(documentId),
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  Future<void> deleteDocument(int documentId) async {
    await _dio.delete(ApiConstants.documentById(documentId));
  }

  // --- Maintenance ---

  Future<List<MaintenanceRecordModel>> getMaintenanceHistory(
      int vehicleId) async {
    final response =
        await _dio.get(ApiConstants.vehicleMaintenance(vehicleId));
    final apiResponse = response.data as Map<String, dynamic>;
    final list = apiResponse['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => MaintenanceRecordModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MaintenanceRecordModel> addMaintenanceRecord(
    int vehicleId,
    MaintenanceRecordModel record,
  ) async {
    final response = await _dio.post(
      ApiConstants.vehicleMaintenance(vehicleId),
      data: record.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return MaintenanceRecordModel.fromJson(
      apiResponse['data'] as Map<String, dynamic>,
    );
  }

  Future<MaintenanceRecordModel> updateMaintenanceRecord(
    int id,
    MaintenanceRecordModel record,
  ) async {
    final response = await _dio.put(
      ApiConstants.maintenanceById(id),
      data: record.toJson(),
    );
    final apiResponse = response.data as Map<String, dynamic>;
    return MaintenanceRecordModel.fromJson(
      apiResponse['data'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteMaintenanceRecord(int id) async {
    await _dio.delete(ApiConstants.maintenanceById(id));
  }
}
