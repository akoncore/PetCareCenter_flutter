/// DRF `PageNumberPagination` response: `{count, next, previous, results}`.
class Paginated<T> {
  const Paginated({required this.count, required this.results, this.next, this.page = 1});

  final int count;
  final String? next;
  final List<T> results;
  final int page;

  bool get hasMore => next != null;

  factory Paginated.fromJson(
    Object? json,
    T Function(Map<String, dynamic>) fromItem, {
    int page = 1,
  }) {
    // Tolerate un-paginated endpoints that return a bare list.
    if (json is List) {
      final items = json.cast<Map<String, dynamic>>().map(fromItem).toList();
      return Paginated(count: items.length, results: items, page: page);
    }
    final map = json as Map<String, dynamic>;
    final items = (map['results'] as List).cast<Map<String, dynamic>>().map(fromItem).toList();
    return Paginated(
      count: (map['count'] as num?)?.toInt() ?? items.length,
      next: map['next'] as String?,
      results: items,
      page: page,
    );
  }
}
