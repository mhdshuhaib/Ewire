import 'dart:io';
import 'package:dio/dio.dart';

/// Unified failure types across the application.
abstract class Failure {
  final String message;
  const Failure({required this.message});

  @override
  String toString() => 'Failure(message: $message)';
}

/// Network/API related failures.
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({required super.message, this.statusCode});
}

/// No internet connection.
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection.'});
}

/// Local storage read/write failures.
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Local storage operation failed.'});
}

/// Unexpected failures.
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'An unexpected error occurred.'});
}

/// Maps a [DioException] to a typed [Failure].
Failure dioExceptionToFailure(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const NetworkFailure(message: 'Connection timed out.');
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data?['message'] as String? ?? 'Server error occurred.';
      return ServerFailure(message: message, statusCode: statusCode);
    default:
      if (e.error is SocketException) {
        return const NetworkFailure();
      }
      return UnknownFailure(message: e.message ?? 'Unknown error.');
  }
}
