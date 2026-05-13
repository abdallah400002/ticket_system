import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_constants.dart';
import '../../data/models/models.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/notification_bloc.dart';
import '../blocs/report_bloc.dart';
import '../blocs/support_bloc.dart';
import '../blocs/ticket_bloc.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final state = context.read<AuthBloc>().state;
    if (state is! Authenticated) return;

    context.read<TicketBloc>().add(const TicketsRequested());
    context.read<SupportBloc>().add(const SupportRequested());
    context.read<NotificationBloc>().add(const NotificationsRequested());
    context.read<NotificationBloc>().add(const NotificationLogsRequested());
    
    if (state.user.isAdmin) {
      context.read<ReportBloc>().add(const ReportRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    if (authState is! Authenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = authState.user;

    final List<Widget> screens = [
      TicketsScreen(user: user),
      SupportScreen(user: user),
      const ReportsScreen(),
      const NotificationsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.support_agent_outlined), label: 'Support'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.notifications_outlined), label: 'Notifications'),
        ],
      ),
    );
  }
}

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _searchController = TextEditingController();
  String? _status;
  String? _priority;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tickets'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<TicketBloc>().add(
                    TicketsRequested(
                      TicketFilter(
                        query: _searchController.text.trim(),
                        status: _status,
                        priority: _priority,
                      ),
                    ),
                  );
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Create'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<TicketBloc>().add(const TicketsRequested());
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search tickets',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        const DropdownMenuItem<String>(value: null, child: Text('Any')),
                        ...AppConstants.statusLabels.entries.map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => _status = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: [
                        const DropdownMenuItem<String>(value: null, child: Text('Any')),
                        ...AppConstants.priorityLabels.entries.map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => _priority = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<TicketBloc, TicketState>(
                  builder: (context, state) {
                    if (state is TicketLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is TicketError) {
                      return EmptyState(message: state.message, icon: Icons.error_outline);
                    }
                    final tickets = state is TicketLoaded ? state.tickets : <Ticket>[];
                    if (tickets.isEmpty) {
                      return const EmptyState(message: 'No tickets found');
                    }
                    return ListView.builder(
                      itemCount: tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        return Card(
                          child: ListTile(
                            isThreeLine: true,
                            title: Text(ticket.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(ticket.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                PriorityBadge(priority: ticket.priority),
                                const SizedBox(height: 2),
                                StatusChip(status: ticket.status),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final ticketBloc = context.read<TicketBloc>();
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: ticketBloc,
        child: CreateTicketDialog(userId: "1"),
      ),
    );
  }
}

class CreateTicketDialog extends StatefulWidget {
  const CreateTicketDialog({super.key, required this.userId});

  final String userId;

  @override
  State<CreateTicketDialog> createState() => _CreateTicketDialogState();
}

class _CreateTicketDialogState extends State<CreateTicketDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _priority = 'medium';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Ticket'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: AppConstants.priorityLabels.entries
                  .map((entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)))
                  .toList(),
              onChanged: (value) => setState(() => _priority = value ?? 'medium'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;

            final bloc = context.read<TicketBloc>();
            Navigator.pop(context); // Pop first to avoid dirty widget issues during transition
            bloc.add(
              TicketCreateRequested(
                title: title,
                description: _descriptionController.text.trim(),
                priority: _priority,
                userId: "1",
              ),
            );
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Support'),
          bottom: const TabBar(tabs: [Tab(text: 'Queue'), Tab(text: 'Agents')]),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<SupportBloc>().add(const SupportRequested());
          },
          child: BlocBuilder<SupportBloc, SupportState>(
            builder: (context, state) {
              if (state is SupportLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is SupportError) {
                return EmptyState(message: state.message, icon: Icons.error_outline);
              }
              final queue = state is SupportLoaded ? state.queue : <Ticket>[];
              final agents = state is SupportLoaded ? state.agents : <Agent>[];
              return TabBarView(
                children: [
                  queue.isEmpty
                      ? const EmptyState(message: 'No unassigned tickets')
                      : ListView.builder(
                          itemCount: queue.length,
                          itemBuilder: (context, index) {
                            final ticket = queue[index];
                            return ListTile(
                              title: Text(
                                ticket.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                ticket.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: user.isAgent || user.isAdmin
                                  ? FilledButton(
                                      onPressed: () =>
                                          _showAssignDialog(context: context, ticketId: ticket.id),
                                      child: const Text('Assign'),
                                    )
                                  : null,
                            );
                          },
                        ),
                  agents.isEmpty
                      ? const EmptyState(message: 'No agents available')
                      : ListView.builder(
                          itemCount: agents.length,
                          itemBuilder: (context, index) {
                            final agent = agents[index];
                            return ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                              title: Text(
                                agent.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text('Active tickets: ${agent.activeTickets}'),
                            );
                          },
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showAssignDialog({
    required BuildContext context,
    required String ticketId,
  }) async {
    final supportBloc = context.read<SupportBloc>();
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: supportBloc,
        child: AssignTicketDialog(ticketId: ticketId),
      ),
    );
  }
}

class AssignTicketDialog extends StatefulWidget {
  const AssignTicketDialog({super.key, required this.ticketId});
  final String ticketId;

  @override
  State<AssignTicketDialog> createState() => _AssignTicketDialogState();
}

class _AssignTicketDialogState extends State<AssignTicketDialog> {
  final _agentController = TextEditingController();

  @override
  void dispose() {
    _agentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign Ticket'),
      content: TextField(
        controller: _agentController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Agent ID',
          hintText: 'Enter agent id',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final agentId = _agentController.text.trim();
            if (agentId.isEmpty) return;

            final bloc = context.read<SupportBloc>();
            Navigator.pop(context);
            bloc.add(SupportAssignRequested(ticketId: widget.ticketId, agentId: agentId));
          },
          child: const Text('Assign'),
        ),
      ],
    );
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          BlocBuilder<ReportBloc, ReportState>(
            builder: (context, state) {
              final healthy = state is ReportLoaded ? state.isHealthy : false;
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: ServiceHealthIndicator(isHealthy: healthy, serviceName: 'Reporting'),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ReportBloc>().add(const ReportRequested());
        },
        child: BlocBuilder<ReportBloc, ReportState>(
          builder: (context, state) {
            if (state is ReportLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ReportError) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: EmptyState(message: state.message, icon: Icons.error_outline),
                ),
              );
            }
            if (state is! ReportLoaded) {
              return const EmptyState(message: 'No data available');
            }

            final stats = state.stats;
            final reportData = state.reportData;
            final infoMessage = state.errorMessage;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (infoMessage != null) ...[
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              infoMessage,
                              style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text('Statistics', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _StatCard(label: 'Total Tickets', value: stats.total.toString()),
                _StatCard(label: 'Resolved Tickets', value: stats.resolved.toString()),
                const SizedBox(height: 24),
                Text('Detailed Report', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: reportData.report.isEmpty 
                      ? const Text('No report details available.')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: reportData.report.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      e.key,
                                      style: const TextStyle(fontWeight: FontWeight.w500),
                                      maxLines: 6,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      e.value.toString(),
                                      textAlign: TextAlign.end,
                                      maxLines:10,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Alerts'),
              Tab(text: 'System Logs'),
            ],
          ),
          actions: [
            BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                final healthy = state is NotificationLoaded ? state.isHealthy : false;
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: ServiceHealthIndicator(isHealthy: healthy, serviceName: 'Notification'),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            if (state is NotificationLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is NotificationError) {
              return EmptyState(message: state.message, icon: Icons.error_outline);
            }

            final notifications = state is NotificationLoaded ? state.notifications : <AppNotification>[];
            final logs = state is NotificationLoaded ? state.logs : null;

            return TabBarView(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    context.read<NotificationBloc>().add(const NotificationsRequested());
                  },
                  child: notifications.isEmpty
                      ? const SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: EmptyState(message: 'No notifications', icon: Icons.notifications_none),
                        )
                      : ListView.separated(
                          itemCount: notifications.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: notification.read
                                    ? null
                                    : Theme.of(context).colorScheme.primaryContainer,
                                child: Icon(
                                  notification.read ? Icons.notifications_none : Icons.notifications_active,
                                  color: notification.read ? null : Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(notification.message),
                              subtitle: Text(notification.type),
                            );
                          },
                        ),
                ),
                RefreshIndicator(
                  onRefresh: () async {
                    context.read<NotificationBloc>().add(const NotificationLogsRequested());
                  },
                  child: logs == null || logs.lastLines.isEmpty
                      ? const SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: EmptyState(message: 'No system logs available', icon: Icons.list_alt),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: logs.lastLines.length,
                          itemBuilder: (context, index) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                logs.lastLines[index],
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
