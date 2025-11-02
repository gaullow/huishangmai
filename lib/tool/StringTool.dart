// ignore_for_file: file_names
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hsm/common/GlobalVar.dart';
import 'package:hsm/tool/EncryptionTool.dart';

extension AssetsExtension on String {
  String get imgAssts => imgPath + this;
  String get jsonAssts => jsonPath + this;
  String get imgURL => contains("http") ? this : imageURL + this;
  String get videoURL => imageURL + this;
  String get videoImg => "$imageURL$this?vframe/jpg/offset/0";
  bool get isVideo => endsWith("mp4");
  bool get isNetUrl => startsWith("http");
}

extension ImageExtension on String {
  AssetImage get asstsImg => AssetImage(imgAssts);
}

extension FixAutoLines on String {
  String fixAutoLines() {
    return Characters(this).join('\u{200B}');
  }

  //字符转换成Color对象
  Color get toColor => stringeToColor();
  // ignore: missing_return
  Color stringeToColor() {
    var hexColor = replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    if (hexColor.length == 8) {
      return Color(int.parse("0x$hexColor"));
    }
    return Colors.black;
  }
}

extension Encryption on String {
  //字符转换成Color对象
  String get md5 => generateMD5(this);
}

extension Base64 on String {
  //字符转换成Color对象
  String get encodeBase64 => base64Encode(utf8.encode(this));
  String get decodeBase64 => String.fromCharCodes(base64Decode(this));
}

extension URI on String {
  //字符转换成Color对象
  String get decodeUri => Uri.decodeComponent(this);
  String get encodeUri => Uri.encodeComponent(this);
}
