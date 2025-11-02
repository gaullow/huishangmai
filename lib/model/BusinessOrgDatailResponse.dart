// To parse this JSON data, do
//
//     final businessOrgDatailResponse = businessOrgDatailResponseFromMap(jsonString);

import 'dart:convert';

import 'CommenEnumTypes.dart';

BusinessOrgDatailResponse businessOrgDatailResponseFromMap(String str) =>
    BusinessOrgDatailResponse.fromMap(json.decode(str));

String businessOrgDatailResponseToMap(BusinessOrgDatailResponse data) =>
    json.encode(data.toMap());

class BusinessOrgDatailResponse {
  BusinessOrgDatailResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  final int code;
  final BusinessOrgDatail data;
  final String msg;

  factory BusinessOrgDatailResponse.fromMap(Map<String, dynamic> json) =>
      BusinessOrgDatailResponse(
        code: json["code"],
        data: BusinessOrgDatail.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class BusinessOrgDatail {
  BusinessOrgDatail({
    required this.id,
    required this.userId,
    required this.muban,
    required this.isMuban,
    required this.color,
    required this.orgType,
    required this.province,
    required this.city,
    required this.area,
    required this.address,
    required this.logo,
    required this.orgName,
    required this.keyword,
    required this.tel,
    required this.wechat,
    required this.feeType,
    required this.fee,
    required this.orgKind,
    required this.companyLicense,
    required this.companySignature,
    required this.member,
    required this.isAudited,
    required this.auditorId,
    required this.isDeleted,
    required this.score,
    required this.view,
    required this.likes,
    required this.follow,
    required this.createdAt,
    required this.updatedAt,
    required this.isLike,
    required this.isFollow,
    required this.isAllow,
    required this.level,
    required this.code,
  });

  final String id;
  final String userId;
  final String muban;
  final bool isMuban;
  final String color;
  final String orgType;
  final String province;
  final String city;
  final String area;
  final String address;
  final String logo;
  final String orgName;
  final String keyword;
  final String tel;
  final String wechat;
  final int feeType;
  final double fee;
  final OrgKindType orgKind;
  final String companyLicense;
  final String companySignature;
  final int member;
  final bool isAudited;
  final String auditorId;
  final bool isDeleted;
  final int score;
  final int view;
  int likes;
  int follow;
  final DateTime createdAt;
  final DateTime updatedAt;
  bool isLike;
  bool isFollow;
  final bool isAllow;
  final String code;

  ///9是群主，8是管理，0是普通成员，-1 游客
  final int level;

  factory BusinessOrgDatail.fromMap(Map<String, dynamic> json) =>
      BusinessOrgDatail(
        id: json["id"],
        userId: json["userId"],
        muban: json["muban"],
        isMuban: json["isMuban"],
        color: json["color"],
        orgType: json["orgType"],
        province: json["province"] ?? "",
        city: json["city"] ?? "",
        area: json["area"] ?? "",
        address: json["address"],
        logo: json["logo"],
        orgName: json["orgName"],
        keyword: json["keyword"],
        tel: json["tel"],
        wechat: json["wechat"],
        feeType: json["feeType"],
        fee: json["fee"] == null ? 0 : json["fee"] / 100,
        orgKind: OrgKindType.getType(json["orgKind"]),
        companyLicense: json["companyLicense"],
        companySignature: json["companySignature"],
        member: json["member"],
        isAudited: json["isAudited"],
        auditorId: json["auditorId"],
        isDeleted: json["isDeleted"],
        score: json["score"],
        view: json["view"],
        likes: json["likes"],
        follow: json["follow"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        isLike: json["isLike"],
        isFollow: json["isFollow"],
        isAllow: json["isAllow"],
        level: json["level"],
        code: json["code"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "muban": muban,
        "color": color,
        "orgType": orgType,
        "province": province,
        "city": city,
        "area": area,
        "address": address,
        "logo": logo,
        "orgName": orgName,
        "keyword": keyword,
        "tel": tel,
        "wechat": wechat,
        "feeType": feeType,
        "fee": fee,
        "orgKind": orgKind.number,
        "companyLicense": companyLicense,
        "companySignature": companySignature,
        "member": member,
        "isAudited": isAudited,
        "auditorId": auditorId,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "isMuban": isMuban,
        "score": score,
        "view": view,
        "likes": likes,
        "follow": follow,
        "isLike": isLike,
        "isFollow": isFollow,
        "isAllow": isAllow,
        "level": level,
      };
}
