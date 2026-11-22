// import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
// import 'package:dio/dio.dart';
//
// class AuthInterceptor extends Interceptor {
//   final Future<String?> Function() tokenGetter;
//   final Dio dio;
//
//   final int maxRetries = 3;
//
//   AuthInterceptor({
//     required this.tokenGetter,
//     required this.dio,
//   });
//
//   @override
//   Future<void> onRequest(
//       RequestOptions options,
//       RequestInterceptorHandler handler,
//       ) async {
//     try {
//       if (options.extra['requireAuth'] == true) {
//         final token = await tokenGetter();
//
//         if (token == null || token.trim().isEmpty) {
//           return handler.reject(
//             DioException(
//               requestOptions: options,
//               type: DioExceptionType.cancel,
//               error: 'Authentication token is required',
//             ),
//           );
//         }
//
//         options.headers['Authorization'] = 'Bearer ${token.trim()}';
//       }
//
//       handler.next(options);
//     } catch (error) {
//       handler.reject(
//         DioException(
//           requestOptions: options,
//           error: error,
//         ),
//       );
//     }
//   }
//
//   @override
//   void onError(
//       DioException e,
//       ErrorInterceptorHandler handler,
//       ) async {
//     final requestOptions = e.requestOptions;
//     final retryCount = requestOptions.extra['retry_count'] ?? 0;
//
//     final isGetRequest =
//         requestOptions.method.toUpperCase() == 'GET';
//
//     if (isGetRequest && _shouldRetry(e, retryCount)) {
//       requestOptions.extra['retry_count'] = retryCount + 1;
//
//       LogHelper.error(
//         'API Retry ${retryCount + 1} → ${requestOptions.uri}',
//         error: e,
//       );
//
//       try {
//         final response = await dio.fetch(requestOptions);
//         return handler.resolve(response);
//       } on DioException catch (retryError) {
//         return handler.next(retryError);
//       } catch (error) {
//         return handler.next(e);
//       }
//     }
//
//     handler.next(e);
//   }
//
//   bool _shouldRetry(DioException e, int retryCount) {
//     final retryAble =
//         e.type == DioExceptionType.connectionTimeout ||
//             e.type == DioExceptionType.sendTimeout ||
//             e.type == DioExceptionType.receiveTimeout ||
//             e.type == DioExceptionType.unknown;
//
//     return retryAble && retryCount < maxRetries;
//   }
// }



// import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
// import 'package:dio/dio.dart';
//
// class AuthInterceptor extends Interceptor {
//   final Future<String?> Function() tokenGetter;
//   final Dio dio;
//   final Future<void> Function() onUnauthorized;
//
//   final int maxRetries = 3;
//
//   AuthInterceptor({
//     required this.tokenGetter,
//     required this.dio,
//     required this.onUnauthorized,
//   });
//
//   @override
//   Future<void> onRequest(
//       RequestOptions options,
//       RequestInterceptorHandler handler,
//       ) async {
//     try {
//       if (options.extra['requireAuth'] == true) {
//         final token = await tokenGetter();
//
//         if (token == null || token.trim().isEmpty) {
//           return handler.reject(
//             DioException(
//               requestOptions: options,
//               type: DioExceptionType.cancel,
//               error: 'Authentication token is required',
//             ),
//           );
//         }
//
//         options.headers['Authorization'] = 'Bearer ${token.trim()}';
//       }
//
//       handler.next(options);
//     } catch (error) {
//       handler.reject(
//         DioException(
//           requestOptions: options,
//           error: error,
//         ),
//       );
//     }
//   }
//
//   @override
//   void onError(
//       DioException e,
//       ErrorInterceptorHandler handler,
//       ) async {
//     final requestOptions = e.requestOptions;
//
//     // Handle unauthorized authenticated requests globally.
//     if (e.response?.statusCode == 401 ) {
//       try {
//         await onUnauthorized();
//       } catch (error) {
//         LogHelper.error(
//           'Unauthorized handler failed',
//           error: error,
//         );
//       }
//
//       return handler.next(e);
//     }
//
//     final retryCount = requestOptions.extra['retry_count'] ?? 0;
//
//     final isGetRequest =
//         requestOptions.method.toUpperCase() == 'GET';
//
//     if (isGetRequest && _shouldRetry(e, retryCount)) {
//       requestOptions.extra['retry_count'] = retryCount + 1;
//
//       LogHelper.error(
//         'API Retry ${retryCount + 1} → ${requestOptions.uri}',
//         error: e,
//       );
//
//       try {
//         final response = await dio.fetch(requestOptions);
//         return handler.resolve(response);
//       } on DioException catch (retryError) {
//         return handler.next(retryError);
//       } catch (error) {
//         return handler.next(e);
//       }
//     }
//
//     handler.next(e);
//   }
//
//   bool _shouldRetry(DioException e, int retryCount) {
//     final retryAble =
//         e.type == DioExceptionType.connectionTimeout ||
//             e.type == DioExceptionType.sendTimeout ||
//             e.type == DioExceptionType.receiveTimeout ||
//             e.type == DioExceptionType.unknown;
//
//     return retryAble && retryCount < maxRetries;
//   }
// }



