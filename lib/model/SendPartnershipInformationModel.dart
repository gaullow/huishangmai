// To parse this JSON data, do
//
//     final sendPartnershipInformationModel = sendPartnershipInformationModelFromMap(jsonString);

import 'dart:convert';

SendPartnershipInformationModel sendPartnershipInformationModelFromMap(
        String str) =>
    SendPartnershipInformationModel.fromMap(json.decode(str));

String sendPartnershipInformationModelToMap(
        SendPartnershipInformationModel data) =>
    json.encode(data.toMap());

class SendPartnershipInformationModel {
  String? partnershipId;
  String? section;
  String? partnershipType;
  String? partnershipName;

  String? hangyeCode;
  String? hangye;
  String? advantage;
  String? advantageName;
  String? province;
  String? city;
  String? area;
  String? title;
  String? content;

  SendPartnershipInformationModel({
    this.partnershipId,
    this.section = "请选择",
    this.partnershipType = "",
    this.partnershipName = "请选择",
    this.hangyeCode = "0",
    this.hangye = "请选择",
    this.advantage = "01",
    this.advantageName = "请选择",
    this.province = "请选择",
    this.city = "",
    this.area = "",
    this.title = "",
    this.content = "",
  });

  factory SendPartnershipInformationModel.fromMap(Map<String, dynamic> json) =>
      SendPartnershipInformationModel(
        partnershipId: json["partnershipId"],
        section: json["section"],
        partnershipType: json["partnershipType"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        advantage: json["advantage"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        title: json["title"],
        content: json["content"],
      );

  Map<String, dynamic> toMap() => {
        "partnershipId": partnershipId,
        "section": section == "有优势寻项目" ? "project" : "partner",
        "partnershipType": partnershipType,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "advantage": advantage,
        "province": province,
        "city": city,
        "area": area,
        "title": title,
        "content": content,
      };
}
