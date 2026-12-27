import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/paged_list_view_model.dart';
import '../../../core/state/view_status.dart';
import '../../bookings/repository/bookings_repository.dart';
import '../../bookings/view_model/bookings_view_model.dart';
import '../../profile/screens/profile_screen.dart';
import '../../transport/repository/transport_repository.dart';
import '../../transport/view_model/transport_view_model.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key, required this.driver});

  final bool driver;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: driver ? 2 : 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(driver ? 'Driver' : 'Clinic staff'),
          bottom: TabBar(
            tabs: [
              if (!driver) const Tab(text: 'Appointments'),
              const Tab(text: 'Transport'),
              const Tab(text: 'Profile'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            if (!driver)
              ChangeNotifierProvider(
                create: (c) => BookingsViewModel(c.read<BookingsRepository>())..load(),
                child: Consumer<BookingsViewModel>(
                  builder: (_, vm, _) {
                    return _list(
                      vm,
                      (booking) => ListTile(
                        title: Text('${booking.petName} · ${booking.serviceName}'),
                        subtitle: Text('${booking.clinicName}\n${booking.startsAt.toLocal()}'),
                        trailing: Text(booking.status.label),
                      ),
                    );
                  },
                ),
              ),
            ChangeNotifierProvider(
              create: (c) => TransportViewModel(c.read<TransportRepository>())..load(),
              child: Consumer<TransportViewModel>(
                builder: (_, vm, _) {
                  return _list(
                    vm,
                    (trip) => ExpansionTile(
                      title: Text('#${trip.id} · ${trip.petName}'),
                      subtitle: Text(trip.statusLabel),
                      children: [
                        if (trip.startsAt != null)
                          ListTile(title: Text(trip.startsAt!.toLocal().toString())),
                        ListTile(title: const Text('Pickup'), subtitle: Text(trip.pickupAddress)),
                        ListTile(title: const Text('Clinic'), subtitle: Text(trip.clinicAddress)),
                        ListTile(title: const Text('Return'), subtitle: Text(trip.returnAddress)),
                        ListTile(
                          title: Text(trip.contactPhone),
                          subtitle: Text(trip.handlingNotes),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const ProfileScreen(),
          ],
        ),
      ),
    );
  }

  Widget _list<T>(PagedListViewModel<T> vm, Widget Function(T) tile) {
    return RefreshIndicator(
      onRefresh: () => vm.load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (vm.status == ViewStatus.loading) const LinearProgressIndicator(),
          if (vm.status == ViewStatus.empty) const ListTile(title: Text('No records yet')),
          if (vm.error != null)
            ListTile(
              title: Text(vm.error!.message),
              trailing: const Icon(Icons.refresh),
              onTap: () => vm.load(),
            ),
          ...vm.items.map(tile),
          if (vm.loadMoreError != null) ListTile(title: Text(vm.loadMoreError!.message)),
          if (vm.hasMore)
            TextButton(
              onPressed: vm.isLoadingMore ? null : vm.loadMore,
              child: const Text('Load more'),
            ),
        ],
      ),
    );
  }
}
