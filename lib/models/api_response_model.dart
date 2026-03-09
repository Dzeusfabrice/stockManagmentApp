class ApiResponseModel<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;

  ApiResponseModel({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
  });

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponseModel<T>(
      success: json['success'] as bool? ?? true,
      data: fromJsonT != null && json['data'] != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      message: json['message'] as String?,
      statusCode: json['status_code'] as int?,
    );
  }
}
