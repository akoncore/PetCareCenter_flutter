import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/formatters.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/widgets/responsive.dart';
import '../../../shared/widgets/state_views.dart';
import '../../bookings/model/booking.dart';
import '../../bookings/screens/create_booking_screen.dart';
import '../model/clinic.dart';
import '../model/clinic_details.dart';
import '../repository/clinics_repository.dart';
import '../view_model/clinic_details_view_model.dart';

class ClinicDetailsScreen extends StatelessWidget {
  const ClinicDetailsScreen({super.key, required this.clinicId, this.initialName});

  final int clinicId;
  final String? initialName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => ClinicDetailsViewModel(c.read<ClinicsRepository>(), clinicId)..load(),
      child: Builder(builder: (context) {
        final vm = context.watch<ClinicDetailsViewModel>();
        return Scaffold(
          key: const Key('clinic_details_screen'),
          appBar: AppBar(title: Text(vm.details?.clinic.name ?? initialName ?? 'Clinic')),
          body: StatusSwitcher(
            status: vm.status,
            error: vm.error,
            onRetry: vm.load,
            empty: const SizedBox(),
            builder: (context) => _Body(details: vm.details!),
          ),
        );
      }),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.details});

  final ClinicDetails details;

  Future<void> _book(BuildContext context, {int? serviceId}) async {
    final booking = await Navigator.of(context).push<Booking>(MaterialPageRoute(
        builder: (_) =>
            CreateBookingScreen(clinicId: details.clinic.id, serviceId: serviceId)));
    if (booking != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Booked ${booking.serviceName} for ${formatDateTime(booking.startsAt)}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final clinic = details.clinic;
    final info = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (clinic.description.isNotEmpty) ...[
            Text(clinic.description),
            const SizedBox(height: 8),
          ],
          InfoRow(icon: Icons.place, label: 'Address', value: clinic.fullAddress),
          InfoRow(icon: Icons.phone, label: 'Phone', value: clinic.phone),
          InfoRow(icon: Icons.email, label: 'Email', value: clinic.email),
          InfoRow(icon: Icons.schedule, label: 'Opening hours', value: _hours(clinic)),
        ]),
      ),
    );
    final services = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Services', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (details.services.isEmpty)
        const Card(child: ListTile(title: Text('This clinic has no services yet.')))
      else
        for (final s in details.services)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              key: Key('service_${s.id}'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: Theme.of(context).textTheme.titleSmall),
                      Text('${s.durationMinutes} min • ${formatPrice(s.price)}'),
                    ]),
                    OutlinedButton(
                      key: Key('book_service_${s.id}'),
                      onPressed: () => _book(context, serviceId: s.id),
                      child: const Text('Book'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      const SizedBox(height: 8),
      FilledButton.icon(
        key: const Key('book_clinic'),
        onPressed: details.services.isEmpty ? null : () => _book(context),
        icon: const Icon(Icons.event_available),
        label: const Text('Book appointment'),
      ),
    ]);

    return Column(children: [
      if (details.fromCache) const OfflineBanner(),
      Expanded(
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth >= kWideBreakpoint) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: info),
                const SizedBox(width: 16),
                Expanded(child: services),
              ]),
            );
          }
          return ListView(
              padding: const EdgeInsets.all(16),
              children: [info, const SizedBox(height: 16), services]);
        }),
      ),
    ]);
  }

  static String _hours(Clinic clinic) {
    if (clinic.openingHours.isEmpty) return 'Open 24/7';
    final lines = <String>[];
    for (final day in Clinic.weekdays) {
      final windows = clinic.openingHours[day];
      if (windows == null || windows.isEmpty) continue;
      lines.add('${capitalize(day)}: ${windows.map((w) => w.join('–')).join(', ')}');
    }
    return lines.join('\n');
  }
}
