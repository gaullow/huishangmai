// To parse this JSON data, do
//
//     final businessTypeResponse = businessTypeResponseFromMap(jsonString);

import 'dart:convert';

BusinessTypeResponse businessTypeResponseFromMap(String str) =>
    BusinessTypeResponse.fromMap(json.decode(str));

String businessTypeResponseToMap(BusinessTypeResponse data) =>
    json.encode(data.toMap());

class BusinessTypeResponse {
  BusinessTypeResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<BusinessTypeModel> data;
  final String msg;
  final int total;

  factory BusinessTypeResponse.fromMap(Map<String, dynamic> json) =>
      BusinessTypeResponse(
        code: json["code"],
        data: List<BusinessTypeModel>.from(
            json["data"].map((x) => BusinessTypeModel.fromMap(x))),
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

class BusinessTypeModel {
  BusinessTypeModel({
    required this.name,
    required this.code,
  });

   String name;
   String code;

  factory BusinessTypeModel.fromMap(Map<String, dynamic> json) =>
      BusinessTypeModel(
        name: json["name"],
        code: json["code"],
      );

  Map<String, dynamic> toMap() => {
        "name": name,
        "code": code,
      };
}
