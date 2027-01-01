/// Roles available in BuildFlow.
///
/// * [owner] — директор: управляет объектами, командой, видит все отчёты.
/// * [foreman] — прораб: отправляет отчёты по своим объектам.
/// * [worker] — строитель: видит свои объекты и отчёты по ним.
/// * [supplier] — снабженец: ставит цены в заявках на материалы и закупает.
/// * [accountant] — бухгалтер: выдаёт деньги по утверждённым заявкам.
///
/// The supplier and the accountant work with the requests of the whole
/// company and don't see projects, reports and project chats.
enum UserRole {
  owner,
  foreman,
  worker,
  supplier,
  accountant;

  bool get isOwner => this == owner;
  bool get isForeman => this == foreman;
  bool get isWorker => this == worker;
  bool get isSupplier => this == supplier;
  bool get isAccountant => this == accountant;

  /// Assigned to projects and working on site.
  bool get isOnSite => isForeman || isWorker;
}
