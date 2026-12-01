import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRemoteDataSource {
  final Dio _dio;

  DashboardRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  Future<DashboardSummaryModel> getSummary() async {
    final response = await _dio.get(ApiConstants.dashboardSummary);
    final apiResponse = response.data as Map<String, dynamic>;
    return DashboardSummaryModel.fromJson(
      apiResponse['data'] as Map<String, dynamic>,
    );
  }
}
