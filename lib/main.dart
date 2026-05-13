import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/api_client.dart';
import 'core/app_theme.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/repositories/support_repository.dart';
import 'data/repositories/ticket_repository.dart';
import 'presentation/blocs/auth_bloc.dart';
import 'presentation/blocs/notification_bloc.dart';
import 'presentation/blocs/report_bloc.dart';
import 'presentation/blocs/support_bloc.dart';
import 'presentation/blocs/ticket_bloc.dart';
import 'presentation/screens/auth_screens.dart';

void main() {
  final apiClient = ApiClient();
  runApp(AppRoot(apiClient: apiClient));
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TicketRepository>(create: (_) => TicketRepository(apiClient)),
        RepositoryProvider<SupportRepository>(create: (_) => SupportRepository(apiClient)),
        RepositoryProvider<ReportRepository>(create: (_) => ReportRepository(apiClient)),
        RepositoryProvider<NotificationRepository>(
          create: (_) => NotificationRepository(apiClient),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(create: (_) => AuthBloc()..add(const AuthStarted())),
          BlocProvider<TicketBloc>(
            create: (context) => TicketBloc(context.read<TicketRepository>()),
          ),
          BlocProvider<SupportBloc>(
            create: (context) => SupportBloc(context.read<SupportRepository>()),
          ),
          BlocProvider<ReportBloc>(
            create: (context) => ReportBloc(context.read<ReportRepository>()),
          ),
          BlocProvider<NotificationBloc>(
            create: (context) => NotificationBloc(context.read<NotificationRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'Ticket System',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
