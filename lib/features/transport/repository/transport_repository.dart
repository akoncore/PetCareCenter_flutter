import '../../../core/api/paginated.dart';
import '../model/transport_request.dart';

abstract interface class TransportRepository {
  Future<Paginated<TransportRequest>> fetchRequests(int page);
  Future<void> createRequest(TransportDraft draft);

  Future<List<Map<String, dynamic>>> drivers(int clinic);
  Future<Map<String, dynamic>> profile();
  Future<void> saveProfile(Map<String, dynamic> data);
  Future<void> advance(int id, String status, {String? reason});
}
