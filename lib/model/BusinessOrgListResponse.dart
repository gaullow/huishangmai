// To parse this JSON data, do
//
//     final businessOrgListResponse = businessOrgListResponseFromMap(jsonString);

import 'dart:convert';

import 'package:get/get.dart';

import 'CommenEnumTypes.dart';

enum OrgType {
  commerce(0, "商会"),
  association(1, "协会"),
  unknown(-1, '');

  const OrgType(this.number, this.value);

  final int number;

  final String value;
  static OrgType getTypeByTitle(String title) =>
      OrgType.values.firstWhere((activity) => activity.name == title,
          orElse: () => OrgType.unknown);

  static OrgType getType(int number) =>
      OrgType.values.firstWhere((activity) => activity.number == number,
          orElse: () => OrgType.unknown);

  static String getValue(int number) => OrgType.values
      .firstWhere((activity) => activity.number == number,
          orElse: () => OrgType.unknown)
      .value;
}

BusinessOrgListResponse businessOrgListResponseFromMap(String str) =>
    BusinessOrgListResponse.fromMap(json.decode(str));

String businessOrgListResponseToMap(BusinessOrgListResponse data) =>
    json.encode(data.toMap());

class BusinessOrgListResponse {
  BusinessOrgListResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<BusinessOrg> data;
  final String msg;
  final int total;

  factory BusinessOrgListResponse.fromMap(Map<String, dynamic> json) =>
      BusinessOrgListResponse(
        code: json["code"],
        data: List<BusinessOrg>.from(
            json["data"].map((x) => BusinessOrg.fromMap(x))),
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

class BusinessOrg {
  BusinessOrg({
    required this.id,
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
    required this.member,
    required this.score,
    required this.isFollow,
    this.didSelect,
  });
  final String id;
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
  final FeeType feeType;
  final double fee;

  final OrgKindType orgKind;
  final int member;
  final int score;
  Rx<bool> isFollow;

  Rx<bool>? didSelect;

  factory BusinessOrg.fromMap(Map<String, dynamic> json) => BusinessOrg(
      id: json["id"],
      muban: json["muban"],
      isMuban: json["isMuban"],
      color: json["color"],
      orgType: json["orgType"],
      province: json["province"],
      city: json["city"],
      area: json["area"],
      address: json["address"],
      logo: json["logo"],
      orgName: json["orgName"],
      keyword: json["keyword"],
      tel: json["tel"],
      wechat: json["wechat"],
      feeType: FeeType.getType(json["feeType"]),
      fee: json["fee"] == null ? 0 : json["fee"] / 100,
      orgKind: OrgKindType.getType(json["orgKind"]),
      member: json["member"],
      score: json["score"],
      isFollow:
          json["isFollow"] == null ? false.obs : Rx<bool>(json["isFollow"]),
      didSelect: Rx<bool>(false));

  Map<String, dynamic> toMap() => {
        "id": id,
        "muban": muban,
        "isMuban": isMuban,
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
        "feeType": feeType.number,
        "orgKind": orgKind.number,
        "member": member,
        "score": score,
        "isFollow": isFollow,
      };
}
