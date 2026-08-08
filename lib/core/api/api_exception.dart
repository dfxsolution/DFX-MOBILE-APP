import 'package:dio/dio.dart';

// ============================================================================
// API EXCEPTION — single client-side representation of a failed call
// ============================================================================
// Every DFX-Backend endpoint returns the same envelope on failure:
//
//   { "success": false,
//     "message": "Request validation failed",
//     "errors": [ { "code": "VALIDATION_ERROR", "message": "...",
//                   "field": "username" } ] }
//
// This class is the one place that shape is parsed, so screens never touch
// DioException or raw response maps.

enum ApiErrorKind {
  /// No usable connection, DNS failure, or the host refused the socket.
  network,

  /// The request was sent but the server did not answer in time.
  timeout,

  /// 401 — credentials missing/invalid/expired and refresh did not recover.
  unauthorized,

  /// 403 — authenticated, but not allowed to perform this action.
  forbidden,

  /// 404 — resource does not exist (or is not visible to this caller; the
  /// backend deliberately returns 404 rather than 403 for other users' rows).
  notFound,

  /// 409 — conflict, e.g. duplicate email/phone, item already in wishlist.
  conflict,

  /// 422 / 400 — request body failed validation.
  validation,

  /// 5xx — the server failed.
  server,

  /// Anything not otherwise classified.
  unknown,
}

class ApiException implements Exception {
  final ApiErrorKind kind;

  /// Human-readable text safe to show the user directly.
  final String message;

  /// Backend error code (e.g. `VALIDATION_ERROR`, `FORBIDDEN`) when supplied.
  final String? code;

  /// Field name for validation errors, when the backend identifies one.
  final String? field;

  final int? statusCode;

  const ApiException({
    required this.kind,
    required this.message,
    this.code,
    this.field,
    this.statusCode,
  });

  bool get isUnauthorized => kind == ApiErrorKind.unauthorized;

  /// Builds an [ApiException] from anything Dio can throw.
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          kind: ApiErrorKind.timeout,
          message: 'The server took too long to respond. Please try again.',
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return const ApiException(
          kind: ApiErrorKind.network,
          message:
              'Could not reach the server. Check your connection and try again.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Request cancelled.',
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final status = e.response?.statusCode;
    final parsed = _parseEnvelope(e.response?.data);

    return ApiException(
      kind: _kindForStatus(status),
      message: parsed.message ?? _fallbackMessageFor(status),
      code: parsed.code,
      field: parsed.field,
      statusCode: status,
    );
  }

  static ApiErrorKind _kindForStatus(int? status) {
    if (status == null) return ApiErrorKind.unknown;
    if (status == 401) return ApiErrorKind.unauthorized;
    if (status == 403) return ApiErrorKind.forbidden;
    if (status == 404) return ApiErrorKind.notFound;
    if (status == 409) return ApiErrorKind.conflict;
    if (status == 400 || status == 422) return ApiErrorKind.validation;
    if (status >= 500) return ApiErrorKind.server;
    return ApiErrorKind.unknown;
  }

  static String _fallbackMessageFor(int? status) {
    if (status != null && status >= 500) {
      return 'Something went wrong on our end. Please try again shortly.';
    }
    return 'Something went wrong. Please try again.';
  }

  /// Pulls `message` / `errors[0].code` / `errors[0].field` out of the standard
  /// response envelope, tolerating any shape it might arrive in.
  static _Envelope _parseEnvelope(dynamic data) {
    if (data is! Map) return const _Envelope();

    String? message = data['message'] as String?;
    String? code;
    String? field;

    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map) {
        code = first['code'] as String?;
        field = first['field'] as String?;
        // The per-error message is more specific than the envelope's summary
        // (e.g. "Field required" for username vs. "Request validation failed").
        final detail = first['message'] as String?;
        if (detail != null && detail.isNotEmpty) {
          message = field != null && field.isNotEmpty
              ? '$detail (${_humanizeField(field)})'
              : detail;
        }
      }
    }

    return _Envelope(message: message, code: code, field: field);
  }

  static String _humanizeField(String field) =>
      field.replaceAll('_', ' ').trim();

  @override
  String toString() => 'ApiException($kind, $statusCode): $message';
}

class _Envelope {
  final String? message;
  final String? code;
  final String? field;
  const _Envelope({this.message, this.code, this.field});
}
