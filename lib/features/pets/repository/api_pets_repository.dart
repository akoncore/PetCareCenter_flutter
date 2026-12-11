import 'package:dio/dio.dart';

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
    return Paginated.fromJson(json, _parsePet, page: page);
  }

  @override
  Future<Pet> getPet(String id) async =>
      _parsePet(await _api.get('/pets/$id/') as Map<String, dynamic>);

  @override
  Future<Pet> createPet(PetDraft draft) async =>
      _parsePet(await _api.post('/pets/', data: draft.toJson()) as Map<String, dynamic>);

  @override
  Future<Pet> updatePet(String id, PetDraft draft) async =>
      _parsePet(await _api.patch('/pets/$id/', data: draft.toJson()) as Map<String, dynamic>);

  @override
  Future<Pet> updatePhoto(String id, PetPhoto? photo) async {
    final data = photo == null
        ? {'photo': null}
        : FormData.fromMap({
            'photo': MultipartFile.fromBytes(photo.bytes, filename: photo.filename),
          });
    return _parsePet(await _api.patch('/pets/$id/', data: data) as Map<String, dynamic>);
  }

  Pet _parsePet(Map<String, dynamic> json) {
    final photo = json['photo'] as String?;
    if (photo == null || photo.isEmpty) return Pet.fromJson(json);
    final base = Uri.parse('${_api.dio.options.baseUrl}/');
    return Pet.fromJson({...json, 'photo': base.resolve(photo).toString()});
  }

  @override
  Future<void> deletePet(String id) => _api.delete('/pets/$id/');
}
