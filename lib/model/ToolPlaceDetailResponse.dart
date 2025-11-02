// To parse this JSON data, do
//
//     final toolPlaceDetailResponse = toolPlaceDetailResponseFromMap(jsonString);

import 'dart:convert';

ToolPlaceDetailResponse toolPlaceDetailResponseFromMap(String str) =>
    ToolPlaceDetailResponse.fromMap(json.decode(str));

String toolPlaceDetailResponseToMap(ToolPlaceDetailResponse data) =>
    json.encode(data.toMap());

class ToolPlaceDetailResponse {
  final int code;
  final ToolPlaceDetail data;
  final String msg;

  ToolPlaceDetailResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory ToolPlaceDetailResponse.fromMap(Map<String, dynamic> json) =>
      ToolPlaceDetailResponse(
        code: json["code"],
        data: ToolPlaceDetail.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class ToolPlaceDetail {
  final String id;
  final String userId;
  final String section;
  final String placeType;
  final String acreage;
  final String province;
  final String city;
  final String area;
  final String title;
  final String content;
  final int view;
  final int likes;
  final int collect;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  final String avatar;
  final bool isMember;
  final String code;
  final String companyName;
  final String zhiwei;
  final bool isCollect;
  final bool isLike;
  final bool isView;

  ToolPlaceDetail({
    required this.id,
    required this.userId,
    required this.section,
    required this.placeType,
    required this.acreage,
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
  });

  factory ToolPlaceDetail.fromMap(Map<String, dynamic> json) => ToolPlaceDetail(
        id: json["id"],
        userId: json["userId"],
        section: json["section"],
        placeType: json["placeType"],
        acreage: json["acreage"],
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
        zhiwei: json["Zhiwei"],
        isCollect: json["isCollect"],
        isLike: json["isLike"],
        isView: json["isView"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "section": section,
        "placeType": placeType,
        "acreage": acreage,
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
        "Zhiwei": zhiwei,
        "isCollect": isCollect,
        "isLike": isLike,
        "isView": isView,
      };
}
