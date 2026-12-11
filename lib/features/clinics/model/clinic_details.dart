import 'clinic.dart';
import 'clinic_service.dart';

/// Composition of two backend resources: `/clinics/{id}/` + `/services/`.
class ClinicDetails {
  const ClinicDetails({required this.clinic, required this.services, this.fromCache = false});

  final Clinic clinic;
  final List<ClinicService> services;
  final bool fromCache;
}

/// Result that may come from the offline file cache.
class CatalogueResult<T> {
  const CatalogueResult(this.data, {this.fromCache = false, this.savedAt});

  final T data;
  final bool fromCache;
  final DateTime? savedAt;
}

/// One entry of `GET /clinics/{id}/slots/`.
class TimeSlot {
  const TimeSlot({required this.startsAt, required this.available});

  /// Raw ISO-8601 string with the clinic's UTC offset, sent back unchanged when booking.
  final String startsAt;
  final bool available;

  /// "HH:mm" in clinic local time.
  String get label => startsAt.length >= 16 ? startsAt.substring(11, 16) : startsAt;

  factory TimeSlot.fromJson(Map<String, dynamic> json) => TimeSlot(
        startsAt: json['starts_at'] as String,
        available: json['available'] as bool? ?? false,
      );
}
