// To parse this JSON data, do
//
//     final creatConsultationModel = creatConsultationModelFromMap(jsonString);

import 'dart:convert';

class MyConsultationListResponse {
  MyConsultationListResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  final int code;
  final List<CreatConsultationModel> data;
  final String msg;

  factory MyConsultationListResponse.fromMap(Map<String, dynamic> json) =>
      MyConsultationListResponse(
        code: json["code"],
        data: List<CreatConsultationModel>.from(
            json["data"].map((x) => CreatConsultationModel.fromMap(x))),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
        "msg": msg,
      };
}

CreatConsultationModel creatConsultationModelFromMap(String str) =>
    CreatConsultationModel.fromMap(json.decode(str));

String creatConsultationModelToMap(CreatConsultationModel data) =>
    json.encode(data.toMap());

class CreatConsultationModel {
  CreatConsultationModel(
      {this.id,
      this.orgIds,
      this.title,
      this.video,
      this.content,
      this.photos,
      this.adCoverType = 0,
      this.isPublic = true,
      this.displayPermissionNmae = "所有人可见"});
  String? id;
  String? orgIds;
  String? title;
  String? video;
  String? content;
  String? photos;
  int? adCoverType;
  bool? isPublic;
  String? displayPermissionNmae;

  factory CreatConsultationModel.fromMap(Map<String, dynamic> json) =>
      CreatConsultationModel(
        id: json["id"],
        orgIds: json["orgIds"],
        title: json["title"],
        video: json["video"],
        content: json["content"],
        photos: json["photos"],
        isPublic: json["isPublic"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "orgIds": orgIds,
        "title": title,
        "video": video,
        "content": content,
        "photos": photos,
        "isPublic": isPublic,
      };
}
