import '../../core/api_client.dart';
import '../../core/app_constants.dart';
import '../models/models.dart';

class SupportRepository {
  const SupportRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Ticket>> getQueue() async {
    final response = await _apiClient.get(MicroService.ticket, AppConstants.ticketsEndpoint);
    final data = (response['data'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();
    final queue = data
        .where(
          (ticket) =>
              ticket['status']?.toString() != 'closed' &&
              (ticket['assignedAgentId'] == null || ticket['assignedAgentId'].toString().isEmpty),
        )
        .toList();
    return queue.map(Ticket.fromJson).toList();
  }

  Future<void> assignTicket({
    required String ticketId,
    required String agentId,
  }) async {
    await _apiClient.post(
      MicroService.support,
      AppConstants.assignEndpoint,
      body: {
        'ticket_id': int.tryParse(ticketId) ?? ticketId,
        'agent_id': int.tryParse(agentId) ?? agentId,
      },
    );
  }

  Future<void> addReply({
    required String ticketId,
    required String agentId,
    required String message,
  }) async {
    await _apiClient.post(
      MicroService.support,
      AppConstants.replyEndpoint,
      body: {
        'ticket_id': int.tryParse(ticketId) ?? ticketId,
        'agent_id': int.tryParse(agentId) ?? agentId,
        'message': message,
      },
    );
  }

  Future<void> resolveTicket(String ticketId) async {
    await _apiClient.patch(
      MicroService.support,
      '${AppConstants.resolveTicketEndpoint}/$ticketId',
    );
  }

  Future<List<Map<String, dynamic>>> getAssignments() async {
    final response = await _apiClient.get(MicroService.support, AppConstants.assignmentsEndpoint);
    final data = response['data'] as List<dynamic>? ?? <dynamic>[];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getResponses() async {
    final response = await _apiClient.get(MicroService.support, AppConstants.responsesEndpoint);
    final data = response['data'] as List<dynamic>? ?? <dynamic>[];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Agent>> getAgents() async {
    final assignments = await getAssignments();
    final counts = <String, int>{};
    for (final assignment in assignments) {
      final agentId = assignment['agent_id']?.toString();
      if (agentId == null || agentId.isEmpty) {
        continue;
      }
      counts.update(agentId, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts.entries
        .map(
          (entry) => Agent(
            id: entry.key,
            name: 'Agent ${entry.key}',
            activeTickets: entry.value,
          ),
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
