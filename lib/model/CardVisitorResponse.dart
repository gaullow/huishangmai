// To parse this JSON data, do
//
//     final cardVisitorResponse = cardVisitorResponseFromMap(jsonString);

import 'dart:convert';

import 'package:get/get.dart';

CardVisitorResponse cardVisitorResponseFromMap(String str) =>
    CardVisitorResponse.fromMap(json.decode(str));

String cardVisitorResponseToMap(CardVisitorResponse data) =>
    json.encode(data.toMap());

class CardVisitorResponse {
  final int code;
  final List<CardVisitor> data;
  final String msg;
  final int total;

  CardVisitorResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory CardVisitorResponse.fromMap(Map<String, dynamic> json) =>
      CardVisitorResponse(
        code: json["code"],
        data: List<CardVisitor>.from(
            json["data"].map((x) => CardVisitor.fromMap(x))),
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

class CardVisitor {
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
  final bool isCard;
  final bool isMember;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String zhiwei;
  final String companyName;
  var didSelect = false.obs;

  CardVisitor({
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
    required this.isCard,
    required this.isMember,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.zhiwei,
    required this.companyName,
  });

  factory CardVisitor.fromMap(Map<String, dynamic> json) => CardVisitor(
        id: json["id"],
        platform: json["platform"] ?? "",
        code: json["code"] ?? "",
        enabled: json["enabled"] ?? true,
        password: json["password"] ?? "",
        username: json["username"],
        openid: json["openid"] ?? "",
        phone: json["phone"] ?? "",
        nickName: json["nickName"] ?? "",
        avatar: json["avatar"] ?? "",
        role: json["role"] ?? "",
        isCard: json["isCard"] ?? false,
        isMember: json["isMember"] ?? false,
        isDeleted: json["isDeleted"] ?? false,
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        zhiwei: json["zhiwei"] ?? "",
        companyName: json["companyName"] ?? "",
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
        "isCard": isCard,
        "isMember": isMember,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "zhiwei": zhiwei,
        "companyName": companyName,
      };
}
