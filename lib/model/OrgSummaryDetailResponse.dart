// To parse this JSON data, do
//
//     final orgSummaryDetailResponse = orgSummaryDetailResponseFromMap(jsonString);

import 'dart:convert';

OrgSummaryDetailResponse orgSummaryDetailResponseFromMap(String str) =>
    OrgSummaryDetailResponse.fromMap(json.decode(str));

String orgSummaryDetailResponseToMap(OrgSummaryDetailResponse data) =>
    json.encode(data.toMap());

class OrgSummaryDetailResponse {
  final int code;
  final OrgSummaryDetail data;
  final String msg;

  OrgSummaryDetailResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory OrgSummaryDetailResponse.fromMap(Map<String, dynamic> json) =>
      OrgSummaryDetailResponse(
        code: json["code"],
        data: OrgSummaryDetail.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class OrgSummaryDetail {
  final String id;
  final String orgId;
  String? video;
  String? content;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrgSummaryDetail({
    required this.id,
    required this.orgId,
    this.video,
    this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrgSummaryDetail.fromMap(Map<String, dynamic> json) =>
      OrgSummaryDetail(
        id: json["id"],
        orgId: json["orgId"],
        video: json["video"],
        content: json["content"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "orgId": orgId,
        "video": video,
        "content": content,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
