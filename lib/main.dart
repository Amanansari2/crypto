import 'dart:ui';
import 'package:crypto_app/shared/providers/app_provider.dart';
import 'package:crypto_app/shared/services/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'app/router/route_names.dart';
import 'core/network/dio_client.dart';

bool _isHandlingUnauthorized = false;

Future<void> _handleUnauthorized(
    LocalStorageService localStorage,
    ) async {
  if (_isHandlingUnauthorized) return;

  _isHandlingUnauthorized = true;

  try {
    await localStorage.clearAuthData();

    final context = AppRouter.rootNavigatorKey.currentContext;

    if (context != null && context.mounted) {
      final currentLocation =
          GoRouter.of(context).state.matchedLocation;

      if (currentLocation != RouteNames.signIn) {
        context.goNamed(RouteNames.signInName);
      }
    }
  } finally {
    _isHandlingUnauthorized = false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // final stopwatch = Stopwatch()..start();

  // debugPrint('[STARTUP] Binding initialized');

  final prefs = await SharedPreferences.getInstance();
  // debugPrint('STARTUP: SharedPreferences ${stopwatch.elapsedMilliseconds} ms');
  final localStorage = LocalStorageService(prefs);

  DioClient.initialize(
    tokenGetter: () async => localStorage.getToken(),
  refreshTokenGetter: () async =>
  localStorage.getRefreshToken(),

  saveTokens: ({
  required String accessToken,
  required String refreshToken,
  }) async {
    await localStorage.saveToken(accessToken);
    await localStorage.saveRefreshToken(refreshToken);
  },
    onUnauthorized: () => _handleUnauthorized(localStorage),
  );

  // debugPrint('STARTUP: Before runApp ${stopwatch.elapsedMilliseconds} ms');
  //
  // FlutterError.onError = (details) {
  //   FlutterError.presentError(details);
  //   debugPrint('[STARTUP ERROR] ${details.exception}');
  //   debugPrint('${details.stack}');
  // };

  // PlatformDispatcher.instance.onError = (error, stack) {
  //   debugPrint('[STARTUP FATAL] $error');
  //   debugPrint('$stack');
  //   return false;
  // };

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        localStorageProvider.overrideWithValue(localStorage),
      ],
      child: const MyApp(),
    ),
  );
  // debugPrint(
  //   '[STARTUP] runApp called: ${stopwatch.elapsedMilliseconds} ms',
  // );
}

