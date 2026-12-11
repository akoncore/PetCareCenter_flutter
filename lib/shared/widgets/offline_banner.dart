import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shown when data comes from the offline file cache.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.savedAt});

  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final when = savedAt == null ? '' : ' (saved ${DateFormat('d MMM, HH:mm').format(savedAt!)})';
    return Material(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          Icon(Icons.cloud_off, color: scheme.onTertiaryContainer, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Offline mode: showing cached catalogue$when',
                style: TextStyle(color: scheme.onTertiaryContainer)),
          ),
        ]),
      ),
    );
  }
}
