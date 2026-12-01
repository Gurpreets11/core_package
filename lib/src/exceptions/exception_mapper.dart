import 'package:dio/dio.dart';

import 'app_exception.dart';
import 'failure.dart';

/// Converts thrown exceptions (Dio errors, [AppException]s, or anything
/// unexpected) into a [Failure] value that the `domain`/`presentation`
/// layers can handle uniformly.
///
/// Typical usage inside a repository implementation:
/// ```dart
/// try {
///   final result = await remoteDataSource.fetchLeads();
///   return Right(result);
/// } catch (error) {
///   return Left(ExceptionMapper.toFailure(error));
/// }
/// ```
abstract final class ExceptionMapper {
  /// Maps [error] to the most appropriate [Failure].
  static Failure toFailure(Object error) {
    if (error is AppException) {
      return _fromAppException(error);
    }
    if (error is DioException) {
      return _fromDioException(error);
    }
    return UnknownFailure(error.toString());
  }

  static Failure _fromAppException(AppException exception) {
    return switch (exception) {
      NetworkException() => NetworkFailure(exception.message),
      TimeoutException() => TimeoutFailure(exception.message),
      UnauthorizedException() => UnauthorizedFailure(exception.message),
      CacheException() => CacheFailure(exception.message),
      ServerException() => ServerFailure(exception.message),
      _ => UnknownFailure(exception.message),
    };
  }

  static Failure _fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final serverMessage = _serverMessage(error.response?.data);
        if (statusCode == 401) {
          return serverMessage != null
              ? UnauthorizedFailure(serverMessage)
              : const UnauthorizedFailure();
        }
        return ServerFailure(
          serverMessage ??
              error.response?.statusMessage ??
              'Server error ($statusCode).',
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return UnknownFailure(error.message ?? 'Something went wrong.');
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
    }
  }

  /// Extracts a human-readable message from a typical JSON error body:
  /// `{"message": "..."}`, `{"error": "..."}`, `{"detail": "..."}` or
  /// `{"error": {"message": "..."}}`. Returns `null` when there is none.
  static String? _serverMessage(dynamic data) {
    if (data is! Map) return null;
    for (final key in const ['message', 'error', 'detail']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final nested = data['error'];
    if (nested is Map) {
      final value = nested['message'];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }
}
