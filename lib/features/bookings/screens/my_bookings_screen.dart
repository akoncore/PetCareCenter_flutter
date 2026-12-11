import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../transport/screens/request_transport_screen.dart';
import '../model/booking.dart';
import '../view_model/bookings_view_model.dart';
import 'booking_details_screen.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key, this.onFindClinic, this.onOpenTransport});

  final VoidCallback? onFindClinic;
  final VoidCallback? onOpenTransport;

  Future<void> _openBookingRoute(BuildContext context, Booking booking, Widget screen) async {
    final vm = context.read<BookingsViewModel>();
    final openTransport = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (!context.mounted || openTransport != true) return;
    if (!booking.hasTransport) {
      vm.replaceWhere((item) => item.id == booking.id, (item) => item.copyWith(hasTransport: true));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transport request sent')),
      );
    }
    onOpenTransport?.call();
  }

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final vm = context.read<BookingsViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel appointment?',
      message:
          '${booking.serviceName} for ${booking.petName} on ${formatDateTime(booking.startsAt)} '
          'will be cancelled.',
      confirmLabel: 'Cancel appointment',
      cancelLabel: 'Keep',
    );
    if (!confirmed) return;
    final error = await vm.cancel(booking.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error == null ? 'Appointment cancelled' : error.message)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookingsViewModel>();
    final filters = <(String, BookingStatus?)>[
      ('All', null),
      ('Booked', BookingStatus.booked),
      ('Completed', BookingStatus.completed),
      ('Cancelled', BookingStatus.cancelled),
    ];
    final filtered = vm.statusFilter != null || vm.search.trim().isNotEmpty;
    return Scaffold(
      key: const Key('bookings_screen'),
      appBar: AppBar(title: const Text('My bookings')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            key: const Key('booking_search'),
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Search by pet name'),
            onChanged: vm.setSearch,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(children: [
            for (final f in filters)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: Key('filter_${f.$1.toLowerCase()}'),
                  label: Text(f.$1),
                  selected: vm.statusFilter == f.$2,
                  onSelected: (_) => vm.setStatusFilter(f.$2),
                ),
              ),
          ]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => vm.load(silent: true),
            child: StatusSwitcher(
              status: vm.status,
              error: vm.error,
              onRetry: vm.load,
              empty: filtered
                  ? const EmptyView(
                      icon: Icons.search_off, title: 'No bookings match your filters')
                  : EmptyView(
                      icon: Icons.event_note,
                      title: 'No bookings yet',
                      message: 'Choose a clinic to book your first visit.',
                      action: onFindClinic == null
                          ? null
                          : FilledButton(
                              onPressed: onFindClinic, child: const Text('Find a clinic')),
                    ),
              builder: (context) => NotificationListener<ScrollNotification>(
                onNotification: (n) => onScrollNearEnd(n, vm.loadMore),
                child: AdaptiveListView(
                  itemCount: vm.items.length,
                  itemBuilder: (context, i) {
                    final b = vm.items[i];
                    return _BookingCard(
                      booking: b,
                      isCancelling: vm.cancellingIds.contains(b.id),
                      onCancel: () => _cancel(context, b),
                      onDetails: () => _openBookingRoute(context, b, BookingDetailsScreen(booking: b)),
                      onTransport: b.hasTransport ? onOpenTransport : () => _openBookingRoute(context, b, RequestTransportScreen(booking: b)),
                    );
                  },
                  footer: LoadMoreFooter(
                    isLoading: vm.isLoadingMore,
                    hasMore: vm.hasMore,
                    hasError: vm.loadMoreError != null,
                    onLoadMore: vm.loadMore,
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.isCancelling, required this.onCancel, required this.onDetails, this.onTransport});

  final Booking booking;
  final bool isCancelling;
  final VoidCallback onCancel;
  final VoidCallback onDetails;
  final VoidCallback? onTransport;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: Key('booking_${booking.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(booking.serviceName, style: text.titleMedium),
              StatusChip(status: booking.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${booking.petName} • ${booking.clinicName}'),
          Text(formatDateTime(booking.startsAt), style: text.bodySmall),
          TextButton(
            onPressed: onDetails,
            child: const Text('Booking details'),
          ),
          if (booking.canRequestTransport || booking.hasTransport)
            TextButton.icon(
              onPressed: isCancelling ? null : onTransport,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(booking.hasTransport ? 'View transport' : 'Request transport'),
            ),
          if (booking.canCancel)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('cancel_booking_${booking.id}'),
                onPressed: isCancelling ? null : onCancel,
                icon: isCancelling
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.cancel_outlined),
                label: const Text('Cancel'),
              ),
            ),
        ]),
      ),
    );
  }
}
