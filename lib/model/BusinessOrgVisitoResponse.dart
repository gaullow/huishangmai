// To parse this JSON data, do
//
//     final businessOrgVisitoResponse = businessOrgVisitoResponseFromMap(jsonString);

import 'dart:convert';

BusinessOrgVisitoResponse businessOrgVisitoResponseFromMap(String str) =>
    BusinessOrgVisitoResponse.fromMap(json.decode(str));

String businessOrgVisitoResponseToMap(BusinessOrgVisitoResponse data) =>
    json.encode(data.toMap());

class BusinessOrgVisitoResponse {
  final int code;
  final List<BusinessOrgVisito> data;
  final String msg;
  final int total;

  BusinessOrgVisitoResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory BusinessOrgVisitoResponse.fromMap(Map<String, dynamic> json) =>
      BusinessOrgVisitoResponse(
        code: json["code"],
        data: List<BusinessOrgVisito>.from(
            json["data"].map((x) => BusinessOrgVisito.fromMap(x))),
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

class BusinessOrgVisito {
  final String id;
  final String platform;
  final String code;
  final bool enabled;
  final String password;
  final String username;
  final String openid;
  final String phone;
  final String nickName;
  final String avatar;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  BusinessOrgVisito({
    required this.id,
    required this.platform,
    required this.code,
    required this.enabled,
    required this.password,
    required this.username,
    required this.openid,
    required this.phone,
    required this.nickName,
    required this.avatar,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessOrgVisito.fromMap(Map<String, dynamic> json) =>
      BusinessOrgVisito(
        id: json["id"],
        platform: json["platform"],
        code: json["code"],
        enabled: json["enabled"],
        password: json["password"],
        username: json["username"],
        openid: json["openid"],
        phone: json["phone"],
        nickName: json["nickName"],
        avatar: json["avatar"],
        role: json["role"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "platform": platform,
        "code": code,
        "enabled": enabled,
        "password": password,
        "username": username,
        "openid": openid,
        "phone": phone,
        "nickName": nickName,
        "avatar": avatar,
        "role": role,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
