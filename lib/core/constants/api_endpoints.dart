class ApiEndpoints {
  // Android emulator: localhost = 10.0.2.2
  // Real device: replace with your server's local IP or domain
  static const String _base = String.fromEnvironment(
    'API_BASE_URL',
  );

  // Shop
  static const String shopRegister = '$_base/api/shops/register';
  static String shopLookup(String code) => '$_base/api/shops/lookup?code=$code';

  // Auth
  static const String adminLogin = '$_base/api/auth/admin/login';
  static const String tailorLogin = '$_base/api/auth/tailor/login';

  // Public
  static const String trackOrder = '$_base/api/track';

  // Admin - Dashboard
  static const String dashboard = '$_base/api/admin/dashboard';

  // Admin - Customers
  static const String customers = '$_base/api/admin/customers';
  static String customerById(String id) => '$customers/$id';

  // Admin - Orders
  static const String orders = '$_base/api/admin/orders';
  static String orderById(String id) => '$orders/$id';
  static String orderStatus(String id) => '$orders/$id/status';
  static String orderAssign(String id) => '$orders/$id/assign';
  static String orderApproveReady(String id) => '$orders/$id/approve-ready';
  static const String orderBulkAssign = '$orders/bulk-assign';

  // Admin - Inventory
  static const String inventory = '$_base/api/admin/inventory';
  static String inventoryIncrement(String id) => '$inventory/$id/increment';
  static String inventoryDecrement(String id) => '$inventory/$id/decrement';

  // Admin - Tailors
  static const String tailors = '$_base/api/admin/tailors';
  static String tailorById(String id) => '$tailors/$id';

  // Admin - Cutting Masters
  static const String cuttingMasters = '$_base/api/admin/cutting-masters';
  static String cuttingMasterById(String id) => '$cuttingMasters/$id';

  // Tailor panel
  static const String tailorDashboard = '$_base/api/tailor/dashboard';
  static String tailorOrder(String id) => '$_base/api/tailor/orders/$id';
  static String tailorOrderStatus(String id) => '$_base/api/tailor/orders/$id/status';
  static String tailorMeasurements(String customerId) =>
      '$_base/api/tailor/customers/$customerId/measurements';

  // Cutting Master
  static const String cuttingMasterLogin = '$_base/api/auth/cuttingmaster/login';
  static const String cuttingMasterDashboard = '$_base/api/cuttingmaster/dashboard';
  static String cuttingMasterOrder(String id) => '$_base/api/cuttingmaster/orders/$id';
  static String cuttingMasterOrderCuttingStatus(String id) =>
      '$_base/api/cuttingmaster/orders/$id/cutting-status';
  static String cuttingMasterOrderAssignTailor(String id) =>
      '$_base/api/cuttingmaster/orders/$id/assign-tailor';
  static const String cuttingMasterBulkAssignTailor = '$_base/api/cuttingmaster/orders/bulk-assign-tailor';
  static const String cuttingMasterTailors = '$_base/api/cuttingmaster/tailors';
}
