// To parse this JSON data, do
//
//     final publishAdvertiseWaitResponse = publishAdvertiseWaitResponseFromMap(jsonString);

import 'dart:convert';

PublishAdvertiseWaitResponse publishAdvertiseWaitResponseFromMap(String str) =>
    PublishAdvertiseWaitResponse.fromMap(json.decode(str));

String publishAdvertiseWaitResponseToMap(PublishAdvertiseWaitResponse data) =>
    json.encode(data.toMap());

class PublishAdvertiseWaitResponse {
  final int code;
  final PublishAdvertiseWait data;
  final String msg;

  PublishAdvertiseWaitResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory PublishAdvertiseWaitResponse.fromMap(Map<String, dynamic> json) =>
      PublishAdvertiseWaitResponse(
        code: json["code"],
        data: PublishAdvertiseWait.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class PublishAdvertiseWait {
  final String id;
  final String userId;
  final String province;
  final String city;
  final String area;
  final String orgType;
  final String hangyeCode;
  final String title;
  final int duration;
  final String video;
  final String photos;
  final String content;
  final int pubQuantity;
  final int pubMoney;
  final int viewIncome;
  final String payment;
  final bool isPayed;
  final String status;
  final dynamic auditorId;
  final String remark;
  final int view;
  final int collect;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String no;

  PublishAdvertiseWait({
    required this.id,
    required this.userId,
    required this.province,
    required this.city,
    required this.area,
    required this.orgType,
    required this.hangyeCode,
    required this.title,
    required this.duration,
    required this.video,
    required this.photos,
    required this.content,
    required this.pubQuantity,
    required this.pubMoney,
    required this.viewIncome,
    required this.payment,
    required this.isPayed,
    required this.status,
    this.auditorId,
    required this.remark,
    required this.view,
    required this.collect,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.no,
  });

  factory PublishAdvertiseWait.fromMap(Map<String, dynamic> json) =>
      PublishAdvertiseWait(
        id: json["id"],
        userId: json["userId"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        orgType: json["orgType"],
        hangyeCode: json["hangyeCode"],
        title: json["title"],
        duration: json["duration"],
        video: json["video"],
        photos: json["photos"],
        content: json["content"],
        pubQuantity: json["pubQuantity"],
        pubMoney: json["pubMoney"],
        viewIncome: json["viewIncome"],
        payment: json["payment"],
        isPayed: json["isPayed"],
        status: json["status"],
        auditorId: json["auditorId"],
        remark: json["remark"],
        view: json["view"],
        collect: json["collect"],
        isDeleted: json["isDeleted"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        no: json["no"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "province": province,
        "city": city,
        "area": area,
        "orgType": orgType,
        "hangyeCode": hangyeCode,
        "title": title,
        "duration": duration,
        "video": video,
        "photos": photos,
        "content": content,
        "pubQuantity": pubQuantity,
        "pubMoney": pubMoney,
        "viewIncome": viewIncome,
        "payment": payment,
        "isPayed": isPayed,
        "status": status,
        "auditorId": auditorId,
        "remark": remark,
        "view": view,
        "collect": collect,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "no": no,
      };
}
