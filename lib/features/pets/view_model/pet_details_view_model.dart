import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../../../core/state/view_status.dart';
import '../model/pet.dart';
import '../repository/pets_repository.dart';

class PetDetailsViewModel extends SafeChangeNotifier {
  PetDetailsViewModel(this._repository, this.petId);

  final PetsRepository _repository;
  final String petId;

  Pet? pet;
  ViewStatus status = ViewStatus.initial;
  ApiException? error;
  bool isDeleting = false;
  ApiException? deleteError;

  Future<void> load() async {
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      pet = await _repository.getPet(petId);
      status = ViewStatus.success;
    } on ApiException catch (e) {
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
  }

  void replace(Pet updated) {
    pet = updated;
    notifyListeners();
  }

  Future<bool> delete() async {
    if (isDeleting) return false;
    isDeleting = true;
    deleteError = null;
    notifyListeners();
    try {
      await _repository.deletePet(petId);
      return true;
    } on ApiException catch (e) {
      deleteError = e;
      return false;
    } finally {
      isDeleting = false;
      notifyListeners();
    }
  }
}
