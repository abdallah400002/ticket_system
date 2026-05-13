import '../../core/api_client.dart';
import '../../core/app_constants.dart';
import '../models/models.dart';

class NotificationRepository {
  const NotificationRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<NotificationLog?> _tryFetchLogs(
    String endpoint, {
    int? limit,
  }) async {
    try {
      final response = await _apiClient.get(
        MicroService.notification,
        endpoint,
        query: limit != null ? {'limit': limit.toString()} : null,
      );
      final parsed = NotificationLog.fromJson(response);
      if (parsed.lastLines.isNotEmpty || parsed.logCount > 0) {
        return parsed;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> isServiceHealthy() async {
    try {
      final response = await _apiClient.get(
        MicroService.notification,
        AppConstants.healthEndpoint,
      );
      final status = response['status']?.toString().toLowerCase();
      return status == 'healthy' || status == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<NotificationLog> fetchNotificationLogs({int limit = 100}) async {
    final endpoints = <String>[
      AppConstants.notificationLogsEndpoint,
      '/notification-logs',
      '/system-logs',
      '/notifications/logs',
      '/api/logs',
    ];

    for (final endpoint in endpoints) {
      final withLimit = await _tryFetchLogs(endpoint, limit: limit);
      if (withLimit != null) return withLimit;
    }

    for (final endpoint in endpoints) {
      final withoutLimit = await _tryFetchLogs(endpoint);
      if (withoutLimit != null) return withoutLimit;
    }

    return const NotificationLog(lastLines: [], logCount: 0);
  }

  Future<List<AppNotification>> getNotifications() async {
    final healthy = await isServiceHealthy();
    return [
      AppNotification(
        id: 'notification-health',
        type: healthy ? 'info' : 'warning',
        message: healthy
            ? 'Notification service is running'
            : 'Notification service is unavailable',
        read: false,
      ),
    ];
  }
}
