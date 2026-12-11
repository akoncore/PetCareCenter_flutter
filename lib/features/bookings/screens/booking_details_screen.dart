import 'package:flutter/material.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../transport/screens/request_transport_screen.dart';
import '../model/booking.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key, required this.booking});

  final Booking booking;

  Future<void> _openTransport(BuildContext context) async {
    if (!booking.hasTransport) {
      final submitted = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => RequestTransportScreen(booking: booking),
        ),
      );
      if (!context.mounted || submitted != true) return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final endsAt = booking.endsAt;
    final payment = switch (booking.paymentStatus) {
      'pending_on_site' => 'Pending on-site payment',
      'paid_on_site' => 'Paid on-site',
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(status: booking.status),
              ),
              InfoRow(icon: Icons.pets, label: 'Pet', value: booking.petName),
              InfoRow(
                icon: Icons.medical_services_outlined,
                label: 'Service',
                value: booking.serviceName,
              ),
              InfoRow(
                icon: Icons.schedule,
                label: 'Appointment time',
                value: formatDateTime(booking.startsAt),
              ),
              if (endsAt != null)
                InfoRow(
                  icon: Icons.event_available_outlined,
                  label: 'Ends at',
                  value: formatDateTime(endsAt),
                ),
              InfoRow(
                icon: Icons.local_hospital_outlined,
                label: 'Clinic',
                value: booking.clinicName,
              ),
              InfoRow(
                icon: Icons.place_outlined,
                label: 'Clinic address',
                value: booking.clinicAddress,
              ),
              if (payment != null)
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Payment',
                  value: payment,
                ),
              if (booking.canRequestTransport || booking.hasTransport) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openTransport(context),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: Text(
                    booking.hasTransport
                        ? 'View transport'
                        : 'Request transport',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
