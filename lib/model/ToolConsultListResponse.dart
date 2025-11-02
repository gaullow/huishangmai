// To parse this JSON data, do
//
//     final toolConsultListResponse = toolConsultListResponseFromMap(jsonString);

import 'dart:convert';

ToolConsultDetailResponse toolConsultDetailResponseFromMap(String str) =>
    ToolConsultDetailResponse.fromMap(json.decode(str));

String toolConsultDetailResponseToMap(ToolConsultDetailResponse data) =>
    json.encode(data.toMap());

class ToolConsultDetailResponse {
  final int code;
  final ToolConsultDetail data;
  final String msg;

  ToolConsultDetailResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory ToolConsultDetailResponse.fromMap(Map<String, dynamic> json) =>
      ToolConsultDetailResponse(
        code: json["code"],
        data: ToolConsultDetail.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class ToolConsultDetail {
  final String id;
  final String userId;
  final String speciality1;
  final String speciality2;
  final double fee;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String username;
  final String avatar;
  final bool isMember;
  final String code;
  final String companyName;
  final String hangyeCode;
  final String hangye;
  int view;
  int likes;
  int collect;
  int comment;
  bool isCollect;
  bool isLike;
  bool isView;

  ToolConsultDetail({
    required this.id,
    required this.userId,
    required this.speciality1,
    required this.speciality2,
    required this.fee,
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.avatar,
    required this.isMember,
    required this.code,
    required this.companyName,
    required this.hangyeCode,
    required this.hangye,
    required this.view,
    required this.likes,
    required this.collect,
    required this.comment,
    required this.isCollect,
    required this.isLike,
    required this.isView,
  });

  factory ToolConsultDetail.fromMap(Map<String, dynamic> json) =>
      ToolConsultDetail(
        id: json["id"],
        userId: json["userId"],
        speciality1: json["speciality1"],
        speciality2: json["speciality2"],
        fee: json["fee"] / 100.0,
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        avatar: json["avatar"],
        isMember: json["isMember"],
        code: json["code"],
        companyName: json["companyName"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        view: json["view"],
        likes: json["likes"],
        collect: json["collect"],
        comment: json["comment"],
        isCollect: json["isCollect"],
        isLike: json["isLike"],
        isView: json["isView"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "speciality1": speciality1,
        "speciality2": speciality2,
        "fee": fee,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "username": username,
        "avatar": avatar,
        "isMember": isMember,
        "code": code,
        "companyName": companyName,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "view": view,
        "likes": likes,
        "collect": collect,
        "comment": comment,
        "isCollect": isCollect,
        "isLike": isLike,
        "isView": isView,
      };
}

ToolConsultListResponse toolConsultListResponseFromMap(String str) =>
    ToolConsultListResponse.fromMap(json.decode(str));

String toolConsultListResponseToMap(ToolConsultListResponse data) =>
    json.encode(data.toMap());

class ToolConsultListResponse {
  final int code;
  final List<ToolConsultDetail> data;
  final String msg;
  final int total;

  ToolConsultListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory ToolConsultListResponse.fromMap(Map<String, dynamic> json) =>
      ToolConsultListResponse(
        code: json["code"],
        data: List<ToolConsultDetail>.from(
            json["data"].map((x) => ToolConsultDetail.fromMap(x))),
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
