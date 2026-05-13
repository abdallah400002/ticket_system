import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/report_repository.dart';

sealed class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

final class ReportRequested extends ReportEvent {
  const ReportRequested();
}

sealed class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object?> get props => [];
}

final class ReportInitial extends ReportState {
  const ReportInitial();
}

final class ReportLoading extends ReportState {
  const ReportLoading();
}

final class ReportLoaded extends ReportState {
  const ReportLoaded({
    required this.stats,
    required this.reportData,
    this.isHealthy = true,
    this.errorMessage,
  });

  final TicketStats stats;
  final ReportData reportData;
  final bool isHealthy;
  final String? errorMessage;

  @override
  List<Object?> get props => [stats, reportData, isHealthy, errorMessage];
}

final class ReportError extends ReportState {
  const ReportError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  ReportBloc(this._repository) : super(const ReportInitial()) {
    on<ReportRequested>(_onReportRequested);
  }

  final ReportRepository _repository;

  Future<void> _onReportRequested(ReportRequested event, Emitter<ReportState> emit) async {
    emit(const ReportLoading());
    try {
      // 1. Check health but don't stop if it's unhealthy
      final healthy = await _repository.isServiceHealthy();
      
      // 2. Try to fetch stats
      TicketStats stats;
      try {
        stats = await _repository.getStats();
      } catch (e) {
        stats = const TicketStats(total: 0, resolved: 0, avgResponseHours: 0, byStatus: {});
      }

      // 3. Try to fetch detailed reports
      ReportData report;
      try {
        report = await _repository.getReports();
      } catch (e) {
        report = const ReportData(report: {});
      }

      // 4. If everything is empty, try direct ticket fallback.
      if (stats.total == 0 && report.report.isEmpty) {
        try {
          final tickets = await _repository.getTicketsFallback();
          if (tickets.isNotEmpty) {
            stats = _repository.buildStatsFromTickets(tickets);
            report = _repository.buildReportFromTickets(tickets);
          }
        } catch (_) {
          // Keep original empty values and show guidance below.
        }
      }

      // 5. If still empty but health is ok, likely reporting->ticket integration issue.
      String? infoMessage;
      if (healthy && stats.total == 0 && report.report.isEmpty) {
        infoMessage =
            'Reporting service is online but returned no ticket data. Check reporting-to-ticket service connectivity.';
      }

      emit(ReportLoaded(
        stats: stats,
        reportData: report,
        isHealthy: healthy,
        errorMessage: infoMessage,
      ));
    } catch (error) {
      emit(ReportError(error.toString()));
    }
  }
}