import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
import 'package:crypto_app/core/utils/constants/api_urls.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  final Future<String?> Function() tokenGetter;
  final Future<String?> Function() refreshTokenGetter;

  final Future<void> Function({
  required String accessToken,
  required String refreshToken,
  }) saveTokens;

  final Dio dio;
  final Future<void> Function() onUnauthorized;

  final int maxRetries = 3;

  Future<bool>? _refreshFuture;

  AuthInterceptor({
    required this.tokenGetter,
    required this.refreshTokenGetter,
    required this.saveTokens,
    required this.dio,
    required this.onUnauthorized,
  });

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    try {
      if (options.extra['requireAuth'] == true) {
        final token = await tokenGetter();

        if (token == null || token.trim().isEmpty) {
          return handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
              error: 'Authentication token is required',
            ),
          );
        }

        options.headers['Authorization'] = 'Bearer ${token.trim()}';
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
        ),
      );
    }
  }

  @override
  void onError(
      DioException e,
      ErrorInterceptorHandler handler,
      ) async {
    final requestOptions = e.requestOptions;

    if (e.response?.statusCode == 401) {
      // Refresh request ka 401 recursively handle nahi karna.
      if (requestOptions.extra['skipUnauthorized'] == true) {
        return handler.next(e);
      }

      final isAuthenticated =
          requestOptions.extra['requireAuth'] == true;

      final alreadyRetried =
          requestOptions.extra['auth_retry'] == true;

      if (isAuthenticated && !alreadyRetried) {
        final refreshed = await _refreshAccessToken();

        if (refreshed) {
          try {
            requestOptions.extra['auth_retry'] = true;

            final response = await dio.fetch(requestOptions);

            return handler.resolve(response);
          } on DioException catch (retryError) {
            if (retryError.response?.statusCode == 401) {
              await _handleUnauthorized();
            }

            return handler.next(retryError);
          } catch (_) {
            return handler.next(e);
          }
        }

        await _handleUnauthorized();
        return handler.next(e);
      }

      // Preserve existing behavior for other 401 responses.
      await _handleUnauthorized();
      return handler.next(e);
    }

    final retryCount = requestOptions.extra['retry_count'] ?? 0;

    final isGetRequest =
        requestOptions.method.toUpperCase() == 'GET';

    if (isGetRequest && _shouldRetry(e, retryCount)) {
      requestOptions.extra['retry_count'] = retryCount + 1;

      LogHelper.error(
        'API Retry ${retryCount + 1} → ${requestOptions.uri}',
        error: e,
      );

      try {
        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } on DioException catch (retryError) {
        return handler.next(retryError);
      } catch (_) {
        return handler.next(e);
      }
    }

    handler.next(e);
  }

  Future<bool> _refreshAccessToken() {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    final future = _performRefresh();
    _refreshFuture = future;

    return future.whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<bool> _performRefresh() async {
    try {
      final refreshToken = await refreshTokenGetter();

      if (refreshToken == null || refreshToken.trim().isEmpty) {
        return false;
      }

      final response = await dio.post(
        ApiUrls.refresh,
        data: {
          'refresh_token': refreshToken,
        },
        options: Options(
          extra: {
            'requireAuth': false,
            'skipUnauthorized': true,
          },
        ),
      );

      final responseData =
      Map<String, dynamic>.from(response.data as Map);

      if (responseData['success'] != true) {
        return false;
      }

      final data =
      Map<String, dynamic>.from(responseData['data'] as Map);

      final newAccessToken = data['token']?.toString() ?? '';
      final newRefreshToken =
          data['refresh_token']?.toString() ?? '';

      if (newAccessToken.isEmpty || newRefreshToken.isEmpty) {
        return false;
      }

      await saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      return true;
    } catch (error) {
      LogHelper.error(
        'Token refresh failed',
        error: error,
      );

      return false;
    }
  }

  Future<void> _handleUnauthorized() async {
    try {
      await onUnauthorized();
    } catch (error) {
      LogHelper.error(
        'Unauthorized handler failed',
        error: error,
      );
    }
  }

  bool _shouldRetry(DioException e, int retryCount) {
    final retryAble =
        e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.unknown;

    return retryAble && retryCount < maxRetries;
  }
}
