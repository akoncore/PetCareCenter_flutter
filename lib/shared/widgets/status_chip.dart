import 'package:flutter/material.dart';

import '../../features/bookings/model/booking.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (status) {
      BookingStatus.booked => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.event),
      BookingStatus.completed =>
        (scheme.secondaryContainer, scheme.onSecondaryContainer, Icons.check_circle),
      BookingStatus.cancelled => (scheme.errorContainer, scheme.onErrorContainer, Icons.cancel),
      BookingStatus.unknown =>
        (scheme.surfaceContainerHighest, scheme.onSurfaceVariant, Icons.help_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 4),
        Text(status.label, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
