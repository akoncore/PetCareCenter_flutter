import '../../../core/api/paginated.dart';
import '../model/pet.dart';

abstract class PetsRepository {
  Future<Paginated<Pet>> fetchPets({int page = 1});
  Future<Pet> getPet(String id);
  Future<Pet> createPet(PetDraft draft);
  Future<Pet> updatePet(String id, PetDraft draft);
  Future<Pet> updatePhoto(String id, PetPhoto? photo);
  Future<void> deletePet(String id);
}
