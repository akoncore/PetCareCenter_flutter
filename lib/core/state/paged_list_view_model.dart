import '../api/paginated.dart';
import '../exceptions/api_exception.dart';
import 'safe_change_notifier.dart';
import 'view_status.dart';

/// Shared loading / success / empty / error + "load more" logic for API pages.
abstract class PagedListViewModel<T> extends SafeChangeNotifier {
  List<T> items = [];
  ViewStatus status = ViewStatus.initial;
  ApiException? error;
  bool isLoadingMore = false;
  bool hasMore = false;
  ApiException? loadMoreError;
  int totalCount = 0;

  int _page = 1;
  int _generation = 0;

  Future<Paginated<T>> fetchPage(int page);

  /// [silent] keeps the current items on screen while refreshing.
  Future<void> load({bool silent = false}) async {
    final generation = ++_generation;
    if (!(silent && status == ViewStatus.success)) {
      status = ViewStatus.loading;
      error = null;
    }
    isLoadingMore = false;
    loadMoreError = null;
    notifyListeners();
    try {
      final result = await fetchPage(1);
      if (generation != _generation) return; // a newer request won
      items = List.of(result.results);
      totalCount = result.count;
      hasMore = result.hasMore;
      _page = 1;
      status = items.isEmpty ? ViewStatus.empty : ViewStatus.success;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      if (silent && status == ViewStatus.success) return; // keep showing old data
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore || status != ViewStatus.success) return;
    final generation = _generation;
    isLoadingMore = true;
    loadMoreError = null;
    notifyListeners();
    try {
      final result = await fetchPage(_page + 1);
      if (generation != _generation) return;
      _page = result.page;
      items = [...items, ...result.results];
      hasMore = result.hasMore;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      loadMoreError = e;
    } finally {
      if (generation == _generation) {
        isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void replaceWhere(bool Function(T) test, T Function(T) update) {
    items = [for (final item in items) test(item) ? update(item) : item];
    notifyListeners();
  }
}
