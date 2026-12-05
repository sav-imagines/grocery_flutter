extension Extras on Duration {
  int get inYears => (inDays / 365).truncate();

  String get description {
    if (isNegative)
      return "in ${switch (-this) {
        Duration(:var inYears) when inYears >= 1 => "$inYears year${inYears > 1 ? "s" : ""}",
        Duration(:var inDays) when inDays >= 1 => "$inDays day${inDays > 1 ? "s" : ""}",
        Duration(:var inHours) when inHours >= 1 => "${inHours}h",
        Duration(:var inMinutes) when inMinutes >= 1 => "${inMinutes}m",
        Duration(:var inSeconds) => "${inSeconds}s",
      }}";
    else
      return "${switch (this) {
        Duration(:var inYears) when inYears >= 1 => "$inYears year${inYears > 1 ? "s" : ""}",
        Duration(:var inDays) when inDays >= 1 => "$inDays day${inDays > 1 ? "s" : ""}",
        Duration(:var inHours) when inHours >= 1 => "${inHours}h",
        Duration(:var inMinutes) when inMinutes >= 1 => "${inMinutes}m",
        Duration(:var inSeconds) => "${inSeconds}s",
      }} ago";
  }
}
