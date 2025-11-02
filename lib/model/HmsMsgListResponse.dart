// To parse this JSON data, do
//
//     final hmsMsgListResponse = hmsMsgListResponseFromMap(jsonString);

import 'dart:convert';

HmsMsgListResponse hmsMsgListResponseFromMap(String str) =>
    HmsMsgListResponse.fromMap(json.decode(str));

String hmsMsgListResponseToMap(HmsMsgListResponse data) =>
    json.encode(data.toMap());

class HmsMsgListResponse {
  final int code;
  final List<HmsMsg> data;
  final String msg;
  final int total;

  HmsMsgListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory HmsMsgListResponse.fromMap(Map<String, dynamic> json) =>
      HmsMsgListResponse(
        code: json["code"],
        data: List<HmsMsg>.from(json["data"].map((x) => HmsMsg.fromMap(x))),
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

class HmsMsg {
  final String id;
  final String userId;
  final dynamic referId;
  final String title;
  final String messageType;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  final String avatar;
  final bool isViewed;

  HmsMsg({
    required this.id,
    required this.userId,
    this.referId,
    required this.title,
    required this.messageType,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.avatar,
    required this.isViewed,
  });

  factory HmsMsg.fromMap(Map<String, dynamic> json) => HmsMsg(
        id: json["id"],
        userId: json["userId"],
        referId: json["referId"],
        title: json["title"],
        messageType: json["messageType"],
        content: json["content"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        avatar: json["avatar"],
        isViewed: json["isViewed"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "referId": referId,
        "title": title,
        "messageType": messageType,
        "content": content,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "username": username,
        "avatar": avatar,
        "isViewed": isViewed,
      };
}
