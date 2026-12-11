import '../../../core/api/paginated.dart';
import '../model/transport_request.dart';

abstract interface class TransportRepository {
  Future<Paginated<TransportRequest>> fetchRequests(int page);
  Future<void> createRequest(TransportDraft draft);
}
