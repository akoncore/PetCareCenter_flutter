/// Backend appointment status (apps/booking/statuses.py).
enum BookingStatus {
  booked,
  cancelled,
  completed,
  unknown;

  static BookingStatus parse(String? value) => BookingStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => BookingStatus.unknown,
  );

  String get label => switch (this) {
    BookingStatus.booked => 'Booked',
    BookingStatus.cancelled => 'Cancelled',
    BookingStatus.completed => 'Completed',
    BookingStatus.unknown => 'Unknown',
  };
}

/// `AppointmentResponseSerializer` — the backend calls bookings "appointments".
class Booking {
  const Booking({
    required this.id,
    required this.clinicId,
    required this.petId,
    required this.serviceId,
    required this.startsAt,
    required this.status,
    this.endsAt,
    this.petName = '',
    this.serviceName = '',
    this.clinicName = '',
    this.clinicAddress = '',
    this.paymentStatus,
    this.hasTransport = false,
  });

  final int id;
  final int clinicId;
  final String petId;
  final int serviceId;
  final DateTime startsAt;
  final DateTime? endsAt;
  final BookingStatus status;
  final String petName;
  final String serviceName;
  final String clinicName;
  final String clinicAddress;
  final String? paymentStatus;
  final bool hasTransport;

  bool get canRequestTransport =>
      status == BookingStatus.booked && !hasTransport;

  bool get canCancel => status == BookingStatus.booked;

  Booking copyWith({BookingStatus? status, bool? hasTransport}) => Booking(
    id: id,
    clinicId: clinicId,
    petId: petId,
    serviceId: serviceId,
    startsAt: startsAt,
    endsAt: endsAt,
    status: status ?? this.status,
    petName: petName,
    serviceName: serviceName,
    clinicName: clinicName,
    clinicAddress: clinicAddress,
    paymentStatus: paymentStatus,
    hasTransport: hasTransport ?? this.hasTransport,
  );

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: (json['id'] as num).toInt(),
    clinicId: (json['clinic'] as num).toInt(),
    petId: json['pet'].toString(),
    serviceId: (json['service'] as num).toInt(),
    startsAt: DateTime.parse(json['starts_at'] as String).toLocal(),
    endsAt: json['ends_at'] == null
        ? null
        : DateTime.parse(json['ends_at'] as String).toLocal(),
    status: BookingStatus.parse(json['status'] as String?),
    petName: json['pet_name'] as String? ?? '',
    serviceName: json['service_name'] as String? ?? '',
    clinicName: json['clinic_name'] as String? ?? '',
    clinicAddress: json['clinic_address'] as String? ?? '',
    paymentStatus: json['payment_status'] as String?,
    hasTransport: json['transport'] != null,
  );
}

/// Body of `POST /appointments/`.
class BookingDraft {
  const BookingDraft({
    required this.clinicId,
    required this.petId,
    required this.serviceId,
    required this.startsAt,
    this.transport,
  });
  final Map<String, dynamic>? transport;

  final int clinicId;
  final String petId;
  final int serviceId;

  /// ISO-8601 string exactly as returned by the slots endpoint.
  final String startsAt;

  Map<String, dynamic> toJson() => {
    if (transport != null) 'transport': transport,
    'clinic': clinicId,
    'pet': petId,
    'service': serviceId,
    'starts_at': startsAt,
  };
}
