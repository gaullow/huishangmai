// To parse this JSON data, do
//
//     final oldNotificationResponse = oldNotificationResponseFromMap(jsonString);

import 'dart:convert';

OldNotificationResponse oldNotificationResponseFromMap(String str) =>
    OldNotificationResponse.fromMap(json.decode(str));

String oldNotificationResponseToMap(OldNotificationResponse data) =>
    json.encode(data.toMap());

class OldNotificationResponse {
  OldNotificationResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<OldNotification> data;
  final String msg;
  final int total;

  factory OldNotificationResponse.fromMap(Map<String, dynamic> json) =>
      OldNotificationResponse(
        code: json["code"],
        data: List<OldNotification>.from(
            json["data"].map((x) => OldNotification.fromMap(x))),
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

class OldNotification {
  OldNotification({
    required this.id,
    required this.userId,
    required this.referId,
    required this.content,
    required this.orgName,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String referId;
  final String content;
  final String orgName;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory OldNotification.fromMap(Map<String, dynamic> json) => OldNotification(
        id: json["id"],
        userId: json["userId"],
        referId: json["referId"],
        content: json["content"],
        orgName: json["orgName"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "referId": referId,
        "content": content,
        "orgName": orgName,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
