// To parse this JSON data, do
//
//     final businessOrgWaitResponse = businessOrgWaitResponseFromMap(jsonString);

import 'dart:convert';

import 'CommenEnumTypes.dart';

enum ApproveStatusType {
  wait("wait", "申请中"),
  audit("audit", "已加入"),
  reject("reject", "被拒绝"),
  unknown("unknown", '未知');

  const ApproveStatusType(this.status, this.value);

  final String status;

  final String value;
  static ApproveStatusType getTypeByTitle(String title) =>
      ApproveStatusType.values.firstWhere((activity) => activity.name == title,
          orElse: () => ApproveStatusType.unknown);

  static ApproveStatusType getType(String status) => ApproveStatusType.values
      .firstWhere((activity) => activity.status == status,
          orElse: () => ApproveStatusType.unknown);

  static String getValue(String status) => ApproveStatusType.values
      .firstWhere((activity) => activity.status == status,
          orElse: () => ApproveStatusType.unknown)
      .value;
}

BusinessOrgWaitResponse businessOrgWaitResponseFromMap(String str) =>
    BusinessOrgWaitResponse.fromMap(json.decode(str));

String businessOrgWaitResponseToMap(BusinessOrgWaitResponse data) =>
    json.encode(data.toMap());

class BusinessOrgWaitResponse {
  final int code;
  final List<BusinessOrgWait> data;
  final String msg;
  final int total;

  BusinessOrgWaitResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory BusinessOrgWaitResponse.fromMap(Map<String, dynamic> json) =>
      BusinessOrgWaitResponse(
        code: json["code"],
        data: List<BusinessOrgWait>.from(
            json["data"].map((x) => BusinessOrgWait.fromMap(x))),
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

class BusinessOrgWait {
  final String id;
  final String userId;
  final String muban;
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
  final DateTime createdAt;
  final DateTime updatedAt;
  final String approveId;
  final String approveUserId;
  final String approveUsername;
  final ApproveStatusType approveStatus;

  final int score;
  final int view;
  final int likes;
  final int follow;

  final String approveAvatar;

  final String approveCompanyName;
  final String approveZhiwei;

  final bool isMember;

  BusinessOrgWait(
      {required this.id,
      required this.userId,
      required this.muban,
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
      required this.createdAt,
      required this.updatedAt,
      required this.approveId,
      required this.approveUserId,
      required this.approveUsername,
      required this.approveStatus,
      required this.score,
      required this.view,
      required this.likes,
      required this.follow,
      required this.approveAvatar,
      required this.approveCompanyName,
      required this.approveZhiwei,
      required this.isMember});

  factory BusinessOrgWait.fromMap(Map<String, dynamic> json) => BusinessOrgWait(
        id: json["id"],
        userId: json["userId"] ?? "",
        muban: json["muban"] ?? "",
        color: json["color"] ?? "",
        orgType: json["orgType"] ?? "",
        province: json["province"] ?? "",
        city: json["city"] ?? "",
        area: json["area"] ?? "",
        address: json["address"] ?? "",
        logo: json["logo"],
        orgName: json["orgName"],
        keyword: json["keyword"],
        tel: json["tel"],
        wechat: json["wechat"],
        feeType: json["feeType"],
        fee: json["fee"] == null ? 0 : json["fee"] / 100,
        orgKind: OrgKindType.getType(json["orgKind"]),
        companyLicense: json["companyLicense"] ?? "",
        companySignature: json["companySignature"] ?? "",
        member: json["member"],
        isAudited: json["isAudited"] ?? false,
        auditorId: json["auditorId"] ?? "",
        isDeleted: json["isDeleted"] ?? false,
        createdAt: json["createdAt"] == null
            ? DateTime.now()
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? DateTime.now()
            : DateTime.parse(json["updatedAt"]),
        approveId: json["approveId"] ?? "",
        approveUserId: json["approveUserId"] ?? "",
        approveUsername: json["approveUsername"] ?? "",
        approveStatus: json["approveStatus"] == null
            ? ApproveStatusType.unknown
            : ApproveStatusType.getType(json["approveStatus"]),
        score: json["score"],
        view: json["view"],
        likes: json["likes"] ?? 0,
        follow: json["follow"],
        approveAvatar: json["approveAvatar"] ?? "",
        approveCompanyName: json["approveCompanyName"] ?? "",
        approveZhiwei: json["approveZhiwei"] ?? "",
        isMember: json["isMember"] ?? false,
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
        "approveUserId": approveUserId,
        "approveUsername": approveUsername,
        "approveStatus": approveStatus.status,
      };
}
