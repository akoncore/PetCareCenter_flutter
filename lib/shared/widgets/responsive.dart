import 'package:flutter/material.dart';

/// Width at which layouts switch from phone to tablet.
const double kWideBreakpoint = 600;

/// Centers content and caps its width on wide screens (forms, details).
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// A scrolling list that becomes two columns at >= 600px (via LayoutBuilder).
/// Rows size to their content, so large system fonts never overflow.
class AdaptiveListView extends StatelessWidget {
  const AdaptiveListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.footer,
    this.header,
    this.padding = const EdgeInsets.all(12),
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ScrollController? controller;
  final Widget? header;
  final Widget? footer;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= kWideBreakpoint ? 2 : 1;
      final rows = (itemCount / columns).ceil();
      final extra = (header == null ? 0 : 1) + (footer == null ? 0 : 1);
      return ListView.builder(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        itemCount: rows + extra,
        itemBuilder: (context, index) {
          if (header != null) {
            if (index == 0) return header!;
            index -= 1;
          }
          if (index >= rows) return footer!;
          if (columns == 1) {
            return Padding(
                padding: const EdgeInsets.only(bottom: 8), child: itemBuilder(context, index));
          }
          final first = index * 2;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: itemBuilder(context, first)),
              const SizedBox(width: 8),
              Expanded(
                  child: first + 1 < itemCount ? itemBuilder(context, first + 1) : const SizedBox()),
            ]),
          );
        },
      );
    });
  }
}

/// Footer for paginated lists: spinner, retry, or nothing.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    required this.isLoading,
    required this.hasMore,
    required this.hasError,
    required this.onLoadMore,
  });

  final bool isLoading;
  final bool hasMore;
  final bool hasError;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
          padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    }
    if (hasError) {
      return Center(
        child: TextButton.icon(
            onPressed: onLoadMore,
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load more. Retry')),
      );
    }
    if (hasMore) {
      return Center(child: TextButton(onPressed: onLoadMore, child: const Text('Load more')));
    }
    return const SizedBox(height: 24);
  }
}

/// Calls [onEnd] when the user scrolls near the bottom.
bool onScrollNearEnd(ScrollNotification n, VoidCallback onEnd) {
  if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) onEnd();
  return false;
}
