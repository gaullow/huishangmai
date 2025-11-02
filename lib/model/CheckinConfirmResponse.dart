// To parse this JSON data, do
//
//     final checkinConfirmResponse = checkinConfirmResponseFromMap(jsonString);

import 'dart:convert';

CheckinConfirmResponse checkinConfirmResponseFromMap(String str) =>
    CheckinConfirmResponse.fromMap(json.decode(str));

String checkinConfirmResponseToMap(CheckinConfirmResponse data) =>
    json.encode(data.toMap());

class CheckinConfirmResponse {
  final int code;
  final List<CheckinConfirm> data;
  final String msg;
  final int total;

  CheckinConfirmResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory CheckinConfirmResponse.fromMap(Map<String, dynamic> json) =>
      CheckinConfirmResponse(
        code: json["code"],
        data: List<CheckinConfirm>.from(
            json["data"].map((x) => CheckinConfirm.fromMap(x))),
        msg: json["msg"],
        total: json["total"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
        "msg": msg,
        "total": total,
      };
}

class CheckinConfirm {
  final String date;
  final int gold;
  bool isCheckIn;

  CheckinConfirm({
    required this.date,
    required this.gold,
    required this.isCheckIn,
  });

  factory CheckinConfirm.fromMap(Map<String, dynamic> json) => CheckinConfirm(
        date: json["date"],
        gold: json["gold"],
        isCheckIn: json["isCheckIn"],
      );

  Map<String, dynamic> toMap() => {
        "date": date,
        "gold": gold,
        "isCheckIn": isCheckIn,
      };
}
