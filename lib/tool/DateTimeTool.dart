import 'package:intl/intl.dart';

extension DateTimeTool on DateTime {
  /// 数据库时区UTC0
  String get utcYmdhms =>
      DateFormat.yMMMMd().add_Hms().format(this.add(Duration(hours: 8)));
  String get utcYmdhm =>
      DateFormat.yMMMMd().add_Hm().format(this.add(Duration(hours: 8)));
  String get utcYmd => DateFormat.yMd().format(this.add(Duration(hours: 8)));
  String get utcHm => DateFormat.Hm().format(this.add(Duration(hours: 8)));

  String get ymdhms => DateFormat.yMMMMd().add_Hms().format(this);
  String get ymdhm => DateFormat.yMMMMd().add_Hm().format(this);
  String get ymd => DateFormat.yMd().format(this);
  String get ymdutcHm =>
      DateFormat.yMd().add_Hm().format(this.add(Duration(hours: 8)));
  String get hm => DateFormat.Hm().format(this);
}
