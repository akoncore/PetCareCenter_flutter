import '../../../core/api/api_client.dart';
import '../../../core/api/paginated.dart';
import '../model/pet.dart';
import 'pets_repository.dart';

class ApiPetsRepository implements PetsRepository {
  ApiPetsRepository(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<Pet>> fetchPets({int page = 1}) async {
    final json = await _api.get('/pets/', query: {'page': page});
    return Paginated.fromJson(json, Pet.fromJson, page: page);
  }

  @override
  Future<Pet> getPet(String id) async =>
      Pet.fromJson(await _api.get('/pets/$id/') as Map<String, dynamic>);

  @override
  Future<Pet> createPet(PetDraft draft) async =>
      Pet.fromJson(await _api.post('/pets/', data: draft.toJson()) as Map<String, dynamic>);

  @override
  Future<Pet> updatePet(String id, PetDraft draft) async =>
      Pet.fromJson(await _api.patch('/pets/$id/', data: draft.toJson()) as Map<String, dynamic>);

  @override
  Future<void> deletePet(String id) => _api.delete('/pets/$id/');
}
