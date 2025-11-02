// To parse this JSON data, do
//
//     final informationDetailResponse = informationDetailResponseFromMap(jsonString);

import 'dart:convert';

InformationDetailResponse informationDetailResponseFromMap(String str) =>
    InformationDetailResponse.fromMap(json.decode(str));

String informationDetailResponseToMap(InformationDetailResponse data) =>
    json.encode(data.toMap());

class InformationDetailResponse {
  final int code;
  final InformationDetail data;
  final String msg;

  InformationDetailResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory InformationDetailResponse.fromMap(Map<String, dynamic> json) =>
      InformationDetailResponse(
        code: json["code"],
        data: InformationDetail.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class InformationDetail {
  final String id;
  final String userId;
  final String orgIds;
  final String title;
  final String video;
  final String photos;
  final String content;
  final bool isPublic;
  final int view;
  final int likes;
  final int collect;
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

  InformationDetail({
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
    required this.collect,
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

  factory InformationDetail.fromMap(Map<String, dynamic> json) =>
      InformationDetail(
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
        collect: json["collect"],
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
        "collect": collect,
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
