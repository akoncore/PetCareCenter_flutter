/// Client-side validation that mirrors the backend model constraints.
class PetValidators {
  const PetValidators._();

  static String? name(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Name is required';
    if (value.length > 100) return 'Max 100 characters';
    return null;
  }

  static String? species(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Species is required (e.g. dog, cat)';
    if (value.length > 50) return 'Max 50 characters';
    return null;
  }

  static String? breed(String? v) =>
      (v?.trim().length ?? 0) > 100 ? 'Max 100 characters' : null;

  static String? color(String? v) => (v?.trim().length ?? 0) > 50 ? 'Max 50 characters' : null;

  static String? weight(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return null;
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) return 'Enter a number, e.g. 4.5';
    if (parsed <= 0) return 'Weight must be greater than 0';
    if (parsed >= 10000) return 'Weight is too large';
    return null;
  }

  static String? microchip(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return null;
    if (value.length > 50) return 'Max 50 characters';
    if (!RegExp(r'^[A-Za-z0-9-]+$').hasMatch(value)) return 'Only letters, digits and dashes';
    return null;
  }

  static String? birthDate(DateTime? d, {DateTime? now}) {
    if (d == null) return null;
    if (d.isAfter(now ?? DateTime.now())) return 'Birth date cannot be in the future';
    return null;
  }

  static String? longText(String? v) =>
      (v?.length ?? 0) > 2000 ? 'Max 2000 characters' : null;
}
