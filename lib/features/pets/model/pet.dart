/// `PetSerializer` from apps/pets/serializers.py.
class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed = '',
    this.gender = 'unknown',
    this.size = 'unknown',
    this.dateOfBirth,
    this.weightKg,
    this.color = '',
    this.microchipNumber,
    this.allergies = '',
    this.notes = '',
    this.clinicId,
  });

  final String id; // UUID
  final String name;
  final String species;
  final String breed;
  final String gender; // male | female | unknown
  final String size; // unknown | small | medium | large
  final DateTime? dateOfBirth;
  final double? weightKg;
  final String color;
  final String? microchipNumber;
  final String allergies;
  final String notes;
  final int? clinicId;

  static const genders = ['male', 'female', 'unknown'];
  static const sizes = ['unknown', 'small', 'medium', 'large'];

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        species: json['species'] as String? ?? '',
        breed: json['breed'] as String? ?? '',
        gender: json['gender'] as String? ?? 'unknown',
        size: json['size'] as String? ?? 'unknown',
        dateOfBirth: json['date_of_birth'] == null
            ? null
            : DateTime.tryParse(json['date_of_birth'] as String),
        // DRF DecimalField is serialised as a string ("4.50").
        weightKg: json['weight_kg'] == null ? null : double.tryParse(json['weight_kg'].toString()),
        color: json['color'] as String? ?? '',
        microchipNumber: json['microchip_number'] as String?,
        allergies: json['allergies'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        clinicId: (json['clinic'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        ...PetDraft.fromPet(this).toJson(),
      };
}

/// Writable fields for create (POST) and edit (PATCH).
class PetDraft {
  const PetDraft({
    required this.name,
    required this.species,
    this.breed = '',
    this.gender = 'unknown',
    this.size = 'unknown',
    this.dateOfBirth,
    this.weightKg,
    this.color = '',
    this.microchipNumber,
    this.allergies = '',
    this.notes = '',
  });

  final String name;
  final String species;
  final String breed;
  final String gender;
  final String size;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final String color;
  final String? microchipNumber;
  final String allergies;
  final String notes;

  factory PetDraft.fromPet(Pet p) => PetDraft(
        name: p.name,
        species: p.species,
        breed: p.breed,
        gender: p.gender,
        size: p.size,
        dateOfBirth: p.dateOfBirth,
        weightKg: p.weightKg,
        color: p.color,
        microchipNumber: p.microchipNumber,
        allergies: p.allergies,
        notes: p.notes,
      );

  static String? _date(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'species': species.trim(),
        'breed': breed.trim(),
        'gender': gender,
        'size': size,
        'date_of_birth': _date(dateOfBirth),
        'weight_kg': weightKg?.toStringAsFixed(2),
        'color': color.trim(),
        // microchip_number is unique + nullable: send null, never "".
        'microchip_number': (microchipNumber == null || microchipNumber!.trim().isEmpty)
            ? null
            : microchipNumber!.trim(),
        'allergies': allergies.trim(),
        'notes': notes.trim(),
      };

  Pet toPet(String id) => Pet(
        id: id,
        name: name.trim(),
        species: species.trim(),
        breed: breed.trim(),
        gender: gender,
        size: size,
        dateOfBirth: dateOfBirth,
        weightKg: weightKg,
        color: color.trim(),
        microchipNumber:
            (microchipNumber == null || microchipNumber!.trim().isEmpty) ? null : microchipNumber,
        allergies: allergies.trim(),
        notes: notes.trim(),
      );
}
