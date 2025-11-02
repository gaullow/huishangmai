// To parse this JSON data, do
//
//     final creatDynamicResponse = creatDynamicResponseFromMap(jsonString);

import 'dart:convert';

class MyDynamicListResponse {
  MyDynamicListResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  final int code;
  final List<CreatDynamicResponseData> data;
  final String msg;

  factory MyDynamicListResponse.fromMap(Map<String, dynamic> json) =>
      MyDynamicListResponse(
        code: json["code"],
        data: List<CreatDynamicResponseData>.from(
            json["data"].map((x) => CreatDynamicResponseData.fromMap(x))),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
        "msg": msg,
      };
}

CreatDynamicResponse creatDynamicResponseFromMap(String str) =>
    CreatDynamicResponse.fromMap(json.decode(str));

String creatDynamicResponseToMap(CreatDynamicResponse data) =>
    json.encode(data.toMap());

class CreatDynamicResponse {
  CreatDynamicResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  final int code;
  final CreatDynamicResponseData data;
  final String msg;

  factory CreatDynamicResponse.fromMap(Map<String, dynamic> json) =>
      CreatDynamicResponse(
        code: json["code"],
        data: CreatDynamicResponseData.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class CreatDynamicResponseData {
  CreatDynamicResponseData({
    required this.id,
    required this.userId,
    required this.content,
    required this.photos,
    required this.pubQuantity,
    required this.pubMoney,
    required this.viewIncome,
    required this.payment,
    required this.isPayed,
    required this.createdAt,
    required this.updatedAt,
    required this.no,
  });

  final String id;
  final String userId;
  final String content;
  final String photos;
  final int pubQuantity;
  final int pubMoney;
  final int viewIncome;
  final String payment;
  final bool isPayed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String no;

  factory CreatDynamicResponseData.fromMap(Map<String, dynamic> json) =>
      CreatDynamicResponseData(
        id: json["id"],
        userId: json["userId"],
        content: json["content"],
        photos: json["photos"],
        pubQuantity: json["pubQuantity"],
        pubMoney: json["pubMoney"],
        viewIncome: json["viewIncome"],
        payment: json["payment"],
        isPayed: json["isPayed"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        no: json["no"],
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
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "no": no,
      };
}
