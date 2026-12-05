extension Extras on Duration {
  int get inYears => (inDays / 365).truncate();

  String get description {
    String descr = switch (abs()) {
      Duration() when inYears > 0 => "$inYears year${inYears > 1 ? "s" : ""}",
      Duration() when inDays > 0 => "$inDays day${inDays > 1 ? "s" : ""}",
      Duration() when inHours > 0 => "${inHours}h",
      Duration() => "${inMinutes}m",
    };
    return isNegative ? "in $descr" : "$descr ago";
  }

  Duration get nextUpdate =>
      switch (this) {
        Duration() when inHours < 1 => Duration(minutes: inMinutes + 1),
        Duration() when inDays < 1 => Duration(hours: inHours + 1),
        Duration() when inYears < 1 => Duration(days: inDays + 1),
        Duration() => Duration(days: 365 * (inYears + 1)),
      } -
      this;
}
