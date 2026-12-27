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

  @override
  Future<List<Map<String, dynamic>>> drivers(int clinic) async =>
      (await _api.get('/clinics/$clinic/transport-drivers/') as List)
          .cast<Map<String, dynamic>>();
  @override
  Future<Map<String, dynamic>> profile() async =>
      await _api.get('/auth/driver-profile/') as Map<String, dynamic>;
  @override
  Future<void> saveProfile(Map<String, dynamic> data) async {
    await _api.patch('/auth/driver-profile/', data: data);
  }

  @override
  Future<void> advance(int id, String status, {String? reason}) async {
    await _api.post(
      '/transport/$id/advance/',
      data: {'status': status, 'rejection_reason': ?reason},
    );
  }
}
