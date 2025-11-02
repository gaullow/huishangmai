// To parse this JSON data, do
//
//     final certifiedMemberModelResponse = certifiedMemberModelResponseFromMap(jsonString);

import 'dart:convert';

CertifiedMemberModelResponse certifiedMemberModelResponseFromMap(String str) =>
    CertifiedMemberModelResponse.fromMap(json.decode(str));

String certifiedMemberModelResponseToMap(CertifiedMemberModelResponse data) =>
    json.encode(data.toMap());

class CertifiedMemberModelResponse {
  final int code;
  final CertifiedMemberModelRes data;
  final String msg;

  CertifiedMemberModelResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory CertifiedMemberModelResponse.fromMap(Map<String, dynamic> json) =>
      CertifiedMemberModelResponse(
        code: json["code"],
        data: CertifiedMemberModelRes.CertifiedMemberModeRes(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class CertifiedMemberModelRes {
  final String id;
  final String userId;
  final String realName;
  final String certificateType;
  final String certificateNo;
  final String certificateFront;
  final String certificateBack;
  final String companyLicense;
  final String companySignature;
  final String payment;
  final bool isPayed;
  final DateTime expireTime;
  final String no;
  final DateTime createdAt;
  final DateTime updatedAt;

  CertifiedMemberModelRes({
    required this.id,
    required this.userId,
    required this.realName,
    required this.certificateType,
    required this.certificateNo,
    required this.certificateFront,
    required this.certificateBack,
    required this.companyLicense,
    required this.companySignature,
    required this.payment,
    required this.isPayed,
    required this.expireTime,
    required this.no,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CertifiedMemberModelRes.CertifiedMemberModeRes(
          Map<String, dynamic> json) =>
      CertifiedMemberModelRes(
        id: json["id"],
        userId: json["userId"],
        realName: json["realName"],
        certificateType: json["certificateType"],
        certificateNo: json["certificateNo"],
        certificateFront: json["certificateFront"],
        certificateBack: json["certificateBack"],
        companyLicense: json["companyLicense"],
        companySignature: json["companySignature"],
        payment: json["payment"],
        isPayed: json["isPayed"],
        expireTime: json["expireTime"] != null
            ? DateTime.fromMillisecondsSinceEpoch(json["expireTime"] * 1000)
            : DateTime.now(),
        no: json["no"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "realName": realName,
        "certificateType": certificateType,
        "certificateNo": certificateNo,
        "certificateFront": certificateFront,
        "certificateBack": certificateBack,
        "companyLicense": companyLicense,
        "companySignature": companySignature,
        "payment": payment,
        "isPayed": isPayed,
        "expireTime": expireTime,
        "no": no,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
