/// How early the owner wants to be warned before a service is due.
class LeadTime {
  /// Creates a lead time; the defaults are the ones in requirement REM-01.
  const new({this.km = 500, this.days = 7});

  /// Warn when this many kilometres or fewer are left.
  final int km;

  /// Warn when this many days or fewer are left.
  final int days;
}
