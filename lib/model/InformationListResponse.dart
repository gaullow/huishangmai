// To parse this JSON data, do
//
//     final informationListResponse = informationListResponseFromMap(jsonString);

import 'dart:convert';

InformationListResponse informationListResponseFromMap(String str) =>
    InformationListResponse.fromMap(json.decode(str));

String informationListResponseToMap(InformationListResponse data) =>
    json.encode(data.toMap());

class InformationListResponse {
  final int code;
  final List<InformationItem> data;
  final String msg;
  final int total;

  InformationListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory InformationListResponse.fromMap(Map<String, dynamic> json) =>
      InformationListResponse(
        code: json["code"],
        data: List<InformationItem>.from(
            json["data"].map((x) => InformationItem.fromMap(x))),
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

class InformationItem {
  final String id;
  final String userId;
  final String orgIds;
  final String title;
  final String video;
  final String photos;
  final String content;
  final bool isPublic;
  int view;
  int likes;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String orgLogo;
  final String orgName;
  final String orgKeyword;
  final String avatar;
  final String username;
  bool isViewed;
  bool isLike;
  bool isCollect;

  InformationItem({
    required this.id,
    required this.userId,
    required this.orgIds,
    required this.title,
    required this.video,
    required this.photos,
    required this.content,
    required this.isPublic,
    required this.view,
    required this.likes,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.orgLogo,
    required this.orgName,
    required this.orgKeyword,
    required this.avatar,
    required this.username,
    required this.isViewed,
    required this.isLike,
    required this.isCollect,
  });

  factory InformationItem.fromMap(Map<String, dynamic> json) => InformationItem(
        id: json["id"],
        userId: json["userId"],
        orgIds: json["orgIds"],
        title: json["title"],
        video: json["video"],
        photos: json["photos"],
        content: json["content"],
        isPublic: json["isPublic"],
        view: json["view"],
        likes: json["likes"],
        isDeleted: json["isDeleted"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        orgLogo: json["orgLogo"],
        orgName: json["orgName"],
        orgKeyword: json["orgKeyword"],
        avatar: json["avatar"],
        username: json["username"],
        isViewed: json["isViewed"],
        isLike: json["isLike"],
        isCollect: json["isCollect"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "orgIds": orgIds,
        "title": title,
        "video": video,
        "photos": photos,
        "content": content,
        "isPublic": isPublic,
        "view": view,
        "likes": likes,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "orgLogo": orgLogo,
        "orgName": orgName,
        "orgKeyword": orgKeyword,
        "avatar": avatar,
        "username": username,
        "isViewed": isViewed,
        "isLike": isLike,
        "isCollect": isCollect,
      };
}
