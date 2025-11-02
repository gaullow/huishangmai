// import 'dart:ui';

import 'package:flutter/material.dart';

import '../common/GlobalVar.dart';

///常用颜色值
/// 透明
const Color colorTransparent = Color(0x00000000);

const Color black = Color(0xFF000000);
//主色调
const Color aFF111218 = Color(0xFF111218);
const Color aFF21232B = Color(0xFF21232B);
const Color aFFEA4C89 = Color(0xFFEA4C89);
const Color aFFFFFFFF = Color(0xFFffffff);
const Color aFFF5F6F8 = Color(0xFFF5F6F8);
const Color aFFF7F6FB = Color(0xFFF7F6FB);
const Color aFFFAFAFA = Color(0xFFFAFAFA);

//二级颜色：字体、icon
///底部导航按钮选中颜色 渐变结束颜色
const Color aFFBC947B = Color(0xFFBC947B);
const Color aFFBB937A = Color(0xFFBB937A);
const Color aFFC09C84 = Color(0xFFC09C84);
const Color aFFFF6600 = Color(0xFFFF6600);
const Color aFF9C7A64 = Color(0xFF9C7A64);
const Color aFFFFF8F0 = Color(0xFFFFF8F0);
const Color aFF808080 = Color(0xFF808080);
const Color a21000000 = Color(0x21000000);
const Color aFF949494 = Color(0xFF949494);

///底部导航按钮未选中颜色
const Color aFFCDCDCD = Color(0xFFCDCDCD);
const Color aFFAAAAAA = Color(0xFFAAAAAA);
const Color aFF4C4C4C = Color(0xFF4C4C4C);

///图片背景
const Color aFFDBDBDB = Color(0xFFDBDBDB);
const Color aFFE5E5E5 = Color(0xFFE5E5E5);

///文本阴影颜色
const Color a33884C24 = Color(0x33884C24);

///提示文字颜色
const Color aFF666666 = Color(0xFF666666);
const Color aFF999999 = Color(0xFF999999);
const Color aFF8D8C8C = Color(0xFF8D8C8C);

///副标题颜色
const Color aFFADADAD = Color(0xFFADADAD);

///普通文本颜色
const Color aFF333333 = Color(0xFF333333);
const Color aFFB19689 = Color(0xFFB19689);
const Color aFF7E4C2D = Color(0xFF7E4C2D);
const Color aFFBA9C8E = Color(0xFFBA9C8E);
const Color aFFA0A0A0 = Color(0xFFA0A0A0);
const Color aFFA6A6A6 = Color(0xFFA6A6A6);

///登录页背景色
const Color aFFFFCB34 = Color(0xFFFFCB34);

///登录页 标题颜色
const Color aFF754C32 = Color(0xFF754C32);

///登录页 微信登录颜色
const Color aFFE08400 = Color(0xFFE08400);

///登录页输入框提示文字颜色
const Color aFFB77B2A = Color(0xFFB77B2A);
const Color aFFA85E31 = Color(0xFFA85E31);

///登录页 横线颜色
const Color aFFCA9124 = Color(0xFFCA9124);

///渐变按钮开始颜色
const Color aFFCDB4A0 = Color(0xFFCDB4A0);

///分割线颜色 边框颜色
const Color aFFF7F7F7 = Color(0xFFF7F7F7);
const Color aFFF1F1F1 = Color(0xFFF1F1F1);
const Color aFFF2F2F2 = Color(0xFFF2F2F2);
const Color aFFBFBFBF = Color(0xFFBFBFBF);
const Color aFFF5F5F5 = Color(0xFFF5F5F5);

///创建提示文本颜色
const Color aFF7D563E = Color(0xFF7D563E);

///创建图片选择背景色
const Color aFFDFDFDF = Color(0xFFDFDFDF);
const Color aFFECECEC = Color(0xFFECECEC);

///星号红色
const Color aFFF80202 = Color(0xFFF80202);
const Color aFFF52929 = Color(0xFFF52929);

///警示红色
const Color aFFF80303 = Color(0xFFF80303);
const Color aFFFF0002 = Color(0xFFFF0002);

