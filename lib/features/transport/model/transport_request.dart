class TransportRequest {
  const TransportRequest({
    required this.id,
    required this.appointmentId,
    required this.pickupAddress,
    required this.returnAddress,
    required this.contactPhone,
    required this.status,
    this.clinicAddress = '',
    this.handlingNotes = '',
    this.rejectionReason = '',
    this.petName = '',
    this.driver,
    this.startsAt,
  });

  final int id;
  final int appointmentId;
  final String pickupAddress;
  final String returnAddress;
  final String contactPhone;
  final String clinicAddress;
  final String status;
  final String handlingNotes;
  final String rejectionReason;
  final String petName;
  final Map<String, dynamic>? driver;
  final DateTime? startsAt;

  String get statusLabel => switch (status) {
    'requested' => driver == null ? 'Requested' : 'Ожидаем ответа водителя',
    'confirmed' => 'Confirmed',
    'picked_up' => 'Picked up',
    'at_clinic' => 'At clinic',
    'returned' => 'Returned',
    'rejected' => 'Rejected',
    _ => 'Unknown',
  };

  factory TransportRequest.fromJson(Map<String, dynamic> json) =>
      TransportRequest(
        id: (json['id'] as num).toInt(),
        appointmentId: (json['appointment'] as num).toInt(),
        pickupAddress: json['pickup_address'] as String,
        returnAddress: json['return_address'] as String? ?? '',
        contactPhone: json['contact_phone'] as String? ?? '',
        clinicAddress: json['clinic_address'] as String? ?? '',
        status: json['status'] as String,
        handlingNotes: json['handling_notes'] as String? ?? '',
        rejectionReason: json['rejection_reason'] as String? ?? '',
        driver: json['driver'] as Map<String, dynamic>?,
        petName: json['pet_name'] as String? ?? '',
        startsAt: DateTime.tryParse(json['starts_at'] as String? ?? '')
            ?.toLocal(),
      );
}

class TransportDraft {
  const TransportDraft({
    required this.appointmentId,
    required this.pickupAddress,
    this.details = const {},
  });
  final Map<String, dynamic> details;

  final int appointmentId;
  final String pickupAddress;

  Map<String, dynamic> toJson() => {
    ...details,
    'appointment': appointmentId,
    'pickup_address': pickupAddress,
  };
}
