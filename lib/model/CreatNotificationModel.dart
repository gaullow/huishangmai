// To parse this JSON data, do
//
//     final creatNotificationModel = creatNotificationModelFromMap(jsonString);

import 'dart:convert';

CreatNotificationModel creatNotificationModelFromMap(String str) =>
    CreatNotificationModel.fromMap(json.decode(str));

String creatNotificationModelToMap(CreatNotificationModel data) =>
    json.encode(data.toMap());

class CreatNotificationModel {
  CreatNotificationModel({
    this.orgIds,
    this.content = "",
  });

  String? orgIds;
  String? content;

  factory CreatNotificationModel.fromMap(Map<String, dynamic> json) =>
      CreatNotificationModel(
        orgIds: json["orgIds"],
        content: json["content"],
      );

  Map<String, dynamic> toMap() => {
        "orgIds": orgIds,
        "content": content,
      };
}
