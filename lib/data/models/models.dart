import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({required this.id, required this.name, required this.role});

  final String id;
  final String name;
  final String role;

  bool get isAgent => role == 'agent';
  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  @override
  List<Object?> get props => [id, name, role];
}

class Ticket extends Equatable {
  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.assignedAgentId,
  });

  final String id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? assignedAgentId;

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        id: json['id'].toString(),
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        status: json['status']?.toString() ?? 'open',
        priority: json['priority']?.toString() ?? 'medium',
        assignedAgentId: json['assignedAgentId']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'assignedAgentId': assignedAgentId,
      };

  @override
  List<Object?> get props => [id, title, description, status, priority, assignedAgentId];
}

class TicketComment extends Equatable {
  const TicketComment({
    required this.id,
    required this.ticketId,
    required this.authorName,
    required this.message,
    required this.isInternal,
  });

  final String id;
  final String ticketId;
  final String authorName;
  final String message;
  final bool isInternal;

  @override
  List<Object?> get props => [id, ticketId, authorName, message, isInternal];
}

class TicketFilter extends Equatable {
  const TicketFilter({this.query = '', this.status, this.priority});

  final String query;
  final String? status;
  final String? priority;

  @override
  List<Object?> get props => [query, status, priority];
}

class Agent extends Equatable {
  const Agent({required this.id, required this.name, required this.activeTickets});

  final String id;
  final String name;
  final int activeTickets;

  @override
  List<Object?> get props => [id, name, activeTickets];
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.read,
  });

  final String id;
  final String type;
  final String message;
  final bool read;

  @override
  List<Object?> get props => [id, type, message, read];
}

class NotificationLog extends Equatable {
  const NotificationLog({required this.lastLines, required this.logCount});

  final List<String> lastLines;
  final int logCount;

  factory NotificationLog.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'] ?? json;
    if (data is List) {
      final lines = data.map((e) => e.toString()).toList();
      return NotificationLog(lastLines: lines, logCount: lines.length);
    }

    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final dynamic linesRaw = map['last_lines'] ??
        map['logs'] ??
        map['lines'] ??
        map['entries'] ??
        map['messages'] ??
        <dynamic>[];

    final List<String> lines;
    if (linesRaw is List) {
      lines = linesRaw.map((e) => e.toString()).toList();
    } else if (linesRaw is String) {
      lines = linesRaw
          .split('\n')
          .map((line) => line.trimRight())
          .where((line) => line.isNotEmpty)
          .toList();
    } else {
      lines = <String>[];
    }

    return NotificationLog(
      lastLines: lines,
      logCount:
          int.tryParse(
            map['log_count']?.toString() ??
                map['count']?.toString() ??
                map['total']?.toString() ??
                lines.length.toString(),
          ) ??
          lines.length,
    );
  }

  @override
  List<Object?> get props => [lastLines, logCount];
}

class TicketStats extends Equatable {
  const TicketStats({
    required this.total,
    required this.resolved,
    required this.avgResponseHours,
    required this.byStatus,
  });

  final int total;
  final int resolved;
  final double avgResponseHours;
  final Map<String, int> byStatus;

  factory TicketStats.fromJson(Map<String, dynamic> json) {
    final data = json['statistics'] ?? json['data'] ?? json;
    final byStatusRaw = (data['byStatus'] as Map<String, dynamic>? ??
            data['by_status'] as Map<String, dynamic>? ??
            <String, dynamic>{});
    final byStatus = byStatusRaw.map(
      (key, value) => MapEntry(key, int.tryParse(value.toString()) ?? 0),
    );

    final openVsClosedRaw = (data['open_vs_closed'] as Map<String, dynamic>? ??
        <String, dynamic>{});
    final closedCount = int.tryParse(openVsClosedRaw['closed']?.toString() ?? '0') ?? 0;
    final resolvedFromStatus = (byStatus['resolved'] ?? 0) + (byStatus['closed'] ?? 0);
    final resolvedValue = int.tryParse(
          data['resolved']?.toString() ??
              data['resolved_tickets']?.toString() ??
              data['closed']?.toString() ??
              '',
        ) ??
        (resolvedFromStatus > 0 ? resolvedFromStatus : closedCount);

    return TicketStats(
      total: int.tryParse(
            data['total']?.toString() ??
                data['total_tickets']?.toString() ??
                data['count']?.toString() ??
                '0',
          ) ??
          0,
      resolved: resolvedValue,
      avgResponseHours: double.tryParse(
            data['avgResponseHours']?.toString() ?? 
            data['avg_response_hours']?.toString() ?? 
            '0',
          ) ?? 0,
      byStatus: byStatus,
    );
  }

  @override
  List<Object?> get props => [total, resolved, avgResponseHours, byStatus];
}

class ReportData extends Equatable {
  const ReportData({required this.report});

  final Map<String, dynamic> report;

  factory ReportData.fromJson(Map<String, dynamic> json) {
    final data = json['report'] ?? json['data'] ?? json;
    if (data is Map<String, dynamic>) {
      return ReportData(report: data);
    }
    return const ReportData(report: {});
  }

  @override
  List<Object?> get props => [report];
}
