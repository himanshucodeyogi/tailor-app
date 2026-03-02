import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/tailor.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';
import 'auth_provider.dart';

class TailorListState {
  final List<Tailor> tailors;
  final bool isLoading;
  final String? error;

  const TailorListState({
    this.tailors = const [],
    this.isLoading = false,
    this.error,
  });

  TailorListState copyWith({
    List<Tailor>? tailors,
    bool? isLoading,
    String? error,
  }) =>
      TailorListState(
        tailors: tailors ?? this.tailors,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class TailorNotifier extends StateNotifier<TailorListState> {
  final ApiService _api;

  TailorNotifier(this._api) : super(const TailorListState());

  Future<void> loadTailors() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.adminGet(ApiEndpoints.tailors);
      final tailors = (data['tailors'] as List)
          .map((t) => Tailor.fromJson(t as Map<String, dynamic>))
          .toList();
      state = state.copyWith(tailors: tailors, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<Tailor?> createTailor(
      String username, String name, String password) async {
    try {
      final data = await _api.adminPost(ApiEndpoints.tailors, {
        'username': username,
        'name': name,
        'password': password,
      });
      final tailor = Tailor.fromJson(data['tailor'] as Map<String, dynamic>);
      state = state.copyWith(tailors: [tailor, ...state.tailors]);
      return tailor;
    } on ApiException {
      rethrow;
    }
  }

  Future<void> deleteTailor(String id) async {
    await _api.adminDelete(ApiEndpoints.tailorById(id));
    state = state.copyWith(
        tailors: state.tailors.where((t) => t.id != id).toList());
  }
}

final tailorProvider =
    StateNotifierProvider<TailorNotifier, TailorListState>((ref) {
  return TailorNotifier(ref.watch(apiServiceProvider));
});
