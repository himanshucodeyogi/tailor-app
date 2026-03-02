import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../errors/api_exception.dart';
import '../../providers/auth_provider.dart';

/// Handles API errors, especially 401 session expiration errors
/// Returns true if the error was a 401 and session was cleared
Future<bool> handleApiError(
  BuildContext context,
  WidgetRef ref,
  Object error,
) async {
  if (error is ApiException && error.statusCode == 401) {
    // Session expired - clear tokens and redirect to login
    await ref.read(authProvider.notifier).handleSessionExpired();

    if (context.mounted) {
      // Show a message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please log in again.'),
          backgroundColor: Colors.orange,
        ),
      );

      // Redirect will happen automatically via router guards
    }
    return true;
  }
  return false;
}

/// Widget extension to easily handle errors with automatic 401 handling
extension ErrorHandlingWidget on Widget {
  Widget handleError(
    BuildContext context,
    WidgetRef ref,
    Object error,
    StackTrace stackTrace, {
    VoidCallback? onRetry,
  }) {
    // Check if it's a 401 error
    if (error is ApiException && error.statusCode == 401) {
      // Handle session expiration in the background
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handleApiError(context, ref, error);
      });
    }

    // Display error UI
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
