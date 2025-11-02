import 'dart:convert';

import 'CommenEnumTypes.dart';

enum ApproveStatusType {
  wait("wait", "邀请中"),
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

InviteOrgWaitResponse businessOrgWaitResponseFromMap(String str) =>
    InviteOrgWaitResponse.fromMap(json.decode(str));

String businessOrgWaitResponseToMap(InviteOrgWaitResponse data) =>
    json.encode(data.toMap());

class InviteOrgWaitResponse {
  final int code;
  final List<InviteOrgWait> data;
  final String msg;
  final int total;

  InviteOrgWaitResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory InviteOrgWaitResponse.fromMap(Map<String, dynamic> json) =>
      InviteOrgWaitResponse(
        code: json["code"],
        data: List<InviteOrgWait>.from(
            json["data"].map((x) => InviteOrgWait.fromMap(x))),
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

class InviteOrgWait {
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
  final String approveUserId;
  final String inviteUserId;
  final String inviteUsername;
  final ApproveStatusType inviteStatus;
  final String inviteAvatar;
  final String inviteCompanyName;
  final String inviteZhiwei;
  final bool isMember;

  InviteOrgWait(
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
      required this.approveUserId,
      required this.inviteUserId,
      required this.inviteUsername,
      required this.inviteStatus,
      required this.inviteAvatar,
      required this.inviteCompanyName,
      required this.inviteZhiwei,
      required this.isMember});

  factory InviteOrgWait.fromMap(Map<String, dynamic> json) => InviteOrgWait(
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
        approveUserId: json["approveUserId"] ?? "",
        inviteUserId: json["inviteUserId"] ?? "",
        inviteUsername: json["inviteUsername"] ?? "",
        inviteStatus: json["inviteStatus"] == null
            ? ApproveStatusType.unknown
            : ApproveStatusType.getType(json["inviteStatus"]),
        inviteAvatar: json["inviteAvatar"] ?? "",
        inviteCompanyName: json["inviteCompanyName"] ?? "",
        inviteZhiwei: json["inviteZhiwei"] ?? "",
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
        "inviteUserId": inviteUserId,
        "inviteUsername": inviteUsername,
        "inviteStatus": inviteStatus.status,
        "isMember": isMember,
      };
}
