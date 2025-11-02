// To parse this JSON data, do
//
//     final appVersionResponse = appVersionResponseFromMap(jsonString);

import 'dart:convert';

AppVersionResponse appVersionResponseFromMap(String str) =>
    AppVersionResponse.fromMap(json.decode(str));

String appVersionResponseToMap(AppVersionResponse data) =>
    json.encode(data.toMap());

class AppVersionResponse {
  final int code;
  final AppVersion data;
  final String msg;

  AppVersionResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory AppVersionResponse.fromMap(Map<String, dynamic> json) =>
      AppVersionResponse(
        code: json["code"],
        data: AppVersion.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class AppVersion {
  final String id;
  final String title;
  final String platform;
  final String minVersion;
  final String lastVersion;
  final String content;
  final bool isForce;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppVersion({
    required this.id,
    required this.title,
    required this.platform,
    required this.minVersion,
    required this.lastVersion,
    required this.content,
    required this.isForce,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppVersion.fromMap(Map<String, dynamic> json) => AppVersion(
        id: json["id"],
        title: json["title"],
        platform: json["platform"],
        minVersion: json["minVersion"],
        lastVersion: json["lastVersion"],
        content: json["content"],
        isForce: json["isForce"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "platform": platform,
        "minVersion": minVersion,
        "lastVersion": lastVersion,
        "content": content,
        "isForce": isForce,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
