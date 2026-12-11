import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_status.dart';
import '../../../shared/formatters.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../view_model/home_view_model.dart';
import 'home_screen.dart';

/// First tab of HomeScreen: pets + upcoming appointments in one view.
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.onOpenTab});

  final ValueChanged<HomeTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final user = context.select<AuthViewModel, String>((a) => a.user?.firstName ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('PetCare')),
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: StatusSwitcher(
          status: vm.status == ViewStatus.empty ? ViewStatus.success : vm.status,
          error: vm.error,
          onRetry: vm.load,
          empty: const SizedBox(),
          builder: (context) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              ResponsiveCenter(
                maxWidth: 900,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(user.isEmpty ? 'Welcome!' : 'Hello, $user!',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    _SummaryCard(
                      key: const Key('summary_pets'),
                      icon: Icons.pets,
                      label: 'My pets',
                      value: '${vm.petsCount}',
                      onTap: () => onOpenTab(HomeTab.pets),
                    ),
                    _SummaryCard(
                      key: const Key('summary_bookings'),
                      icon: Icons.event,
                      label: 'Upcoming visits',
                      value: '${vm.upcomingCount}',
                      onTap: () => onOpenTab(HomeTab.bookings),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Text('Next appointments', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (vm.upcoming.isEmpty)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available),
                        title: const Text('No upcoming appointments'),
                        subtitle: const Text('Find a clinic and book a visit.'),
                        onTap: () => onOpenTab(HomeTab.clinics),
                      ),
                    )
                  else
                    for (final b in vm.upcoming)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.event),
                            title: Text('${b.serviceName} • ${b.petName}'),
                            subtitle: Text('${b.clinicName}\n${formatDateTime(b.startsAt)}'),
                            isThreeLine: true,
                            trailing: StatusChip(status: b.status),
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => onOpenTab(HomeTab.clinics),
                    icon: const Icon(Icons.add),
                    label: const Text('Book a visit'),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 260),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              Text(label),
            ]),
          ),
        ),
      ),
    );
  }
}
