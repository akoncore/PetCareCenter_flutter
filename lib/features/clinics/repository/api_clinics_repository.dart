import '../../../core/api/api_client.dart';
import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/storage/catalogue_cache.dart';
import '../model/clinic.dart';
import '../model/clinic_details.dart';
import '../model/clinic_service.dart';
import 'clinics_repository.dart';

class ApiClinicsRepository implements ClinicsRepository {
  ApiClinicsRepository(this._api, this._cache);

  final ApiClient _api;
  final CatalogueCache _cache;

  static const clinicsKey = 'clinics';
  static const servicesKey = 'services';

  /// Network first; on a network failure serve the last cached copy.
  Future<CatalogueResult<List<T>>> _cached<T>(
    String key,
    Future<List<T>> Function() load,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    try {
      final items = await load();
      await _cache.write(key, items.map(toJson).toList());
      return CatalogueResult(items);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      final entry = await _cache.read(key);
      if (entry == null || entry.data is! List) rethrow;
      final items = (entry.data as List).cast<Map<String, dynamic>>().map(fromJson).toList();
      return CatalogueResult(items, fromCache: true, savedAt: entry.savedAt);
    }
  }

  @override
  Future<CatalogueResult<List<Clinic>>> fetchClinics() => _cached(
        clinicsKey,
        () async {
          // /clinics/ is not paginated: a plain JSON array.
          final json = await _api.get('/clinics/');
          return Paginated.fromJson(json, Clinic.fromJson).results;
        },
        Clinic.fromJson,
        (c) => c.toJson(),
      );

  @override
  Future<CatalogueResult<List<ClinicService>>> fetchServices() => _cached(
        servicesKey,
        () async {
          // /services/ is paginated and has no clinic filter: walk every page.
          final all = <ClinicService>[];
          var page = 1;
          while (true) {
            final json = await _api.get('/services/', query: {'page': page, 'page_size': 100});
            final result = Paginated.fromJson(json, ClinicService.fromJson, page: page);
            all.addAll(result.results);
            if (!result.hasMore || page >= 20) break;
            page++;
          }
          return all.where((s) => s.isActive).toList();
        },
        ClinicService.fromJson,
        (s) => s.toJson(),
      );

  @override
  Future<ClinicDetails> fetchClinicDetails(int clinicId) async {
    Clinic clinic;
    var fromCache = false;
    try {
      clinic = Clinic.fromJson(await _api.get('/clinics/$clinicId/') as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      final cached = await fetchClinics(); // falls back to cache, rethrows if none
      clinic = cached.data.firstWhere((c) => c.id == clinicId, orElse: () => throw e);
      fromCache = true;
    }
    final services = await fetchServices();
    return ClinicDetails(
      clinic: clinic,
      services: services.data.where((s) => s.clinicId == clinicId).toList(),
      fromCache: fromCache || services.fromCache,
    );
  }

  @override
  Future<List<TimeSlot>> fetchSlots({
    required int clinicId,
    required int serviceId,
    required DateTime date,
  }) async {
    final day =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final json = await _api.get('/clinics/$clinicId/slots/',
        query: {'service': serviceId, 'date': day}) as Map<String, dynamic>;
    return (json['slots'] as List).cast<Map<String, dynamic>>().map(TimeSlot.fromJson).toList();
  }
}
