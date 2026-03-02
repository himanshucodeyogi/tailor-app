import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../core/constants/api_endpoints.dart';
import '../core/errors/api_exception.dart';

enum UserRole { none, admin, tailor, cuttingMaster }

class AuthState {
  final UserRole role;
  final String? name;
  final String? id;
  final String? shopId;
  final String? shopCode;
  final String? shopName;
  final bool isLoading;
  final bool isInitializing;
  final String? error;

  const AuthState({
    this.role = UserRole.none,
    this.name,
    this.id,
    this.shopId,
    this.shopCode,
    this.shopName,
    this.isLoading = false,
    this.isInitializing = true,
    this.error,
  });

  bool get hasShop => shopId != null;

  AuthState copyWith({
    UserRole? role,
    String? name,
    String? id,
    String? shopId,
    String? shopCode,
    String? shopName,
    bool? isLoading,
    bool? isInitializing,
    String? error,
  }) =>
      AuthState(
        role: role ?? this.role,
        name: name ?? this.name,
        id: id ?? this.id,
        shopId: shopId ?? this.shopId,
        shopCode: shopCode ?? this.shopCode,
        shopName: shopName ?? this.shopName,
        isLoading: isLoading ?? this.isLoading,
        isInitializing: isInitializing ?? this.isInitializing,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api;

  AuthNotifier(this._api) : super(const AuthState()) {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    // Restore shop info first
    final shopInfo = await _api.getShopInfo();
    final shopId = shopInfo['id'];
    final shopCode = shopInfo['code'];
    final shopName = shopInfo['name'];

    final adminToken = await _api.getAdminToken();
    if (adminToken != null) {
      try {
        // Validate token by fetching dashboard (requires valid auth)
        await _api.adminGet(ApiEndpoints.dashboard);
        final profile = await _api.getAdminProfile();
        state = AuthState(
          role: UserRole.admin,
          id: profile['id'],
          name: profile['username'],
          shopId: shopId,
          shopCode: shopCode,
          shopName: shopName,
          isInitializing: false,
        );
        return;
      } on ApiException catch (e) {
        // Token is invalid/expired, clear it
        if (e.statusCode == 401) {
          await _api.clearAdminToken();
        }
      }
    }
    final tailorToken = await _api.getTailorToken();
    if (tailorToken != null) {
      try {
        // Validate token by fetching dashboard (requires valid auth)
        await _api.tailorGet(ApiEndpoints.tailorDashboard);
        final profile = await _api.getTailorProfile();
        state = AuthState(
          role: UserRole.tailor,
          id: profile['id'],
          name: profile['name'],
          shopId: shopId,
          shopCode: shopCode,
          shopName: shopName,
          isInitializing: false,
        );
        return;
      } on ApiException catch (e) {
        // Token is invalid/expired, clear it
        if (e.statusCode == 401) {
          await _api.clearTailorToken();
        }
      }
    }
    final cuttingMasterToken = await _api.getCuttingMasterToken();
    if (cuttingMasterToken != null) {
      try {
        // Validate token by fetching dashboard (requires valid auth)
        await _api.cuttingMasterGet(ApiEndpoints.cuttingMasterDashboard);
        final profile = await _api.getCuttingMasterProfile();
        state = AuthState(
          role: UserRole.cuttingMaster,
          id: profile['id'],
          name: profile['name'],
          shopId: shopId,
          shopCode: shopCode,
          shopName: shopName,
          isInitializing: false,
        );
        return;
      } on ApiException catch (e) {
        // Token is invalid/expired, clear it
        if (e.statusCode == 401) {
          await _api.clearCuttingMasterToken();
        }
      }
    }

    // Restore shop even if not logged in
    if (shopId != null) {
      state = AuthState(
        shopId: shopId,
        shopCode: shopCode,
        shopName: shopName,
        isInitializing: false,
      );
    } else {
      state = const AuthState(isInitializing: false);
    }
  }

  Future<void> setShop(String id, String code, String name) async {
    await _api.saveShop(id, code, name);
    state = state.copyWith(shopId: id, shopCode: code, shopName: name, isInitializing: false);
  }

  Future<void> clearShop() async {
    await _api.clearShop();
    await _api.clearAdminToken();
    await _api.clearTailorToken();
    await _api.clearCuttingMasterToken();
    state = const AuthState(isInitializing: false);
  }

  Future<bool> loginAdmin(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.publicPost(ApiEndpoints.adminLogin, {
        'username': username,
        'password': password,
        'shopId': state.shopId,
      });
      await _api.saveAdminToken(
        data['token'] as String,
        data['admin']['id'] as String,
        data['admin']['username'] as String,
      );
      state = AuthState(
        role: UserRole.admin,
        id: data['admin']['id'] as String,
        name: data['admin']['username'] as String,
        shopId: state.shopId,
        shopCode: state.shopCode,
        shopName: state.shopName,
        isInitializing: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  Future<bool> loginTailor(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.publicPost(ApiEndpoints.tailorLogin, {
        'username': username,
        'password': password,
        'shopId': state.shopId,
      });
      await _api.saveTailorToken(
        data['token'] as String,
        data['tailor']['id'] as String,
        data['tailor']['name'] as String,
      );
      state = AuthState(
        role: UserRole.tailor,
        id: data['tailor']['id'] as String,
        name: data['tailor']['name'] as String,
        shopId: state.shopId,
        shopCode: state.shopCode,
        shopName: state.shopName,
        isInitializing: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  Future<bool> loginCuttingMaster(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.publicPost(ApiEndpoints.cuttingMasterLogin, {
        'username': username,
        'password': password,
        'shopId': state.shopId,
      });
      await _api.saveCuttingMasterToken(
        data['token'] as String,
        data['cuttingMaster']['id'] as String,
        data['cuttingMaster']['name'] as String,
      );
      state = AuthState(
        role: UserRole.cuttingMaster,
        id: data['cuttingMaster']['id'] as String,
        name: data['cuttingMaster']['name'] as String,
        shopId: state.shopId,
        shopCode: state.shopCode,
        shopName: state.shopName,
        isInitializing: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  Future<void> logout() async {
    if (state.role == UserRole.admin) {
      await _api.clearAdminToken();
    } else if (state.role == UserRole.tailor) {
      await _api.clearTailorToken();
    } else if (state.role == UserRole.cuttingMaster) {
      await _api.clearCuttingMasterToken();
    }
    // Keep shop info after logout
    state = AuthState(
      shopId: state.shopId,
      shopCode: state.shopCode,
      shopName: state.shopName,
      isInitializing: false,
    );
  }

  /// Handle session expiration - clears tokens and logs out the user
  Future<void> handleSessionExpired() async {
    await logout();
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider));
});
