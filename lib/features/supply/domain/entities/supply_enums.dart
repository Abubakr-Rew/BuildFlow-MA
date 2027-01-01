/// Where a supply request is; each open status waits for one role.
enum SupplyStatus {
  /// Created by the foreman, waits for the supplier's prices.
  requested,

  /// Waits for the owner's approval.
  priced,

  /// Waits for the accountant to give the money.
  approved,

  /// The supplier has the money and buys.
  funded,

  /// Bought and on the way, waits for the foreman.
  purchased,

  /// A part has arrived, the foreman waits for the rest.
  partial,

  /// Everything has arrived, or the request was closed short.
  received,
  rejected,
  cancelled;

  bool get isClosed =>
      this == received || this == rejected || this == cancelled;
  bool get isOpen => !isClosed;

  /// Steps done out of [stepCount]: 1 for a new request.
  int get step => switch (this) {
        requested => 1,
        priced => 2,
        approved => 3,
        funded => 4,
        purchased || partial => 5,
        received => 6,
        rejected || cancelled => 0,
      };

  static const stepCount = 6;
}

/// How the accountant gave the money.
enum SupplyPayment { cash, transfer }

/// A line of the request's history.
enum SupplyEventType {
  created,
  priced,
  approved,
  returned,
  rejected,
  funded,
  purchased,
  received,

  /// Closed by hand with a part of the goods missing.
  closed,
  cancelled,
}
