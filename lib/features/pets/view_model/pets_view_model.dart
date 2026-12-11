import '../../../core/api/paginated.dart';
import '../../../core/state/paged_list_view_model.dart';
import '../model/pet.dart';
import '../repository/pets_repository.dart';

class PetsViewModel extends PagedListViewModel<Pet> {
  PetsViewModel(this._repository);

  final PetsRepository _repository;

  @override
  Future<Paginated<Pet>> fetchPage(int page) => _repository.fetchPets(page: page);
}
