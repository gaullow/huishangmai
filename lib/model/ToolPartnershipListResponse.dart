// To parse this JSON data, do
//
//     final toolPartnershipListResponse = toolPartnershipListResponseFromMap(jsonString);

import 'dart:convert';

ToolPartnershipListResponse toolPartnershipListResponseFromMap(String str) =>
    ToolPartnershipListResponse.fromMap(json.decode(str));

String toolPartnershipListResponseToMap(ToolPartnershipListResponse data) =>
    json.encode(data.toMap());

class ToolPartnershipListResponse {
  final int code;
  final List<ToolPartnership> data;
  final String msg;
  final int total;

  ToolPartnershipListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory ToolPartnershipListResponse.fromMap(Map<String, dynamic> json) =>
      ToolPartnershipListResponse(
        code: json["code"],
        data: List<ToolPartnership>.from(
            json["data"].map((x) => ToolPartnership.fromMap(x))),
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

class ToolPartnership {
  final String id;
  final String userId;
  final String section;
  final String partnershipType;
  final String hangyeCode;
  final String hangye;
  final String advantage;
  final String province;
  final String city;
  final String area;
  final String title;
  final String content;
  int view;
  int likes;
  int collect;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  final String avatar;
  final bool isMember;
  final String code;
  final String companyName;
  final String zhiwei;
  bool isCollect;
  bool isLike;
  bool isView;
  final String partnershipTypeName;
  final String advantageName;

  ToolPartnership({
    required this.id,
    required this.userId,
    required this.section,
    required this.partnershipType,
    required this.hangyeCode,
    required this.hangye,
    required this.advantage,
    required this.province,
    required this.city,
    required this.area,
    required this.title,
    required this.content,
    required this.view,
    required this.likes,
    required this.collect,
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.avatar,
    required this.isMember,
    required this.code,
    required this.companyName,
    required this.zhiwei,
    required this.isCollect,
    required this.isLike,
    required this.isView,
    required this.partnershipTypeName,
    required this.advantageName,
  });

  factory ToolPartnership.fromMap(Map<String, dynamic> json) => ToolPartnership(
        id: json["id"],
        userId: json["userId"],
        section: json["section"],
        partnershipType: json["partnershipType"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        advantage: json["Advantage"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        title: json["title"],
        content: json["content"],
        view: json["view"],
        likes: json["likes"],
        collect: json["collect"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        avatar: json["avatar"],
        isMember: json["isMember"],
        code: json["code"],
        companyName: json["companyName"],
        zhiwei: json["zhiwei"],
        isCollect: json["isCollect"],
        isLike: json["isLike"],
        isView: json["isView"],
        partnershipTypeName: json["partnershipTypeName"],
        advantageName: json["advantageName"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "section": section,
        "partnershipType": partnershipType,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "Advantage": advantage,
        "province": province,
        "city": city,
        "area": area,
        "title": title,
        "content": content,
        "view": view,
        "likes": likes,
        "collect": collect,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "username": username,
        "avatar": avatar,
        "isMember": isMember,
        "code": code,
        "companyName": companyName,
        "zhiwei": zhiwei,
        "isCollect": isCollect,
        "isLike": isLike,
        "isView": isView,
        "partnershipTypeName": partnershipTypeName,
        "advantageName": advantageName,
      };
}
