import '../../../core/api/api_client.dart';
import '../../../core/api/paginated.dart';
import '../model/transport_request.dart';
import 'transport_repository.dart';

class ApiTransportRepository implements TransportRepository {
  ApiTransportRepository(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<TransportRequest>> fetchRequests(int page) async =>
      Paginated.fromJson(
        await _api.get(
          '/transport/',
          query: {'page': page, 'ordering': '-updated_at'},
        ),
        TransportRequest.fromJson,
        page: page,
      );

  @override
  Future<void> createRequest(TransportDraft draft) async {
    await _api.post('/transport/', data: draft.toJson());
  }
}
