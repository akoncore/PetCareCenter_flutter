import 'ride_fields.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../model/transport_request.dart';
import '../view_model/transport_view_model.dart';

class TransportScreen extends StatelessWidget {
  const TransportScreen({super.key, required this.onOpenBookings});

  final VoidCallback onOpenBookings;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransportViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport requests'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => vm.load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: StatusSwitcher(
        status: vm.status,
        error: vm.error,
        onRetry: vm.load,
        empty: EmptyView(
          icon: Icons.local_shipping_outlined,
          title: 'No transport requests yet',
          message: 'Open an active booking to request pickup and return.',
          action: FilledButton(
            onPressed: onOpenBookings,
            child: const Text('Open bookings'),
          ),
        ),
        builder: (context) => RefreshIndicator(
          onRefresh: vm.load,
          child: AdaptiveListView(
            itemCount: vm.items.length,
            itemBuilder: (context, index) =>
                TransportCard(request: vm.items[index]),
            footer: LoadMoreFooter(
              isLoading: vm.isLoadingMore,
              hasMore: vm.hasMore,
              hasError: vm.loadMoreError != null,
              onLoadMore: vm.loadMore,
            ),
          ),
        ),
      ),
    );
  }
}

class TransportCard extends StatelessWidget {
  const TransportCard({super.key, required this.request});

  final TransportRequest request;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final startsAt = request.startsAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.petName.isEmpty
                  ? 'Appointment #${request.appointmentId}'
                  : request.petName,
              style: text.titleMedium,
            ),
            if (startsAt != null) Text(formatDateTime(startsAt)),
            Chip(label: Text(request.statusLabel)),
            if (request.driver != null)
              Text(driverDescription(request.driver!)),
            Text('Pickup: ${request.pickupAddress}'),
            if (request.clinicAddress.isNotEmpty)
              Text('Clinic: ${request.clinicAddress}'),
            if (request.returnAddress.isNotEmpty)
              Text('Return: ${request.returnAddress}'),
            if (request.contactPhone.isNotEmpty)
              Text('Contact: ${request.contactPhone}'),
            if (request.handlingNotes.isNotEmpty)
              Text('Handling notes: ${request.handlingNotes}'),
            if (request.rejectionReason.isNotEmpty)
              Text('Reason: ${request.rejectionReason}'),
          ],
        ),
      ),
    );
  }
}
