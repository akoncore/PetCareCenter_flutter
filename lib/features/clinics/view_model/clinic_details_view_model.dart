import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../../../core/state/view_status.dart';
import '../model/clinic_details.dart';
import '../repository/clinics_repository.dart';

class ClinicDetailsViewModel extends SafeChangeNotifier {
  ClinicDetailsViewModel(this._repository, this.clinicId);

  final ClinicsRepository _repository;
  final int clinicId;

  ClinicDetails? details;
  ViewStatus status = ViewStatus.initial;
  ApiException? error;

  Future<void> load() async {
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      details = await _repository.fetchClinicDetails(clinicId);
      status = ViewStatus.success;
    } on ApiException catch (e) {
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
  }
}
