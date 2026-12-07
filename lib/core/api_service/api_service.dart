import 'dart:developer';

import 'package:dio/dio.dart';
import '../network/dio_client.dart';

class ApiService {
  final DioClient _dioClient;

  ApiService({String? baseUrl,String? token, bool? isApplyToken, bool? isFromLogin})
      : _dioClient = DioClient(customBaseUrl: baseUrl, isApplyToken: isApplyToken,isFromLogin: isFromLogin);

  // ================================
  // GET
  // ================================
  Future<dynamic> get(
      String endpoint, {
        Map<String, dynamic>? queryParams,
        Map<String, dynamic>? headers,
      }) async {
    try {
      await Future.delayed(Duration(seconds: 1));
      final response = await _dioClient.dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // POST
  // ================================
  Future<dynamic> post(
      String endpoint, {
        dynamic data,
        Map<String, dynamic>? queryParams,
        Map<String, dynamic>? headers,
        Function(double percent)? onProgress
      }) async {
    try {
      final response = await _dioClient.dio.post(
        endpoint,
        data: data,
        queryParameters: queryParams,
        options: Options(headers: headers),
        onSendProgress: (sent, total) {
          double percent = total != 0 ? (sent / total * 100) : 0;
          if(onProgress != null){
            onProgress(percent);
          }
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // PUT
  // ================================
  Future<dynamic> put(
      String endpoint, {
        dynamic data,
      }) async {
    try {
      final response = await _dioClient.dio.put(
        endpoint,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // PATCH
  // ================================
  Future<dynamic> patch(
      String endpoint, {
        dynamic data,
      }) async {
    try {
      final response = await _dioClient.dio.patch(
        endpoint,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // DELETE
  // ================================
  Future<dynamic> delete(
      String endpoint, {
        dynamic data,
      }) async {
    try {
      final response = await _dioClient.dio.delete(
        endpoint,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // MULTIPART (Single File)
  // ================================
  Future<dynamic> uploadFile({
    required String endpoint,
    required String filePath,
    required String fileField,
    Map<String, dynamic>? fields,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        if (fields != null) ...fields,
        fileField: await MultipartFile.fromFile(filePath),
      });

      final response = await _dioClient.dio.post(
        endpoint,
        data: formData,
        options: Options(
          contentType: "multipart/form-data",
        ),
      );

      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // MULTIPART (Multiple Files)
  // ================================
  Future<dynamic> uploadMultipleFiles({
    required String endpoint,
    required List<String> filePaths,
    required String fileField,
    Map<String, dynamic>? fields,
  }) async {
    try {
      List<MultipartFile> files = [];

      for (String path in filePaths) {
        files.add(await MultipartFile.fromFile(path));
      }

      FormData formData = FormData.fromMap({
        if (fields != null) ...fields,
        fileField: files,
      });

      final response = await _dioClient.dio.post(
        endpoint,
        data: formData,
        options: Options(contentType: "multipart/form-data"),
      );

      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // ================================
  // DOWNLOAD FILE
  // ================================
  Future<String> downloadFile(
      String url, {
        required String savePath,
        Map<String, dynamic>? headers,
        Function(double percent)? onProgress,
      }) async {
    try {
      await _dioClient.dio.download(url, savePath, options: Options(
          headers: headers,
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            double percent = (received / total) * 100;
            onProgress(percent);
          }
        },
      );

      return savePath;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
