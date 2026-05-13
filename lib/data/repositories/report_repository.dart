import '../../core/api_client.dart';
import '../../core/app_constants.dart';
import '../models/models.dart';

class ReportRepository {
  const ReportRepository(this._apiClient);

  final ApiClient _apiClient;

  List<Map<String, dynamic>> _extractTicketList(Map<String, dynamic> response) {
    final dynamic data = response['data'] ?? response['tickets'] ?? response;
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  Future<bool> isServiceHealthy() async {
    try {
      final response = await _apiClient.get(
        MicroService.reporting,
        AppConstants.healthEndpoint,
      );
      final status = response['status']?.toString().toLowerCase();
      return status == 'healthy' || status == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<TicketStats> getStats() async {
    final response = await _apiClient.get(MicroService.reporting, AppConstants.statisticsEndpoint);
    return TicketStats.fromJson(response);
  }

  Future<ReportData> getReports() async {
    final response = await _apiClient.get(MicroService.reporting, AppConstants.reportsEndpoint);
    return ReportData.fromJson(response);
  }

  Future<List<Ticket>> getTicketsFallback() async {
    final response = await _apiClient.get(MicroService.ticket, AppConstants.ticketsEndpoint);
    final rows = _extractTicketList(response);
    return rows.map(Ticket.fromJson).toList();
  }

  TicketStats buildStatsFromTickets(List<Ticket> tickets) {
    final byStatus = <String, int>{};
    for (final ticket in tickets) {
      byStatus.update(ticket.status, (value) => value + 1, ifAbsent: () => 1);
    }

    final resolved = tickets.where((ticket) => ticket.status == 'resolved').length;
    return TicketStats(
      total: tickets.length,
      resolved: resolved,
      avgResponseHours: 0,
      byStatus: byStatus,
    );
  }

  ReportData buildReportFromTickets(List<Ticket> tickets) {
    final byPriority = <String, int>{};
    for (final ticket in tickets) {
      byPriority.update(ticket.priority, (value) => value + 1, ifAbsent: () => 1);
    }

    return ReportData(
      report: <String, dynamic>{
        'total_tickets': tickets.length,
        'resolved_tickets': tickets.where((ticket) => ticket.status == 'resolved').length,
        'tickets_by_priority': byPriority,
      },
    );
  }
}
