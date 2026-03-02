import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/errors/api_exception.dart';

class ApiService {
  static const String _adminTokenKey = 'admin_token';
  static const String _tailorTokenKey = 'tailor_token';
  static const String _adminIdKey = 'admin_id';
  static const String _adminUsernameKey = 'admin_username';
  static const String _tailorIdKey = 'tailor_id';
  static const String _tailorNameKey = 'tailor_name';
  static const String _cuttingMasterTokenKey = 'cutting_master_token';
  static const String _cuttingMasterIdKey = 'cutting_master_id';
  static const String _cuttingMasterNameKey = 'cutting_master_name';
  static const String _shopIdKey = 'shop_id';
  static const String _shopCodeKey = 'shop_code';
  static const String _shopNameKey = 'shop_name';
  static const String _userPhoneKey = 'user_phone';
  static const String _userShopCodeKey = 'user_shop_code';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // ---- User Order Search Persistence (non-sensitive → SharedPreferences) ----

  Future<void> saveUserPhone(String phone, String? shopCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userPhoneKey, phone);
    if (shopCode != null && shopCode.isNotEmpty) {
      await prefs.setString(_userShopCodeKey, shopCode);
    } else {
      await prefs.remove(_userShopCodeKey);
    }
  }

  Future<Map<String, String?>> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'phone': prefs.getString(_userPhoneKey),
      'shopCode': prefs.getString(_userShopCodeKey),
    };
  }

  Future<void> clearUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userPhoneKey);
    await prefs.remove(_userShopCodeKey);
  }

  // ---- Shop Storage (non-sensitive → SharedPreferences) ----

  Future<void> saveShop(String id, String code, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shopIdKey, id);
    await prefs.setString(_shopCodeKey, code);
    await prefs.setString(_shopNameKey, name);
  }

  Future<String?> getShopId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_shopIdKey);
  }

  Future<Map<String, String?>> getShopInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getString(_shopIdKey),
      'code': prefs.getString(_shopCodeKey),
      'name': prefs.getString(_shopNameKey),
    };
  }

  Future<void> clearShop() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_shopIdKey);
    await prefs.remove(_shopCodeKey);
    await prefs.remove(_shopNameKey);
  }

  // ---- Token Storage (sensitive → FlutterSecureStorage) ----

  Future<void> saveAdminToken(
      String token, String id, String username) async {
    await _secureStorage.write(key: _adminTokenKey, value: token);
    await _secureStorage.write(key: _adminIdKey, value: id);
    await _secureStorage.write(key: _adminUsernameKey, value: username);
  }

  Future<void> saveTailorToken(
      String token, String id, String name) async {
    await _secureStorage.write(key: _tailorTokenKey, value: token);
    await _secureStorage.write(key: _tailorIdKey, value: id);
    await _secureStorage.write(key: _tailorNameKey, value: name);
  }

  Future<String?> getAdminToken() async {
    return await _secureStorage.read(key: _adminTokenKey);
  }

  Future<String?> getTailorToken() async {
    return await _secureStorage.read(key: _tailorTokenKey);
  }

  Future<void> clearAdminToken() async {
    await _secureStorage.delete(key: _adminTokenKey);
    await _secureStorage.delete(key: _adminIdKey);
    await _secureStorage.delete(key: _adminUsernameKey);
  }

  Future<void> clearTailorToken() async {
    await _secureStorage.delete(key: _tailorTokenKey);
    await _secureStorage.delete(key: _tailorIdKey);
    await _secureStorage.delete(key: _tailorNameKey);
  }

  Future<Map<String, String?>> getAdminProfile() async {
    return {
      'id': await _secureStorage.read(key: _adminIdKey),
      'username': await _secureStorage.read(key: _adminUsernameKey),
    };
  }

  Future<Map<String, String?>> getTailorProfile() async {
    return {
      'id': await _secureStorage.read(key: _tailorIdKey),
      'name': await _secureStorage.read(key: _tailorNameKey),
    };
  }

  Future<void> saveCuttingMasterToken(
      String token, String id, String name) async {
    await _secureStorage.write(key: _cuttingMasterTokenKey, value: token);
    await _secureStorage.write(key: _cuttingMasterIdKey, value: id);
    await _secureStorage.write(key: _cuttingMasterNameKey, value: name);
  }

  Future<String?> getCuttingMasterToken() async {
    return await _secureStorage.read(key: _cuttingMasterTokenKey);
  }

  Future<void> clearCuttingMasterToken() async {
    await _secureStorage.delete(key: _cuttingMasterTokenKey);
    await _secureStorage.delete(key: _cuttingMasterIdKey);
    await _secureStorage.delete(key: _cuttingMasterNameKey);
  }

  Future<Map<String, String?>> getCuttingMasterProfile() async {
    return {
      'id': await _secureStorage.read(key: _cuttingMasterIdKey),
      'name': await _secureStorage.read(key: _cuttingMasterNameKey),
    };
  }

  // ---- HTTP Helpers ----

  Future<Map<String, String>> _adminHeaders() async {
    final token = await getAdminToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, String>> _tailorHeaders() async {
    final token = await getTailorToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, String>> _cuttingMasterHeaders() async {
    final token = await getCuttingMasterToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, String> _publicHeaders() => {'Content-Type': 'application/json'};

  dynamic _parseResponse(http.Response response) {
    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(body);
    }

    String errorMessage;
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      errorMessage =
          decoded['error'] as String? ?? decoded['message'] as String? ?? body;
    } catch (_) {
      errorMessage = body;
    }

    throw ApiException.fromStatus(response.statusCode, errorMessage);
  }

  // ---- Public requests ----

  Future<dynamic> publicGet(String url) async {
    final response = await http.get(
      Uri.parse(url),
      headers: _publicHeaders(),
    );
    return _parseResponse(response);
  }

  Future<dynamic> publicPost(String url, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: _publicHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  // ---- Admin authenticated requests ----

  Future<dynamic> adminGet(String url) async {
    final response =
        await http.get(Uri.parse(url), headers: await _adminHeaders());
    return _parseResponse(response);
  }

  Future<dynamic> adminPost(String url, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: await _adminHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> adminPut(String url, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse(url),
      headers: await _adminHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> adminPatch(String url, Map<String, dynamic> body) async {
    final response = await http.patch(
      Uri.parse(url),
      headers: await _adminHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> adminDelete(String url) async {
    final response =
        await http.delete(Uri.parse(url), headers: await _adminHeaders());
    return _parseResponse(response);
  }

  // ---- Tailor authenticated requests ----

  Future<dynamic> tailorGet(String url) async {
    final response =
        await http.get(Uri.parse(url), headers: await _tailorHeaders());
    return _parseResponse(response);
  }

  Future<dynamic> tailorPost(String url, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: await _tailorHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> tailorPatch(String url, Map<String, dynamic> body) async {
    final response = await http.patch(
      Uri.parse(url),
      headers: await _tailorHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> tailorPut(String url, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse(url),
      headers: await _tailorHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  // ---- Cutting Master authenticated requests ----

  Future<dynamic> cuttingMasterGet(String url) async {
    final response = await http.get(
        Uri.parse(url), headers: await _cuttingMasterHeaders());
    return _parseResponse(response);
  }

  Future<dynamic> cuttingMasterPost(
      String url, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse(url),
      headers: await _cuttingMasterHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }

  Future<dynamic> cuttingMasterPatch(
      String url, Map<String, dynamic> body) async {
    final response = await http.patch(
      Uri.parse(url),
      headers: await _cuttingMasterHeaders(),
      body: jsonEncode(body),
    );
    return _parseResponse(response);
  }
}
