import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../config/env.dart';
import '../constants/app_sharedPref_keys.dart';
import '../routes/app_routes.dart';
import '../services/shared_pref_service.dart';
import 'api_exception.dart';

class DioClient {
  late final Dio dio;

  DioClient({String? customBaseUrl, String? token, bool? isApplyToken, bool? isFromLogin}) {
    dio = Dio(
      BaseOptions(
        baseUrl: customBaseUrl ?? Env.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(minutes: 5),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      ),
    );

    _initializeInterceptors(token: token,isApplyToken: isApplyToken,isFromLogin: isFromLogin);
  }

  void _initializeInterceptors({String? token, bool? isApplyToken,bool? isFromLogin}) {
    // Logging (Disable in production if needed)
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
      ),
    );

    // Auth Token Interceptor (Ready for future use)
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if(isApplyToken != null && !isApplyToken){
            return handler.next(options);
          }
          final bearerToken = token ?? SharedPrefService.getString(AppSharedprefKeys.userToken);
          if (bearerToken != null && bearerToken.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $bearerToken";
            log("Bearer $bearerToken");
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // /// Logout on Unauthorized / Forbidden
          if(!(isFromLogin ?? false)){
            if (error.response?.statusCode == 401) {
              SharedPrefService.remove(AppSharedprefKeys.isLoggedIn);
              SharedPrefService.remove(AppSharedprefKeys.userToken);
              SharedPrefService.remove(AppSharedprefKeys.userData);
              // Future.delayed(Duration(seconds: 1),() => Get.offAllNamed(AppRoutes.auth));
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Centralized Error Handling
  ApiException handleError(DioException error) {

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(message: "Connection timeout");

      case DioExceptionType.sendTimeout:
        return ApiException(message: "Send timeout");

      case DioExceptionType.receiveTimeout:
        return ApiException(message: "Receive timeout");

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;

        return ApiException(
          message: data is Map && data["message"] != null
              ? data["message"]
              : "Server error occurred",
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return ApiException(message: "Request was cancelled");

      case DioExceptionType.connectionError:
        return ApiException(message: "No internet connection");

      case DioExceptionType.unknown:
      default:
        return ApiException(
          message: error.message ?? "Unexpected error occurred",
        );
    }
  }
}
