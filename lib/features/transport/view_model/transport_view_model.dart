import '../../../core/api/paginated.dart';
import '../../../core/state/paged_list_view_model.dart';
import '../model/transport_request.dart';
import '../repository/transport_repository.dart';

class TransportViewModel extends PagedListViewModel<TransportRequest> {
  TransportViewModel(this._repository);

  final TransportRepository _repository;

  void applyUpdates(List<TransportRequest> recent) {
    final updates = {for (final trip in recent) trip.id: trip};
    items = [for (final trip in items) updates[trip.id] ?? trip];
    notifyListeners();
  }

  @override
  Future<Paginated<TransportRequest>> fetchPage(int page) =>
      _repository.fetchRequests(page);
}
