// To parse this JSON data, do
//
//     final toolPlaceTypeResponse = toolPlaceTypeResponseFromMap(jsonString);

import 'dart:convert';

ToolPlaceTypeResponse toolPlaceTypeResponseFromMap(String str) =>
    ToolPlaceTypeResponse.fromMap(json.decode(str));

String toolPlaceTypeResponseToMap(ToolPlaceTypeResponse data) =>
    json.encode(data.toMap());

class ToolPlaceTypeResponse {
  final int code;
  final List<ToolPlaceType> data;
  final String msg;
  final int total;

  ToolPlaceTypeResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory ToolPlaceTypeResponse.fromMap(Map<String, dynamic> json) =>
      ToolPlaceTypeResponse(
        code: json["code"],
        data: List<ToolPlaceType>.from(
            json["data"].map((x) => ToolPlaceType.fromMap(x))),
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

class ToolPlaceType {
  String code;
  String name;

  ToolPlaceType({
    required this.code,
    required this.name,
  });

  factory ToolPlaceType.fromMap(Map<String, dynamic> json) => ToolPlaceType(
        code: json["code"],
        name: json["name"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "name": name,
      };
}
