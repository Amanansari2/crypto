import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocalStorageService {


  final SharedPreferences prefs;

  LocalStorageService(this.prefs);

  static const String _themeKey = "themeMode";
  static const String _onboardingKey = "onboarding_seen";
  static const String _closePositionConfirmationKey =
      "close_position_confirmation_skipped";

  static const String _reversePositionConfirmationKey =
      "reverse_position_confirmation_skipped";

  static const String _cancelOrderConfirmationKey =
      "cancel_order_confirmation_skipped";

  static const String _cancelAdditionalTpSlConfirmationKey =
      "cancel_additional_tpsl_confirmation_skipped";

  static const String _logoutConfirmationKey =
      "logout_confirmation_skipped";

  static const String _tokenKey = "auth_token";
  static const String _refreshTokenKey = "refresh_token";
  static const String _userKey = "user";

  static const String _quickAccessKey = "home_quick_access";
  static const String _leverageKey = "trading_leverage";
  static const int defaultLeverage = 3;

  static const String _priceTypeKey = "trading_price_type";

  static const String _pendingOrderPrefix = 'pending_order_';
  static const String _positionModeKey = 'position_mode';

  //<<----------------[ Theme ]----------------->>

  /// Save theme
  Future<void> saveTheme(String theme) async {
    await prefs.setString(_themeKey, theme);
  }

  /// Get theme
  String getTheme() {
    return prefs.getString(_themeKey) ?? "system";
  }

  //<<----------------[ OnBoarding ]----------------->>

  Future<void> setOnboardingSeen() async {
    await prefs.setBool(_onboardingKey, true);
  }

  bool isOnboardingSeen() {
    return prefs.getBool(_onboardingKey) ?? false;
  }

// ---------------- Close Position Confirmation ----------------

  Future<void> setClosePositionConfirmationSkipped() async {
    await prefs.setBool(_closePositionConfirmationKey, true);
  }

  bool isClosePositionConfirmationSkipped() {
    return prefs.getBool(_closePositionConfirmationKey) ?? false;
  }

// ---------------- Reverse Position Confirmation ----------------

  Future<void> setReversePositionConfirmationSkipped() async {
    await prefs.setBool(_reversePositionConfirmationKey, true);
  }

  bool isReversePositionConfirmationSkipped() {
    return prefs.getBool(_reversePositionConfirmationKey) ?? false;
  }

// ---------------- Cancel Order Confirmation ----------------

  Future<void> setCancelOrderConfirmationSkipped() async {
    await prefs.setBool(_cancelOrderConfirmationKey, true);
  }

  bool isCancelOrderConfirmationSkipped() {
    return prefs.getBool(_cancelOrderConfirmationKey) ?? false;
  }

// ---------------- Cancel Additional TP/SL Confirmation ----------------

  Future<void> setCancelAdditionalTpSlConfirmationSkipped() async {
    await prefs.setBool(_cancelAdditionalTpSlConfirmationKey, true);
  }

  bool isCancelAdditionalTpSlConfirmationSkipped() {
    return prefs.getBool(_cancelAdditionalTpSlConfirmationKey) ?? false;
  }

// ---------------- Logout Confirmation ----------------

  Future<void> setNeverShowLogoutConfirmation(bool value) async {
    await prefs.setBool(_logoutConfirmationKey, value);
  }

  bool getNeverShowLogoutConfirmation() {
    return prefs.getBool(_logoutConfirmationKey) ?? false;
  }


  //<<----------------[ Authentication ]----------------->>

// Save JWT Token
  Future<void> saveToken(String token) async {
    await prefs.setString(_tokenKey, token);
  }

// Get JWT Token
  String? getToken() {
    return prefs.getString(_tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await prefs.setString(_refreshTokenKey, token);
  }

  String? getRefreshToken() {
    return prefs.getString(_refreshTokenKey);
  }

  // Get trading id
  String? getTradingUid() {
    return getUser()?['trading_uid']?.toString();
  }

// Save User Data
  Future<void> saveUser(Map<String, dynamic> user) async {
    await prefs.setString(
      _userKey,
      jsonEncode(user),
    );
  }

// Get User Data
  Map<String, dynamic>? getUser() {
    final userData = prefs.getString(_userKey);

    if (userData == null) return null;

    return Map<String, dynamic>.from(
      jsonDecode(userData),
    );
  }

// Save Complete Auth Data
  Future<void> saveAuthData({
    required String token,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) async {
    await saveToken(token);
    await saveRefreshToken(refreshToken);
    await saveUser(user);
  }

// Clear Auth Data (Logout)
  Future<void> clearAuthData() async {
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
  }


  //<<----------------[ Quick Access ]----------------->>

  Future<void> saveQuickAccess(List<String> selectedIds) async {
    await prefs.setStringList(_quickAccessKey, selectedIds);
  }

  List<String> getQuickAccess() {
    return prefs.getStringList(_quickAccessKey) ?? [];
  }


  //<<----------------[ Trading Leverage ]----------------->>

  Future<void> saveLeverage({
    required String symbol,
    required int leverage,
  }) async {
    await prefs.setInt(
      '$_leverageKey${symbol.toUpperCase()}',
      leverage,
    );
  }

  int getLeverage({
    required String symbol,
  }) {
    return prefs.getInt(
      '$_leverageKey${symbol.toUpperCase()}',
    ) ?? defaultLeverage;
  }

  //<<----------------[ Trading Price Type ]----------------->>

  Future<void> savePriceType(String priceType) async {
    await prefs.setString(_priceTypeKey, priceType);
  }

  String getPriceType() {
    return prefs.getString(_priceTypeKey) ?? 'USDT';
  }



  // ---------------- Pending Trading Orders ----------------

  String _getPendingOrderKey({
    required String accountId,
    required String orderType,
  }) {
    return '$_pendingOrderPrefix${accountId}_${orderType.toUpperCase()}';
  }

  /// Save pending order with its idempotency key and exact request payload.
  Future<void> savePendingOrder({
    required String accountId,
    required String orderType,
    required Map<String, dynamic> order,
  }) async {
    final key = _getPendingOrderKey(
      accountId: accountId,
      orderType: orderType,
    );

    await prefs.setString(key, jsonEncode(order));
  }

  /// Retrieve pending order after retry or app restart.
  Map<String, dynamic>? getPendingOrder({
    required String accountId,
    required String orderType,
  }) {
    final key = _getPendingOrderKey(
      accountId: accountId,
      orderType: orderType,
    );

    final data = prefs.getString(key);

    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  /// Clear pending order after confirmed execution or rejection.
  Future<void> clearPendingOrder({
    required String accountId,
    required String orderType,
  }) async {
    final key = _getPendingOrderKey(
      accountId: accountId,
      orderType: orderType,
    );

    await prefs.remove(key);
  }



  // ---------------- Modes Oneway / Hedge ----------------

  Future<void> savePositionMode(String mode) async {
    await prefs.setString(_positionModeKey, mode);
  }

  String getPositionMode() {
    return prefs.getString(_positionModeKey) ?? 'ONE_WAY';
  }



}
