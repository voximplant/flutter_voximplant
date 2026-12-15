import 'mobile_services.dart';
import 'node.dart';

class ConnectOptions {
  ConnectOptions({required this.node, this.gateways = const [], this.services});

  final Node node;
  final List<String> gateways;

  /// Android only.
  final MobileServices? services;
}
