import 'package:dio/dio.dart';

import '../core/secure_storage/secrets_store.dart';

/// Thrown when the priority-notify server returns a non-2xx response (an
/// invalid token or malformed request).
class PriorityNotifyException implements Exception {
  final String message;

  PriorityNotifyException(this.message);

  @override
  String toString() => 'PriorityNotifyException: $message';
}

/// Dio-based client for the self-hosted priority-notify notification server
/// at https://notifications.osmosis.page. The API token is a per-user token
/// the user generates themselves via the priority-notify web UI and pastes
/// into [SecretsStore] — this app never creates or manages that token.
class PriorityNotifyClient {
  static const String baseUrl = 'https://notifications.osmosis.page/api';
  static const String notificationsPath = '/notifications/';

  final Dio _dio;
  final SecretsStore _secretsStore;

  PriorityNotifyClient({Dio? dio, SecretsStore? secretsStore})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: baseUrl)),
        _secretsStore = secretsStore ?? SecretsStore();

  /// Sends a notification. If no API token is configured yet, this is a
  /// silent no-op — the UI is responsible for not allowing "Important" to
  /// be set without a token configured; this is just a defensive fallback.
  Future<void> sendNotification({
    required String title,
    String? message,
    String priority = 'high',
    String source = 'swipemail',
  }) async {
    final token = await _secretsStore.readNotifyApiToken();
    if (token == null || token.isEmpty) {
      return;
    }

    final body = <String, dynamic>{
      'title': title,
      'priority': priority,
      'message': ?message,
      'source': source,
    };

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        notificationsPath,
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        throw PriorityNotifyException(
          'priority-notify request failed with status '
          '${response.statusCode}: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw PriorityNotifyException('priority-notify request failed: ${e.message}');
    }
  }
}
