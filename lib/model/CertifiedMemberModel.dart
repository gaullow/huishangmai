// To parse this JSON data, do
//
//     final certifiedMemberModel = certifiedMemberModelFromMap(jsonString);

import 'dart:convert';

CertifiedMemberModel certifiedMemberModelFromMap(String str) =>
    CertifiedMemberModel.fromMap(json.decode(str));

String certifiedMemberModelToMap(CertifiedMemberModel data) =>
    json.encode(data.toMap());

class CertifiedMemberModel {
  String? realName;
  String? certificateType;
  String? certificateNo;
  String? certificateFront;
  String? certificateBack;
  String? companyLicense;
  String? companySignature;
  String? payment;

  CertifiedMemberModel({
    this.realName = "",
    this.certificateType = "",
    this.certificateNo = "",
    this.certificateFront = "",
    this.certificateBack = "",
    this.companyLicense = "",
    this.companySignature = "",
    this.payment = "",
  });

  factory CertifiedMemberModel.fromMap(Map<String, dynamic> json) =>
      CertifiedMemberModel(
        realName: json["realName"],
        certificateType: json["certificateType"],
        certificateNo: json["certificateNo"],
        certificateFront: json["certificateFront"],
        certificateBack: json["certificateBack"],
        companyLicense: json["companyLicense"],
        companySignature: json["companySignature"],
        payment: json["payment"],
      );

  Map<String, dynamic> toMap() => {
        "realName": realName,
        "certificateType": certificateType,
        "certificateNo": certificateNo,
        "certificateFront": certificateFront,
        "certificateBack": certificateBack,
        "companyLicense": companyLicense,
        "companySignature": companySignature,
        "payment": payment,
      };
}
