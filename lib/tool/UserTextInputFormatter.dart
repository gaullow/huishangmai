import 'package:flutter/services.dart';

class UserTextInputFormatterMoney extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    RegExp exp = RegExp(r'((^[1-9]\d*)|^0)(\.\d{0,2}){0,1}$');
    bool matched = exp.hasMatch(newValue.text);
    if (matched || newValue.text.isEmpty) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputFormatterVerifycode extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    RegExp exp = RegExp(r"^[ZA-ZZa-z0-9_]+$");
    bool matched = exp.hasMatch(newValue.text);
    if (matched || newValue.text.isEmpty) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputFormatterID extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    RegExp exp = RegExp(r"^[ZA-ZZa-z0-9_]+$");
    bool matched = exp.hasMatch(newValue.text);
    if (matched || newValue.text.isEmpty) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputMaxNumber extends TextInputFormatter {
  UserTextInputMaxNumber(this.maxCont);
  final int maxCont;
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    int newCont = int.parse(newValue.text);
    if (newCont <= maxCont) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputMinNumber extends TextInputFormatter {
  UserTextInputMinNumber(this.minCont);
  final int minCont;
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    int newCont = int.parse(newValue.text);
    if (newCont >= minCont) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputMaxLines extends TextInputFormatter {
  UserTextInputMaxLines(this.maxLines);
  final int maxLines;
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    String tempStr = newValue.text.replaceAll("\n", "");
    int linex = newValue.text.length - tempStr.length;
    if (linex <= maxLines) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputMaxLength extends TextInputFormatter {
  UserTextInputMaxLength(this.maxCont);
  final int maxCont;
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    int newCont = newValue.text.length;
    if (newCont <= maxCont) {
      return newValue;
    }
    return oldValue;
  }
}

class UserTextInputNoHBSpace extends TextInputFormatter {
  UserTextInputNoHBSpace();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    if (newValue.text.startsWith(" ")) {
      return oldValue;
    }
    return newValue;
  }
}

class UserTextLabInputFormatter extends TextInputFormatter {
  UserTextLabInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    RegExp regexp = RegExp(r"[^\x00-\xff]");
    List items = newValue.text.split(RegExp(r"( )(.+?)( )"));

    List<RegExpMatch> geglist = regexp.allMatches(newValue.text).toList();

    if (newValue.text.startsWith(" ")) {
      return oldValue;
    }
    return newValue;
  }
}

class UserNumberTextInputFormatter extends TextInputFormatter {
  final int? _maxIntegerLength;
  final int? _maxDecimalLength;
  final bool _isAllowDecimal;

  /// [maxIntegerLength]限定整数的最大位数，为null时不限
  /// [maxDecimalLength]限定小数点的最大位数，为null时不限
  /// [isAllowDecimal]是否可以为小数，默认是可以为小数，也就是可以输入小数点
  UserNumberTextInputFormatter(
      {int? maxIntegerLength,
      int? maxDecimalLength,
      bool isAllowDecimal = true})
      : _maxIntegerLength = maxIntegerLength,
        _maxDecimalLength = maxDecimalLength,
        _isAllowDecimal = isAllowDecimal;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String? value = newValue.text.trim(); //去掉前后空格
    int selectionIndex = newValue.selection.end;
    if (_isAllowDecimal) {
      if (value == '.') {
        value = '0.';
        selectionIndex++;
      } else if (value != '' && _isToDoubleError(value)) {
        //不是double输入数据
        return _oldTextEditingValue(oldValue);
      }
      //包含小数点
      if (value.contains('.')) {
        int pointIndex = value.indexOf('.');
        String beforePoint = value.substring(0, pointIndex);
//      print('$beforePoint');
        String afterPoint = value.substring(pointIndex + 1, value.length);
//      print('$afterPoint');
        //小数点前面没内容补0
        if (beforePoint.isEmpty) {
          value = '0.$afterPoint';
          selectionIndex++;
        } else {
          //限定整数位数
          if (null != _maxIntegerLength) {
            if (beforePoint.length > _maxIntegerLength!) {
              return _oldTextEditingValue(oldValue);
            }
          }
        }
        //限定小数点位数
        if (null != _maxDecimalLength) {
          if (afterPoint.length > _maxDecimalLength!) {
            return _oldTextEditingValue(oldValue);
          }
        }
      } else {
        //限定整数位数
        if (null != _maxIntegerLength) {
          if (value.length > _maxIntegerLength!) {
            return _oldTextEditingValue(oldValue);
          }
        }
      }
    } else {
      if (value.contains('.') ||
          (value != '' && _isToDoubleError(value)) ||
          (null != _maxIntegerLength && value.length > _maxIntegerLength!)) {
        return _oldTextEditingValue(oldValue);
      }
    }

    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }

  ///返回旧的输入内容
  TextEditingValue _oldTextEditingValue(TextEditingValue oldValue) {
    return TextEditingValue(
      text: oldValue.text,
      selection: TextSelection.collapsed(offset: oldValue.selection.end),
    );
  }

  ///输入内容不能解析成double
  bool _isToDoubleError(String value) {
    try {
      double.parse(value);
    } catch (e) {
      return true;
    }
    return false;
  }
}
