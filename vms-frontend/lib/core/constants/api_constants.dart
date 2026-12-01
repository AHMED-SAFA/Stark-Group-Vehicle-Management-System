class ApiConstants {
  // Base URL pointing to the Spring Boot backend
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081/api',
  );

  // Timeout Configurations
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Auth Endpoints
  static const String loginEndpoint = '/auth/login';

  // Vehicle Endpoints
  static const String vehiclesEndpoint = '/vehicles';
  static const String searchVehiclesEndpoint = '/vehicles/search';

  // Driver Endpoints
  static const String driversEndpoint = '/drivers';
  static const String allDriversEndpoint = '/drivers/all';

  // Dashboard Endpoints
  static const String dashboardSummaryEndpoint = '/dashboard/summary';

  // Storage Keys
  static const String tokenKey = 'vms_jwt_token';
  static const String usernameKey = 'vms_username';
  static const String tokenExpiryKey = 'vms_token_expiry';

  static const String login = loginEndpoint;
  static const String vehicles = vehiclesEndpoint;
  static const String vehicleSearch = searchVehiclesEndpoint;
  static const String drivers = driversEndpoint;
  static const String allDrivers = allDriversEndpoint;
  static const String dashboardSummary = dashboardSummaryEndpoint;

  static String vehicleById(int id) => '$vehiclesEndpoint/$id';
  static String vehicleStatus(int id) => '$vehiclesEndpoint/$id/status';
  static String vehicleAssignDriver(int id) => '$vehiclesEndpoint/$id/assign-driver';
  static String vehicleDocuments(int vehicleId) => '$vehiclesEndpoint/$vehicleId/documents';
  static String documentById(int docId) => '/documents/$docId';
  static String documentDownload(int docId) => '/documents/$docId/download';
  static String vehicleMaintenance(int vehicleId) => '$vehiclesEndpoint/$vehicleId/maintenance';
  static String maintenanceById(int id) => '/maintenance/$id';
  static String driverById(int id) => '$driversEndpoint/$id';
}
