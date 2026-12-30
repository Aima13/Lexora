import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/app_config.dart';
import '../models/lexora_models.dart';

class AuthProvider extends ChangeNotifier {
  static const _onboardingKey = 'lexora_onboarding_done';
  final ApiClient _api = ApiClient.instance;

  LexoraUser? _user;
  bool _initialized = false;
  bool _onboardingDone = false;
  bool _loading = false;
  String? _error;

  LexoraUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get initialized => _initialized;
  bool get onboardingDone => _onboardingDone;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> initialize() async {
    await AppConfig.load();
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(_onboardingKey) ?? false;

    final token = await _api.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        final data = await _api.getJson('/auth/me');
        _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      } catch (e) {
        if (e is ApiException && e.statusCode == 401) {
          await _api.clearToken();
        }
        _user = null;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.postJson('/auth/login', {
        'email': email.trim(),
        'password': password,
      });
      await _api.saveToken(data['token'].toString());
      _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String city = '',
    String accountType = 'individual',
    String role = 'user',
    required bool acceptTerms,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.postJson('/auth/register', {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        if (city.trim().isNotEmpty) 'city': city.trim(),
        'accountType': accountType,
        'role': role == 'lawyer' ? 'lawyer' : 'user',
        'acceptTerms': acceptTerms,
      });
      await _api.saveToken(data['token'].toString());
      _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshUser() async {
    try {
      final data = await _api.getJson('/auth/me');
      _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> updateProfile({
    String? fullName,
    String? language,
    String? phone,
    String? city,
    String? accountType,
    bool? notificationsEnabled,
  }) async {
    try {
      final data = await _api.putJson('/auth/me', {
        if (fullName != null) 'fullName': fullName,
        if (language != null) 'language': language,
        if (phone != null) 'phone': phone,
        if (city != null) 'city': city,
        if (accountType != null) 'accountType': accountType,
        if (notificationsEnabled != null) 'notificationsEnabled': notificationsEnabled,
      });
      _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String> forgotPassword(String email) async {
    final data = await _api.postJson('/auth/forgot-password', {'email': email.trim()});
    return (data['message'] ?? 'Request processed.').toString();
  }

  Future<void> logout() async {
    try {
      await _api.postJson('/auth/logout');
    } catch (_) {}
    await _api.clearToken();
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    try {
      await _api.deleteJson('/auth/me');
      await _api.clearToken();
      _user = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unlockAdmin(String passcode) async {
    _error = null;
    try {
      final data = await _api.postJson('/admin/unlock', {'passcode': passcode});
      if (data['token'] != null) {
        await _api.saveToken(data['token'].toString());
      }
      if (data['user'] is Map) {
        _user = LexoraUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
