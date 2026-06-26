class ApiResponse<T> {
  final T? data;
  final ApiMeta? meta;
  final ApiError? errors;

  ApiResponse({this.data, this.meta, this.errors});

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic) fromJsonT) {
    return ApiResponse(
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      meta: json['meta'] != null && json['meta'] is Map<String, dynamic> ? ApiMeta.fromJson(json['meta']) : null,
      errors: json['errors'] != null ? ApiError.fromJson(json['errors']) : null,
    );
  }
}

class ApiMeta {
  final int? count;
  final String? next;
  final String? previous;

  ApiMeta({this.count, this.next, this.previous});

  factory ApiMeta.fromJson(Map<String, dynamic> json) {
    return ApiMeta(
      count: json['count'],
      next: json['next'],
      previous: json['previous'],
    );
  }
}

class ApiError {
  final int? code;
  final String? message;
  final Map<String, dynamic>? details;

  ApiError({this.code, this.message, this.details});

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'],
      message: json['message'],
      details: json['details'],
    );
  }
}
