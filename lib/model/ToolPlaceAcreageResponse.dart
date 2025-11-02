// To parse this JSON data, do
//
//     final toolPlaceAcreageResponse = toolPlaceAcreageResponseFromMap(jsonString);

import 'dart:convert';

ToolPlaceAcreageResponse toolPlaceAcreageResponseFromMap(String str) =>
    ToolPlaceAcreageResponse.fromMap(json.decode(str));

String toolPlaceAcreageResponseToMap(ToolPlaceAcreageResponse data) =>
    json.encode(data.toMap());

class ToolPlaceAcreageResponse {
  final int code;
  final List<ToolPlaceAcreage> data;
  final String msg;
  final int total;

  ToolPlaceAcreageResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory ToolPlaceAcreageResponse.fromMap(Map<String, dynamic> json) =>
      ToolPlaceAcreageResponse(
        code: json["code"],
        data: List<ToolPlaceAcreage>.from(
            json["data"].map((x) => ToolPlaceAcreage.fromMap(x))),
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

class ToolPlaceAcreage {
  String code;
  String name;

  ToolPlaceAcreage({
    required this.code,
    required this.name,
  });

  factory ToolPlaceAcreage.fromMap(Map<String, dynamic> json) =>
      ToolPlaceAcreage(
        code: json["code"],
        name: json["name"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "name": name,
      };
}
