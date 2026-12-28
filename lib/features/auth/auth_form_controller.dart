import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;

abstract class AuthFormController extends ChangeNotifier {
  bool isLoading = false;
  String? serverError;

  Future<bool> runRequest(
    Future<void> Function() request, {
    required String unavailableMessage,
    String? unauthorizedMessage,
    String? conflictMessage,
  }) async {
    isLoading = true;
    serverError = null;
    notifyListeners();

    try {
      await request();
      return true;
    } on UnimplementedError {
      serverError = unavailableMessage;
      return false;
    } on DioException catch (error) {
      serverError = _messageFor(
        error,
        unauthorizedMessage: unauthorizedMessage,
        conflictMessage: conflictMessage,
      );
      return false;
    } on PlatformException {
      serverError = 'We could not save your session. Please try again.';
      return false;
    } on StateError {
      serverError = 'We could not save your session. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearServerError() {
    serverError = null;
  }

  String _messageFor(
    DioException error, {
    String? unauthorizedMessage,
    String? conflictMessage,
  }) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Could not connect. Check your internet connection and try again.';
    }

    switch (error.response?.statusCode) {
      case 401:
        return unauthorizedMessage ??
            'We could not verify this request. Please try again.';
      case 409:
        return conflictMessage ??
            'We could not complete that request. Please try again.';
      default:
        return 'We could not complete that request. Please try again.';
    }
  }
}
