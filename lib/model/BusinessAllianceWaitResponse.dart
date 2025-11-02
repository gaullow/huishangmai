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

BusinessAllianceWaitResponse businessOrgWaitResponseFromMap(String str) =>
    BusinessAllianceWaitResponse.fromMap(json.decode(str));

String businessOrgWaitResponseToMap(BusinessAllianceWaitResponse data) =>
    json.encode(data.toMap());

class BusinessAllianceWaitResponse {
  final int code;
  final List<BusinessAllianceWait> data;
  final String msg;
  final int total;

  BusinessAllianceWaitResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory BusinessAllianceWaitResponse.fromMap(Map<String, dynamic> json) =>
      BusinessAllianceWaitResponse(
        code: json["code"],
        data: List<BusinessAllianceWait>.from(
            json["data"].map((x) => BusinessAllianceWait.fromMap(x))),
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

class BusinessAllianceWait {
  final String id;
  final String orglId;
  final String orglLogo;
  final String orglName;
  final String orglProvince;
  final String orglCity;
  final OrgKindType orglKind;
  final String orglKeyword;
  final String orgrId;
  final String orgrLogo;
  final String orgrName;
  final String orgrProvince;
  final String orgrCity;
  final OrgKindType orgrKind;
  final String orgrKeyword;
  final bool isMember;
  final String approveUserId;
  final String approveAvatar;
  final String approveUsername;
  final String approveCompanyName;
  final String approveZhiwei;
  final ApproveStatusType approveStatus;

  BusinessAllianceWait({
    required this.id,
    required this.orglId,
    required this.orglLogo,
    required this.orglName,
    required this.orglProvince,
    required this.orglCity,
    required this.orglKind,
    required this.orglKeyword,
    required this.orgrId,
    required this.orgrLogo,
    required this.orgrName,
    required this.orgrProvince,
    required this.orgrCity,
    required this.orgrKind,
    required this.orgrKeyword,
    required this.isMember,
    required this.approveUserId,
    required this.approveUsername,
    required this.approveStatus,
    required this.approveAvatar,
    required this.approveCompanyName,
    required this.approveZhiwei,
  });

  factory BusinessAllianceWait.fromMap(Map<String, dynamic> json) =>
      BusinessAllianceWait(
        id: json["id"],
        orglId: json["orglId"] ?? "",
        orglLogo: json["orglLogo"] ?? "",
        orglName: json["orglName"] ?? "",
        orglProvince: json["orglProvince"] ?? "",
        orglCity: json["orglCity"] ?? "",
        orglKind: OrgKindType.getType(json["orglKind"]),
        orglKeyword: json["orglKeyword"] ?? "",
        orgrId: json["orgrId"] ?? "",
        orgrLogo: json["orgrLogo"] ?? "",
        orgrName: json["orgrName"] ?? "",
        orgrProvince: json["orgrProvince"] ?? "",
        orgrCity: json["orgrCity"] ?? "",
        orgrKind: OrgKindType.getType(json["orgrKind"]),
        orgrKeyword: json["orgrKeyword"] ?? "",
        isMember: json["isMember"] ?? "",
        approveUserId: json["approveUserId"] ?? "",
        approveUsername: json["approveUsername"] ?? "",
        approveStatus: json["approveStatus"] == null
            ? ApproveStatusType.unknown
            : ApproveStatusType.getType(json["approveStatus"]),
        approveAvatar: json["approveAvatar"] ?? "",
        approveCompanyName: json["approveCompanyName"] ?? "",
        approveZhiwei: json["approveZhiwei"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "orglId": orglId,
        "orglLogo": orglLogo,
        "orglName": orglName,
        "orglProvince": orglProvince,
        "orglCity": orglCity,
        "orglKind": orglKind.number,
        "orglKeyword": orglKeyword,
        "orgrId": orgrId,
        "orgrLogo": orgrLogo,
        "orgrName": orgrName,
        "orgrProvince": orgrProvince,
        "orgrCity": orgrCity,
        "orgrKind": orgrKind.number,
        "orgrKeyword": orgrKeyword,
        "isMember": isMember,
        "approveUserId": approveUserId,
        "approveUsername": approveUsername,
        "approveAvatar": approveAvatar,
        "approveCompanyName": approveCompanyName,
        "approveZhiwei": approveZhiwei,
        "approveStatus": approveStatus.status,
      };
}
