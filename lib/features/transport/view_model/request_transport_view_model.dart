import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../model/transport_request.dart';
import '../repository/transport_repository.dart';

class RequestTransportViewModel extends SafeChangeNotifier {
  RequestTransportViewModel(this._repository);

  final TransportRepository _repository;
  bool isSubmitting = false;
  ApiException? error;

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<bool> submit(TransportDraft draft) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    error = null;
    notifyListeners();
    try {
      await _repository.createRequest(draft);
      return true;
    } on ApiException catch (exception) {
      error = exception;
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
