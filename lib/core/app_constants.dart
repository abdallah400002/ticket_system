class AppConstants {
  const AppConstants._();
  static const String _host = '10.0.2.2';

  static const String ticketServiceBaseUrl = 'http://$_host:8000';
  static const String supportServiceBaseUrl = 'http://$_host:8001';
  static const String notificationServiceBaseUrl = 'http://$_host:8003';
  static const String reportServiceBaseUrl = 'http://$_host:8004';

  static const String ticketsEndpoint = '/tickets';
  static const String assignEndpoint = '/assign';
  static const String replyEndpoint = '/reply';
  static const String resolveTicketEndpoint = '/resolve';
  static const String assignmentsEndpoint = '/assignments';
  static const String responsesEndpoint = '/responses';
  static const String statisticsEndpoint = '/statistics';
  static const String reportsEndpoint = '/reports';
  static const String healthEndpoint = '/health';
  static const String notificationLogsEndpoint = '/logs';

  static const String roleCustomer = 'customer';
  static const String roleAgent = 'agent';
  static const String roleAdmin = 'admin';

  static const Map<String, String> statusLabels = {
    'open': 'Open',
    'in_progress': 'In Progress',
    'resolved': 'Resolved',
    'closed': 'Closed',
  };

  static const Map<String, String> priorityLabels = {
    'low': 'Low',
    'medium': 'Medium',
    'high': 'High',
    'urgent': 'Urgent',
  };
}
