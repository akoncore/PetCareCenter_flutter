import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../model/pet.dart';
import '../repository/pets_repository.dart';

/// Create (existing == null) or edit a pet.
class PetFormViewModel extends SafeChangeNotifier {
  PetFormViewModel(this._repository, {this.existing});

  final PetsRepository _repository;
  final Pet? existing;

  bool isSaving = false;
  ApiException? error;

  bool get isEdit => existing != null;

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<Pet?> save(PetDraft draft) async {
    if (isSaving) return null;
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      return isEdit
          ? await _repository.updatePet(existing!.id, draft)
          : await _repository.createPet(draft);
    } on ApiException catch (e) {
      error = e;
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
