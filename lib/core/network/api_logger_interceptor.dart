import 'package:dio/dio.dart';
import 'dart:developer' as developer;

class ApiLoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final headers = options.headers;
    final data = options.data;
    final queryParams = options.queryParameters;

    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API REQUEST',
    );
    developer.log('[$method] $uri', name: 'API REQUEST');
    
    if (queryParams.isNotEmpty) {
      developer.log('Query Parameters: $queryParams', name: 'API REQUEST');
    }
    
    if (headers.isNotEmpty) {
      developer.log('Headers: $headers', name: 'API REQUEST');
    }
    
    if (data != null) {
      developer.log('Body: $data', name: 'API REQUEST');
    }
    
    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API REQUEST',
    );

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final statusCode = response.statusCode;
    final uri = response.requestOptions.uri.toString();
    final data = response.data;
    final headers = response.headers.map;

    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API RESPONSE',
    );
    developer.log('[$statusCode] $uri', name: 'API RESPONSE');
    
    if (headers.isNotEmpty) {
      developer.log('Response Headers: $headers', name: 'API RESPONSE');
    }
    
    developer.log('Response Data: $data', name: 'API RESPONSE');
    
    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API RESPONSE',
    );

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode ?? 'N/A';
    final uri = err.requestOptions.uri.toString();
    final message = err.message;
    final responseData = err.response?.data;
    final headers = err.response?.headers.map;

    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API ERROR',
    );
    developer.log('[$statusCode] $uri', name: 'API ERROR');
    developer.log('Error Message: $message', name: 'API ERROR');
    
    if (headers != null && headers.isNotEmpty) {
      developer.log('Response Headers: $headers', name: 'API ERROR');
    }
    
    if (responseData != null) {
      developer.log('Error Response Data: $responseData', name: 'API ERROR');
    }
    
    developer.log(
      '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
      name: 'API ERROR',
    );

    super.onError(err, handler);
  }
}
