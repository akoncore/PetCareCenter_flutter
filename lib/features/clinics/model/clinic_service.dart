/// `ServiceSerializer` from apps/booking/serializers.py.
class ClinicService {
  const ClinicService({
    required this.id,
    required this.clinicId,
    required this.name,
    this.description = '',
    this.durationMinutes = 30,
    this.price = 0,
    this.isActive = true,
  });

  final int id;
  final int clinicId;
  final String name;
  final String description;
  final int durationMinutes;
  final double price;
  final bool isActive;

  factory ClinicService.fromJson(Map<String, dynamic> json) => ClinicService(
        id: (json['id'] as num).toInt(),
        clinicId: (json['clinic'] as num).toInt(),
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 30,
        price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'clinic': clinicId,
        'name': name,
        'description': description,
        'duration_minutes': durationMinutes,
        'price': price.toStringAsFixed(2),
        'is_active': isActive,
      };
}
