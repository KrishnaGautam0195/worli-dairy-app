class ApiResponseModel<T> {
  final bool success;
  final String? message;
  final T? data;
  final Meta? meta;

  ApiResponseModel({
    required this.success,
    this.message,
    this.data,
    this.meta,
  });

  /// From JSON
  factory ApiResponseModel.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic json)? fromJsonT,
      ) {
    return ApiResponseModel<T>(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
        meta: json['meta'] != null ? Meta.fromJson(json['meta']) : null
    );
  }

  /// To JSON
  Map<String, dynamic> toJson(
      dynamic Function(T value)? toJsonT,
      ) {
    return {
      "success": success,
      "message": message,
      "data": data != null && toJsonT != null
          ? toJsonT(data as T)
          : data,
      "meta": meta
    };
  }
}

class Meta {
  Meta({
    this.page,
    this.limit,
    this.total,
    this.totalPages,
    this.hasMore,
  });

  Meta.fromJson(dynamic json) {
    page = json['page'];
    limit = json['limit'];
    total = json['total'];
    totalPages = json['totalPages'];
    // Support explicit hasMore OR derive it from page/totalPages
    if (json['hasMore'] != null) {
      hasMore = json['hasMore'];
    } else if (page != null && totalPages != null) {
      hasMore = page! < totalPages!;
    } else {
      hasMore = false;
    }
  }

  num? page;
  num? limit;
  num? total;
  num? totalPages;
  bool? hasMore;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['page'] = page;
    map['limit'] = limit;
    map['total'] = total;
    map['totalPages'] = totalPages;
    map['hasMore'] = hasMore;
    return map;
  }
}


abstract class Serializable {
  Map<String, dynamic> toJson();
}