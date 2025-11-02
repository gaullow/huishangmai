// To parse this JSON data, do
//
//     final businessOrgMemberResponse = businessOrgMemberResponseFromMap(jsonString);

import 'dart:convert';

BusinessOrgMemberResponse businessOrgMemberResponseFromMap(String str) =>
    BusinessOrgMemberResponse.fromMap(json.decode(str));

String businessOrgMemberResponseToMap(BusinessOrgMemberResponse data) =>
    json.encode(data.toMap());

class BusinessOrgMemberResponse {
  final int code;
  final List<BusinessOrgMember> data;
  final String msg;
  final int total;

  BusinessOrgMemberResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory BusinessOrgMemberResponse.fromMap(Map<String, dynamic> json) =>
      BusinessOrgMemberResponse(
        code: json["code"],
        data: List<BusinessOrgMember>.from(
            json["data"].map((x) => BusinessOrgMember.fromMap(x))),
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

class BusinessOrgMember {
  final String id;
  final String orgId;
  final String userId;
  int level;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String code;
  final String username;
  final String phone;
  final String avatar;
  final String zhiwei;
  final String companyName;
  final String wxcode;
  final bool isMember;
  String zhiwu;

  BusinessOrgMember({
    required this.id,
    required this.orgId,
    required this.userId,
    required this.level,
    required this.createdAt,
    required this.updatedAt,
    required this.code,
    required this.username,
    required this.phone,
    required this.avatar,
    required this.zhiwei,
    required this.companyName,
    required this.wxcode,
    required this.zhiwu,
    required this.isMember,
  });

  factory BusinessOrgMember.fromMap(Map<String, dynamic> json) =>
      BusinessOrgMember(
        id: json["id"],
        orgId: json["orgId"],
        userId: json["userId"],
        level: json["level"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        code: json["code"],
        username: json["username"],
        phone: json["phone"],
        avatar: json["avatar"],
        zhiwei: json["zhiwei"],
        companyName: json["companyName"],
        wxcode: json["wxcode"],
        zhiwu: json["zhiwu"],
        isMember: json["isMember"] ?? false,
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "orgId": orgId,
        "userId": userId,
        "level": level,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "code": code,
        "username": username,
        "phone": phone,
        "avatar": avatar,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "wxcode": wxcode,
        "zhiwu": zhiwu,
      };
}
