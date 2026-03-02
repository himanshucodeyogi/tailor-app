import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/customer.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';
import 'auth_provider.dart';

class CustomerListState {
  final List<Customer> customers;
  final bool isLoading;
  final String? error;

  const CustomerListState({
    this.customers = const [],
    this.isLoading = false,
    this.error,
  });

  CustomerListState copyWith({
    List<Customer>? customers,
    bool? isLoading,
    String? error,
  }) =>
      CustomerListState(
        customers: customers ?? this.customers,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class CustomerNotifier extends StateNotifier<CustomerListState> {
  final ApiService _api;

  CustomerNotifier(this._api) : super(const CustomerListState());

  Future<void> loadCustomers({String? phone}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final url = phone != null && phone.isNotEmpty
          ? '${ApiEndpoints.customers}?phone=${Uri.encodeComponent(phone)}'
          : ApiEndpoints.customers;
      final data = await _api.adminGet(url);
      final customers = (data['customers'] as List)
          .map((c) => Customer.fromJson(c as Map<String, dynamic>))
          .toList();
      state = state.copyWith(customers: customers, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<Customer?> createCustomer(Map<String, dynamic> body) async {
    try {
      final data = await _api.adminPost(ApiEndpoints.customers, body);
      final customer = Customer.fromJson(data['customer'] as Map<String, dynamic>);
      state = state.copyWith(customers: [customer, ...state.customers]);
      return customer;
    } on ApiException {
      rethrow;
    }
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> body) async {
    try {
      final data =
          await _api.adminPut(ApiEndpoints.customerById(id), body);
      final updated = Customer.fromJson(data['customer'] as Map<String, dynamic>);
      state = state.copyWith(
        customers:
            state.customers.map((c) => c.id == id ? updated : c).toList(),
      );
    } on ApiException {
      rethrow;
    }
  }

  Future<void> deleteCustomer(String id) async {
    await _api.adminDelete(ApiEndpoints.customerById(id));
    state = state.copyWith(
        customers: state.customers.where((c) => c.id != id).toList());
  }
}

final customerProvider =
    StateNotifierProvider<CustomerNotifier, CustomerListState>((ref) {
  return CustomerNotifier(ref.watch(apiServiceProvider));
});
