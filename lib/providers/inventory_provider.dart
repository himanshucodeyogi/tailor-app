import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/inventory_item.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';
import 'auth_provider.dart';

class InventoryState {
  final List<InventoryItem> items;
  final bool isLoading;
  final String? error;

  const InventoryState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  InventoryState copyWith({
    List<InventoryItem>? items,
    bool? isLoading,
    String? error,
  }) =>
      InventoryState(
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class InventoryNotifier extends StateNotifier<InventoryState> {
  final ApiService _api;

  InventoryNotifier(this._api) : super(const InventoryState());

  Future<void> loadInventory() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.adminGet(ApiEndpoints.inventory);
      final items = (data['items'] as List)
          .map((i) => InventoryItem.fromJson(i as Map<String, dynamic>))
          .toList();
      state = state.copyWith(items: items, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> increment(String id, {int amount = 1}) async {
    try {
      final data = await _api
          .adminPost(ApiEndpoints.inventoryIncrement(id), {'amount': amount});
      final updated =
          InventoryItem.fromJson(data['item'] as Map<String, dynamic>);
      _updateItem(updated);
    } on ApiException {
      rethrow;
    }
  }

  Future<void> decrement(String id, {int amount = 1}) async {
    try {
      final data = await _api
          .adminPost(ApiEndpoints.inventoryDecrement(id), {'amount': amount});
      final updated =
          InventoryItem.fromJson(data['item'] as Map<String, dynamic>);
      _updateItem(updated);
    } on ApiException {
      rethrow;
    }
  }

  void _updateItem(InventoryItem updated) {
    state = state.copyWith(
      items: state.items.map((i) => i.id == updated.id ? updated : i).toList(),
    );
  }
}

final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, InventoryState>((ref) {
  return InventoryNotifier(ref.watch(apiServiceProvider));
});
