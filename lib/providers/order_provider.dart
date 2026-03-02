import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/order.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';
import 'auth_provider.dart';

class OrderListState {
  final List<Order> orders;
  final bool isLoading;
  final String? error;
  final String selectedStatus;

  const OrderListState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
    this.selectedStatus = 'all',
  });

  OrderListState copyWith({
    List<Order>? orders,
    bool? isLoading,
    String? error,
    String? selectedStatus,
  }) =>
      OrderListState(
        orders: orders ?? this.orders,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        selectedStatus: selectedStatus ?? this.selectedStatus,
      );
}

class OrderNotifier extends StateNotifier<OrderListState> {
  final ApiService _api;

  OrderNotifier(this._api) : super(const OrderListState());

  Future<void> loadOrders({String status = 'all'}) async {
    state = state.copyWith(isLoading: true, error: null, selectedStatus: status);
    try {
      final url = status == 'all'
          ? ApiEndpoints.orders
          : '${ApiEndpoints.orders}?status=${Uri.encodeComponent(status)}';
      final data = await _api.adminGet(url);
      final orders = (data['orders'] as List)
          .map((o) => Order.fromJson(o as Map<String, dynamic>))
          .toList();
      state = state.copyWith(orders: orders, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<Order?> createOrder(Map<String, dynamic> body) async {
    try {
      final data = await _api.adminPost(ApiEndpoints.orders, body);
      final order = Order.fromJson(data['order'] as Map<String, dynamic>);
      state = state.copyWith(orders: [order, ...state.orders]);
      return order;
    } on ApiException {
      rethrow;
    }
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> body) async {
    try {
      final data =
          await _api.adminPut(ApiEndpoints.orderById(orderId), body);
      final updated = Order.fromJson(data['order'] as Map<String, dynamic>);
      state = state.copyWith(
        orders: state.orders.map((o) => o.id == orderId ? updated : o).toList(),
      );
    } on ApiException {
      rethrow;
    }
  }

  Future<void> updateStatus(String orderId, String status) async {
    try {
      final data = await _api
          .adminPatch(ApiEndpoints.orderStatus(orderId), {'status': status});
      final updated = Order.fromJson(data['order'] as Map<String, dynamic>);
      state = state.copyWith(
        orders: state.orders.map((o) => o.id == orderId ? updated : o).toList(),
      );
    } on ApiException {
      rethrow;
    }
  }

  Future<void> assignCuttingMaster(String orderId, String? cuttingMasterId) async {
    try {
      final data = await _api.adminPatch(
          ApiEndpoints.orderAssign(orderId), {'cuttingMasterId': cuttingMasterId});
      final updated = Order.fromJson(data['order'] as Map<String, dynamic>);
      state = state.copyWith(
        orders: state.orders.map((o) => o.id == orderId ? updated : o).toList(),
      );
    } on ApiException {
      rethrow;
    }
  }

  Future<void> bulkAssignCuttingMaster(List<String> orderIds, String cuttingMasterId) async {
    try {
      await _api.adminPost(
          ApiEndpoints.orderBulkAssign, {'orderIds': orderIds, 'cuttingMasterId': cuttingMasterId});
      await loadOrders(status: state.selectedStatus);
    } on ApiException {
      rethrow;
    }
  }

  Future<void> approveReady(String orderId, bool approved) async {
    try {
      final data = await _api.adminPatch(
          ApiEndpoints.orderApproveReady(orderId), {'approved': approved});
      final updated = Order.fromJson(data['order'] as Map<String, dynamic>);
      state = state.copyWith(
        orders: state.orders.map((o) => o.id == orderId ? updated : o).toList(),
      );
    } on ApiException {
      rethrow;
    }
  }

  Future<void> loadPendingApprovals() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      const url = '${ApiEndpoints.orders}?pendingApproval=true';
      final data = await _api.adminGet(url);
      final orders = (data['orders'] as List)
          .map((o) => Order.fromJson(o as Map<String, dynamic>))
          .toList();
      state = state.copyWith(orders: orders, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> deleteOrder(String orderId) async {
    await _api.adminDelete(ApiEndpoints.orderById(orderId));
    state = state.copyWith(
        orders: state.orders.where((o) => o.id != orderId).toList());
  }
}

final orderProvider =
    StateNotifierProvider<OrderNotifier, OrderListState>((ref) {
  return OrderNotifier(ref.watch(apiServiceProvider));
});
