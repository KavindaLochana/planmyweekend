import 'dart:async';

import 'package:flutter/material.dart';
import 'package:planmyweekend/core/network/network_info.dart';
import 'package:planmyweekend/di_container.dart';

/// Calls [onReconnected] whenever the device goes from offline to online.
class ConnectivitySyncListener extends StatefulWidget {
  final Widget child;
  final void Function(BuildContext context) onReconnected;

  const ConnectivitySyncListener({
    super.key,
    required this.child,
    required this.onReconnected,
  });

  @override
  State<ConnectivitySyncListener> createState() =>
      _ConnectivitySyncListenerState();
}

class _ConnectivitySyncListenerState extends State<ConnectivitySyncListener> {
  StreamSubscription<bool>? _sub;
  bool _wasOnline = true;

  @override
  void initState() {
    super.initState();
    final network = sl<NetworkInfo>();
    network.isConnected.then((v) => _wasOnline = v);
    _sub = network.onConnectivityChanged.listen((online) {
      if (online && !_wasOnline && mounted) widget.onReconnected(context);
      _wasOnline = online;
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
