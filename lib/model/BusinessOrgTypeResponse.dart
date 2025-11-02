// To parse this JSON data, do
//
//     final businessOrgTypeResponse = businessOrgTypeResponseFromMap(jsonString);

import 'dart:convert';

BusinessOrgTypeResponse businessOrgTypeResponseFromMap(String str) => BusinessOrgTypeResponse.fromMap(json.decode(str));

String businessOrgTypeResponseToMap(BusinessOrgTypeResponse data) => json.encode(data.toMap());

class BusinessOrgTypeResponse {
    final int code;
    final List<BusinessOrgType> data;
    final String msg;
    final int total;

    BusinessOrgTypeResponse({
        required this.code,
        required this.data,
        required this.msg,
        required this.total,
    });

    factory BusinessOrgTypeResponse.fromMap(Map<String, dynamic> json) => BusinessOrgTypeResponse(
        code: json["code"],
        data: List<BusinessOrgType>.from(json["data"].map((x) => BusinessOrgType.fromMap(x))),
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

class BusinessOrgType {
    final String code;
    final String name;

    BusinessOrgType({
        required this.code,
        required this.name,
    });

    factory BusinessOrgType.fromMap(Map<String, dynamic> json) => BusinessOrgType(
        code: json["code"],
        name: json["name"],
    );

    Map<String, dynamic> toMap() => {
        "code": code,
        "name": name,
    };
}
