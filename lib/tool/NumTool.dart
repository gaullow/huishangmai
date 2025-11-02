// ignore_for_file: file_names

import 'package:flutter/widgets.dart';

extension SpNum on num {
  Radius get rdus => Radius.circular(toDouble());
  BorderRadius get br => BorderRadius.circular(toDouble());

  //字符转换成Color对象
  // dip => this * (ScreenUtil.screenWidth / ScreenUtil);
  toColor() => Color(toInt());
}
