import 'dart:convert';

import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../model/pet.dart';
import 'pets_repository.dart';

/// In-memory pets with deterministic ids and seed data.
class FakePetsRepository implements PetsRepository {
  FakePetsRepository({List<Pet>? seed, this.latency = Duration.zero, this.pageSize = 20})
      : _pets = List.of(seed ?? defaultSeed);

  static final List<Pet> defaultSeed = [
    Pet(
        id: 'pet-1',
        name: 'Luna',
        species: 'cat',
        breed: 'British Shorthair',
        gender: 'female',
        size: 'small',
        dateOfBirth: DateTime(2021, 4, 12),
        weightKg: 4.2,
        color: 'grey',
        microchipNumber: 'KZ-1001'),
    const Pet(
        id: 'pet-2',
        name: 'Rex',
        species: 'dog',
        breed: 'Labrador',
        gender: 'male',
        size: 'large',
        weightKg: 31.5,
        allergies: 'Chicken'),
  ];

  final List<Pet> _pets;
  final Duration latency;
  final int pageSize;
  int _nextId = 100;

  /// Set to make the next call fail (used by tests for error states).
  ApiException? failNext;

  /// While set, every call fails (e.g. simulating "no internet").
  ApiException? failure;

  /// Ids with appointments cannot be deleted (mirrors the backend ProtectedError rule).
  final Set<String> protectedIds = {};

  /// Synchronous lookup used by the fake bookings repository.
  String nameOf(String id) =>
      _pets.firstWhere((p) => p.id == id, orElse: () => Pet(id: id, name: id, species: '')).name;

  Future<void> _wait() async {
    await Future<void>.delayed(latency);
    final error = failNext ?? failure;
    failNext = null;
    if (error != null) throw error;
  }

  @override
  Future<Paginated<Pet>> fetchPets({int page = 1}) async {
    await _wait();
    final sorted = List.of(_pets)..sort((a, b) => a.name.compareTo(b.name));
    final start = (page - 1) * pageSize;
    final items = sorted.skip(start).take(pageSize).toList();
    final hasMore = start + pageSize < sorted.length;
    return Paginated(
        count: sorted.length, results: items, next: hasMore ? 'page=${page + 1}' : null, page: page);
  }

  @override
  Future<Pet> getPet(String id) async {
    await _wait();
    return _pets.firstWhere((p) => p.id == id,
        orElse: () => throw ApiException('Not found.', kind: ApiErrorKind.notFound, statusCode: 404));
  }

  @override
  Future<Pet> createPet(PetDraft draft) async {
    await _wait();
    _checkMicrochip(draft, null);
    final pet = draft.toPet('pet-${_nextId++}');
    _pets.add(pet);
    return pet;
  }

  @override
  Future<Pet> updatePet(String id, PetDraft draft) async {
    await _wait();
    final index = _pets.indexWhere((p) => p.id == id);
    if (index < 0) throw ApiException('Not found.', kind: ApiErrorKind.notFound, statusCode: 404);
    _checkMicrochip(draft, id);
    final previous = _pets[index];
    final pet = draft.toPet(id, clinicId: previous.clinicId, photoUrl: previous.photoUrl);
    _pets[index] = pet;
    return pet;
  }

  @override
  Future<Pet> updatePhoto(String id, PetPhoto? photo) async {
    final previous = await getPet(id);
    final photoUrl = photo == null ? null : 'data:image/*;base64,${base64Encode(photo.bytes)}';
    final updated = PetDraft.fromPet(previous).toPet(
      id,
      clinicId: previous.clinicId,
      photoUrl: photoUrl,
    );
    _pets[_pets.indexOf(previous)] = updated;
    return updated;
  }

  @override
  Future<void> deletePet(String id) async {
    await _wait();
    if (protectedIds.contains(id)) {
      throw ApiException('This pet has appointments and cannot be deleted.',
          kind: ApiErrorKind.validation, statusCode: 400);
    }
    _pets.removeWhere((p) => p.id == id);
  }

  void _checkMicrochip(PetDraft draft, String? selfId) {
    final chip = draft.microchipNumber?.trim();
    if (chip == null || chip.isEmpty) return;
    if (_pets.any((p) => p.id != selfId && p.microchipNumber == chip)) {
      throw ApiException('Please correct the indicated fields.',
          kind: ApiErrorKind.validation,
          statusCode: 400,
          fieldErrors: {
            'microchip_number': ['Pet with this microchip number already exists.']
          });
    }
  }
}
