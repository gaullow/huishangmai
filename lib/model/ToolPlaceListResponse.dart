// To parse this JSON data, do
//
//     final toolPlaceListResponse = toolPlaceListResponseFromMap(jsonString);

import 'dart:convert';

ToolPlaceListResponse toolPlaceListResponseFromMap(String str) =>
    ToolPlaceListResponse.fromMap(json.decode(str));

String toolPlaceListResponseToMap(ToolPlaceListResponse data) =>
    json.encode(data.toMap());

class ToolPlaceListResponse {
  final int code;
  final List<ToolPlaceListItem> data;
  final String msg;
  final int total;

  ToolPlaceListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory ToolPlaceListResponse.fromMap(Map<String, dynamic> json) =>
      ToolPlaceListResponse(
        code: json["code"],
        data: List<ToolPlaceListItem>.from(
            json["data"].map((x) => ToolPlaceListItem.fromMap(x))),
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

class ToolPlaceListItem {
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
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  final String avatar;
  final bool isMember;
  final String code;
  final String companyName;
  final String zhiwei;
  int view;
  bool isView;
  int likes;
  bool isLike;
  int collect;
  bool isCollect;
  final String placeTypeName;
  final String acreageName;

  ToolPlaceListItem({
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
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.avatar,
    required this.isMember,
    required this.code,
    required this.companyName,
    required this.view,
    required this.isView,
    required this.likes,
    required this.isLike,
    required this.collect,
    required this.isCollect,
    required this.placeTypeName,
    required this.acreageName,
    required this.zhiwei,
  });

  factory ToolPlaceListItem.fromMap(Map<String, dynamic> json) =>
      ToolPlaceListItem(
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
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        avatar: json["avatar"],
        isMember: json["isMember"],
        code: json["code"],
        companyName: json["companyName"],
        view: json["view"],
        isView: json["isView"],
        likes: json["likes"],
        isLike: json["isLike"],
        collect: json["collect"],
        isCollect: json["isCollect"],
        placeTypeName: json["placeTypeName"],
        acreageName: json["acreageName"],
        zhiwei: json["Zhiwei"],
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
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "username": username,
        "avatar": avatar,
        "isMember": isMember,
        "code": code,
        "companyName": companyName,
        "isView": isView,
        "view": view,
        "likes": likes,
        "isLike": isLike,
        "collect": collect,
        "isCollect": isCollect,
        "placeTypeName": placeTypeName,
        "acreageName": acreageName,
      };
}
