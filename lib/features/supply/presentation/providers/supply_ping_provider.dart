import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Changes whenever the server says that supply requests have changed, or
/// such news may have been missed (the channel was down, the app slept).
/// `supplyProvider` then loads them again.
///
/// In its own file: chat_provider owns the user's realtime channel and
/// reads this, supply_provider only listens.
final supplyPingProvider =
    NotifierProvider<SupplyPingNotifier, int>(SupplyPingNotifier.new);

class SupplyPingNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void ping() => state++;
}
