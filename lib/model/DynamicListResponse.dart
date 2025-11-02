// To parse this JSON data, do
//
//     final dynamicListResponse = dynamicListResponseFromMap(jsonString);

import 'dart:convert';

DynamicListResponse dynamicListResponseFromMap(String str) =>
    DynamicListResponse.fromMap(json.decode(str));

String dynamicListResponseToMap(DynamicListResponse data) =>
    json.encode(data.toMap());

class DynamicListResponse {
  final int code;
  final List<DynamicListItem> data;
  final String msg;
  final int total;

  DynamicListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory DynamicListResponse.fromMap(Map<String, dynamic> json) =>
      DynamicListResponse(
        code: json["code"],
        data: List<DynamicListItem>.from(
            json["data"].map((x) => DynamicListItem.fromMap(x))),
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

class DynamicListItem {
  final String id;
  final String userId;
  final String content;
  final String photos;
  final int pubQuantity;
  final int pubMoney;
  final int viewIncome;
  final String payment;
  final bool isPayed;
  int view;
  int likes;
  final int collect;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  bool isViewed;
  bool isLike;
  bool isCollect;

  final String zhiwei;
  final String companyName;
  final bool isMember;

  final String avatar;

  DynamicListItem({
    required this.id,
    required this.userId,
    required this.content,
    required this.photos,
    required this.pubQuantity,
    required this.pubMoney,
    required this.viewIncome,
    required this.payment,
    required this.isPayed,
    required this.view,
    required this.likes,
    required this.collect,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.isViewed,
    required this.isLike,
    required this.isCollect,
    required this.zhiwei,
    required this.companyName,
    required this.isMember,
    required this.avatar,
  });

  factory DynamicListItem.fromMap(Map<String, dynamic> json) => DynamicListItem(
        id: json["id"],
        userId: json["userId"],
        content: json["content"],
        photos: json["photos"],
        pubQuantity: json["pubQuantity"],
        pubMoney: json["pubMoney"],
        viewIncome: json["viewIncome"],
        payment: json["payment"],
        isPayed: json["isPayed"],
        view: json["view"] ?? 0,
        likes: json["likes"] ?? 0,
        collect: json["collect"] ?? 0,
        isDeleted: json["isDeleted"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        isViewed: json["isViewed"] ?? false,
        isLike: json["isLike"] ?? false,
        isCollect: json["isCollect"] ?? false,
        companyName: json["companyName"],
        isMember: json["isMember"] ?? false,
        zhiwei: json["zhiwei"],
        avatar: json["avatar"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "content": content,
        "photos": photos,
        "pubQuantity": pubQuantity,
        "pubMoney": pubMoney,
        "viewIncome": viewIncome,
        "payment": payment,
        "isPayed": isPayed,
        "view": view,
        "likes": likes,
        "collect": collect,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "avatar": avatar,
        "username": username,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "isMember": isMember,
        "isViewed": isViewed,
        "isLike": isLike,
        "isCollect": isCollect,
      };
}
