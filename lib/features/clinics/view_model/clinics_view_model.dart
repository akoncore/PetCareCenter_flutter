import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../../../core/state/view_status.dart';
import '../model/clinic.dart';
import '../repository/clinics_repository.dart';

class ClinicsViewModel extends SafeChangeNotifier {
  ClinicsViewModel(this._repository);

  final ClinicsRepository _repository;

  List<Clinic> _all = [];
  String query = '';
  ViewStatus status = ViewStatus.initial;
  ApiException? error;
  bool fromCache = false;
  DateTime? savedAt;

  /// The backend's /clinics/ has no search parameter, so the catalogue is filtered locally.
  List<Clinic> get clinics => _all.where((c) => c.matches(query)).toList();

  Future<void> load() async {
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.fetchClinics();
      _all = result.data;
      fromCache = result.fromCache;
      savedAt = result.savedAt;
      status = _all.isEmpty ? ViewStatus.empty : ViewStatus.success;
    } on ApiException catch (e) {
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }
}
