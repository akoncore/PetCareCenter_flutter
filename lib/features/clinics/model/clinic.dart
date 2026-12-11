/// `ClinicSerializer` from apps/clinics/serializers.py.
class Clinic {
  const Clinic({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.email = '',
    this.phone = '',
    this.country = '',
    this.description = '',
    this.timezone = 'Asia/Almaty',
    this.openingHours = const {},
    this.isActive = true,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String country;
  final String description;
  final String timezone;

  /// `{"mon": [["09:00", "18:00"]], ...}`
  final Map<String, List<List<String>>> openingHours;
  final bool isActive;

  static const weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  String get fullAddress => [address, city, country].where((s) => s.isNotEmpty).join(', ');

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        city.toLowerCase().contains(q) ||
        address.toLowerCase().contains(q);
  }

  factory Clinic.fromJson(Map<String, dynamic> json) {
    final hours = <String, List<List<String>>>{};
    final raw = json['opening_hours'];
    if (raw is Map) {
      raw.forEach((day, windows) {
        if (windows is List) {
          hours[day.toString()] = windows
              .whereType<List>()
              .map((w) => w.map((t) => t.toString()).toList())
              .toList();
        }
      });
    }
    return Clinic(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',
      description: json['description'] as String? ?? '',
      timezone: json['timezone'] as String? ?? 'Asia/Almaty',
      openingHours: hours,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'country': country,
        'description': description,
        'timezone': timezone,
        'opening_hours': openingHours,
        'is_active': isActive,
      };
}
