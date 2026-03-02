import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/cutting_master.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';
import 'auth_provider.dart';

class CuttingMasterListState {
  final List<CuttingMaster> cuttingMasters;
  final bool isLoading;
  final String? error;

  const CuttingMasterListState({
    this.cuttingMasters = const [],
    this.isLoading = false,
    this.error,
  });

  CuttingMasterListState copyWith({
    List<CuttingMaster>? cuttingMasters,
    bool? isLoading,
    String? error,
  }) =>
      CuttingMasterListState(
        cuttingMasters: cuttingMasters ?? this.cuttingMasters,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class CuttingMasterNotifier extends StateNotifier<CuttingMasterListState> {
  final ApiService _api;

  CuttingMasterNotifier(this._api) : super(const CuttingMasterListState());

  Future<void> loadCuttingMasters() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.adminGet(ApiEndpoints.cuttingMasters);
      final cuttingMasters = (data['cuttingMasters'] as List)
          .map((cm) => CuttingMaster.fromJson(cm as Map<String, dynamic>))
          .toList();
      state = state.copyWith(cuttingMasters: cuttingMasters, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<CuttingMaster?> createCuttingMaster(
      String username, String name, String password) async {
    try {
      final data = await _api.adminPost(ApiEndpoints.cuttingMasters, {
        'username': username,
        'name': name,
        'password': password,
      });
      final cm =
          CuttingMaster.fromJson(data['cuttingMaster'] as Map<String, dynamic>);
      state = state.copyWith(cuttingMasters: [cm, ...state.cuttingMasters]);
      return cm;
    } on ApiException {
      rethrow;
    }
  }

  Future<void> deleteCuttingMaster(String id) async {
    await _api.adminDelete(ApiEndpoints.cuttingMasterById(id));
    state = state.copyWith(
        cuttingMasters:
            state.cuttingMasters.where((cm) => cm.id != id).toList());
  }
}

final cuttingMasterProvider =
    StateNotifierProvider<CuttingMasterNotifier, CuttingMasterListState>((ref) {
  return CuttingMasterNotifier(ref.watch(apiServiceProvider));
});
