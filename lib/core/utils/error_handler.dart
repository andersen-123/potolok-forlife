import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'logger.dart';

class AppError {
  final String title;
  final String message;
  final String? technicalDetails;
  final ErrorType type;
  
  const AppError({
    required this.title,
    required this.message,
    this.technicalDetails,
    this.type = ErrorType.general,
  });
}

enum ErrorType {
  general,
  network,
  database,
  validation,
  fileSystem,
  permission,
}

class ErrorHandler {
  static AppError handleError(dynamic error, StackTrace? stackTrace, {String? context}) {
    AppLogger.error('Error occurred: $error', 
      tag: context ?? 'ErrorHandler', 
      error: error, 
      stackTrace: stackTrace
    );
    
    if (error is AppError) return error;
    
    // Database errors
    if (error.toString().contains('database') || 
        error.toString().contains('SQL') ||
        error.toString().contains('sqlite')) {
      return AppError(
        title: 'Ошибка базы данных',
        message: 'Не удалось сохранить или загрузить данные. Проверьте доступ к памяти.',
        technicalDetails: error.toString(),
        type: ErrorType.database,
      );
    }
    
    // Network errors
    if (error.toString().contains('network') ||
        error.toString().contains('connection') ||
        error.toString().contains('timeout')) {
      return AppError(
        title: 'Ошибка сети',
        message: 'Проверьте подключение к интернету и попробуйте снова.',
        technicalDetails: error.toString(),
        type: ErrorType.network,
      );
    }
    
    // File system errors
    if (error.toString().contains('file') ||
        error.toString().contains('path') ||
        error.toString().contains('directory')) {
      return AppError(
        title: 'Ошибка файловой системы',
        message: 'Не удалось получить доступ к файлу. Проверьте разрешения.',
        technicalDetails: error.toString(),
        type: ErrorType.fileSystem,
      );
    }
    
    // Validation errors
    if (error.toString().contains('validation') ||
        error.toString().contains('format') ||
        error.toString().contains('required')) {
      return AppError(
        title: 'Ошибка валидации',
        message: 'Проверьте правильность введенных данных.',
        technicalDetails: error.toString(),
        type: ErrorType.validation,
      );
    }
    
    // Default error
    return AppError(
      title: 'Произошла ошибка',
      message: 'Что-то пошло не так. Попробуйте еще раз.',
      technicalDetails: error.toString(),
      type: ErrorType.general,
    );
  }
  
  static void showErrorSnackBar(BuildContext context, AppError error) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      AppLogger.warning(
        'ScaffoldMessenger not found for context. Error: ${error.title}: ${error.message}',
        tag: 'ErrorHandler',
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(error.message),
          ],
        ),
        backgroundColor: _getErrorColor(error.type),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Закрыть',
          textColor: Colors.white,
          onPressed: () {
            messenger.hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
  
  static Color _getErrorColor(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Colors.orange;
      case ErrorType.database:
        return Colors.red.shade700;
      case ErrorType.validation:
        return Colors.amber.shade700;
      case ErrorType.fileSystem:
      case ErrorType.permission:
        return Colors.purple;
      default:
        return Colors.red;
    }
  }
  
  static Future<void> showErrorDialog(BuildContext context, AppError error) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                _getErrorIcon(error.type),
                color: _getErrorColor(error.type),
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(error.title)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(error.message),
              if (error.technicalDetails != null && kDebugMode) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    error.technicalDetails!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
  
  static IconData _getErrorIcon(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.database:
        return Icons.storage;
      case ErrorType.validation:
        return Icons.error_outline;
      case ErrorType.fileSystem:
        return Icons.folder_off;
      case ErrorType.permission:
        return Icons.lock;
      default:
        return Icons.error;
    }
  }
}
