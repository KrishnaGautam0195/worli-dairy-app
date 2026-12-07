
import '../api_service/api_urls.dart';

enum Environment { dev, prod }

class Env {
  static Environment current = Environment.dev;

  static String get baseUrl {
    switch (current) {
      case Environment.prod:
        return ApiUrls.baseUrl + ApiUrls.apiVersion;
      case Environment.dev:
        return ApiUrls.baseUrl + ApiUrls.apiVersion;
      default:
        return ApiUrls.baseUrl + ApiUrls.apiVersion;
    }
  }
}
