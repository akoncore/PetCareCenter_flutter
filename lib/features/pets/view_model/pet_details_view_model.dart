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
  bool isUpdatingPhoto = false;

  bool get isBusy => isDeleting || isUpdatingPhoto;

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

  Future<ApiException?> updatePhoto(PetPhoto? photo) async {
    isUpdatingPhoto = true;
    notifyListeners();
    try {
      pet = await _repository.updatePhoto(petId, photo);
      return null;
    } on ApiException catch (e) {
      return e;
    } finally {
      isUpdatingPhoto = false;
      notifyListeners();
    }
  }

  Future<bool> delete() async {
    if (isBusy) return false;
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
