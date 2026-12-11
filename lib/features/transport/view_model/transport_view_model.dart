import '../../../core/api/paginated.dart';
import '../../../core/state/paged_list_view_model.dart';
import '../model/transport_request.dart';
import '../repository/transport_repository.dart';

class TransportViewModel extends PagedListViewModel<TransportRequest> {
  TransportViewModel(this._repository);

  final TransportRepository _repository;

  @override
  Future<Paginated<TransportRequest>> fetchPage(int page) =>
      _repository.fetchRequests(page);
}
