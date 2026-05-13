import '../../core/api_client.dart';
import '../../core/app_constants.dart';
import '../models/models.dart';

class TicketRepository {
  const TicketRepository(this._apiClient);

  final ApiClient _apiClient;

  List<dynamic> _asList(Map<String, dynamic> response) {
    final dynamic data = response['data'];
    if (data is List) {
      return data;
    }
    return <dynamic>[];
  }

  Future<List<Ticket>> getTickets(TicketFilter filter) async {
    final response = await _apiClient.get(
      MicroService.ticket,
      AppConstants.ticketsEndpoint,
      query: {
        if (filter.query.isNotEmpty) 'q': filter.query,
        if (filter.status != null) 'status': filter.status!,
        if (filter.priority != null) 'priority': filter.priority!,
      },
    );
    final data = _asList(response);
    return data.whereType<Map<String, dynamic>>().map(Ticket.fromJson).toList();
  }

  Future<Ticket> createTicket({
    required String title,
    required String description,
    required String priority,
    required String userId,
  }) async {
    final response = await _apiClient.post(
      MicroService.ticket,
      AppConstants.ticketsEndpoint,
      body: {
        'title': title,
        'description': description,
        'priority': priority,
        'user_id': userId, // Often backends expect this
      },
    );
    final data = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;
    return Ticket.fromJson(data);
  }

  Future<Ticket> updateTicketStatus({
    required String ticketId,
    required String status,
  }) async {
    final response = await _apiClient.patch(
      MicroService.ticket,
      '${AppConstants.ticketsEndpoint}/$ticketId',
      query: {'status': status},
    );
    final data = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response;
    return Ticket.fromJson(data);
  }
}
