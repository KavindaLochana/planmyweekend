import 'package:flutter/material.dart';

/// top strip shown while offline and/or when changes await syncing.
class OfflineSyncBanner extends StatelessWidget {
  final bool isOffline;
  final int pendingCount;

  const OfflineSyncBanner({
    super.key,
    required this.isOffline,
    this.pendingCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOffline && pendingCount == 0) return const SizedBox.shrink();
    final text = isOffline
        ? "You're offline - showing saved data"
              '${pendingCount > 0 ? ' · $pendingCount pending sync' : ''}'
        : '$pendingCount change(s) waiting to sync';
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF3C7),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.cloud_off : Icons.sync,
            size: 18,
            color: const Color(0xFF92400E),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }
}