const Color aE6FFFFFF = Color(0xe6ffffff);
const Color aFFEEEEEE = Color(0xFFEEEEEE);
const Color aB3FFFFFF = Color(0xB3FFFFFF);
const Color aFF686A74 = Color(0xff686A74);
const Color aFF515362 = Color(0xFF515362);
const Color aFF515363 = Color(0xFF515363);
const Color a40FFFFFF = Color(0x40FFFFFF);
const Color a9943A4AB = Color(0x9943A4AB);
const Color aFF1B212D = Color(0xFF1B212D);
const Color aFF282828 = Color(0xFF282828);
const Color aFF686A75 = Color(0xFF686A75);
const Color aE6080C1F = Color(0xE6080C1F);
const Color aFF080C1F = Color(0xFF080C1F);
const Color aFF3C3F4E = Color(0xFF3C3F4E);
const Color aFFB0B1B7 = Color(0xFFB0B1B7);
const Color a66FFFFFF = Color(0x66FFFFFF);
const Color aFF8F8F8F = Color(0xFF8F8F8F8);
//二级颜色：按钮
const Color aFF383A47 = Color(0xFF383A47);
const Color aFF1A1C24 = Color(0xFF1A1C24);
const Color a1FFFFFFF = Color(0x1FFFFFFF);
const Color a80EA4C89 = Color(0x80EA4C89);
const Color a08FFFFFF = Color(0x08FFFFFF);
const Color aFFFC549E = Color(0xFFFC549E);
const Color aFFFF4D85 = Color(0xFFFF4D85);
const Color aFFF95555 = Color(0xFFF95555);
const Color aFFF08301 = Color(0xFFF08301);

//二级颜色: 横线
const Color a12EAECF0 = Color(0x12EAECF0);
const Color aFFD8D8D8 = Color(0xFFD8D8D8);
//二级颜色：弹窗遮罩
const Color aB3000000 = Color(0xB3000000);
const Color a0F0D0B22 = Color(0x0F0D0B22);

//二级颜色：组件
const Color a05000000 = Color(0x05000000);
const Color a0F000000 = Color(0x0F000000);
const Color a12FFFFFF = Color(0x12FFFFFF);
const Color a08000000 = Color(0x08000000);

//二级颜色：圈子主页背景遮罩
const Color a99000000 = Color(0x99000000);
const Color aE61B212D = Color(0xE61B212D);

//状态颜色：重要操作、提示
const Color aFF3A518A = Color(0xFF3A518A);
const Color aFFD13A3A = Color(0xFFD13A3A);

//辅助色
const Color aFF43A4AB = Color(0xFF43A4AB);
const Color aFFFDAD39 = Color(0xFFFDAD39);
const Color aFFE68D3A = Color(0xffE68D3A);
const Color aFF6B71E5 = Color(0xFF6B71E5);
const Color aFF5170BF = Color(0xFF5170BF);

//渐变色
const Color a00272935 = Color(0x00272935);

///背景色
Color backgroundColor({int? tempType, Map<int, Color>? colors}) {
  tempType = tempType ?? colorType;
  getColor() {
    switch (tempType) {
      case 0:
        return aFFFFFFFF;
      default:
        return aFFFFFFFF;
    }
  }

  if (colors != null) {
    return colors[tempType] ?? getColor();
  } else {
    return getColor();
  }
}

///文本标题
Color TitleTextColor({int? tempType, Map<int, Color>? colors}) {
  tempType = tempType ?? colorType;
  getColor() {
    switch (tempType) {
      case 0:
        return aFF080C1F;
      default:
        return aFF080C1F;
    }
  }

  if (colors != null) {
    return colors[tempType] ?? getColor();
  } else {
    return getColor();
  }
}

///文本内容
Color textContentColor({int? tempType, Map<int, Color>? colors}) {
  tempType = tempType ?? colorType;
  getColor() {
    switch (tempType) {
      case 0:
        return aE6080C1F;
      default:
        return aE6080C1F;
    }
  }

  if (colors != null) {
    return colors[tempType] ?? getColor();
  } else {
    return getColor();
  }
}

/// 名字
Color communityNameColor({int? tempType, Map<int, Color>? colors}) {
  tempType = tempType ?? colorType;
  getColor() {
    switch (tempType) {
      case 0:
        return aFF3C3F4E;
      default:
        return aFF3C3F4E;
    }
  }

  if (colors != null) {
    return colors[tempType] ?? getColor();
  } else {
    return getColor();
  }
}

MaterialColor createMaterialColor(Color color) {
  List strengths = <double>[.05];

  Map<int, Color> swatch = {};

  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }

  for (var strength in strengths) {
    final double ds = 0.5 - strength;

    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }

  return MaterialColor(color.value, swatch);
}

extension ToString on Color {
  String? get str => color2HEX(this);
}

/// 颜色检测只保存 #RRGGBB格式 FF透明度
/// [color] 格式可能是材料风/十六进制/string字符串
/// 返回[String] #rrggbb 字符串
String? color2HEX(Object color) {
  if (color is Color) {
    // 0xFFFFFFFF
    //将十进制转换成为16进制 返回字符串但是没有0x开头
    String temp = color.value.toRadixString(16);
    color = "#${temp.substring(2, 8)}";
  }
  return color.toString();
}

/// HexColor('#ff5e25')
class HexColor extends Color {
  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));

  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return int.parse(hexColor, radix: 16);
  }
}
