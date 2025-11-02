// To parse this JSON data, do
//
//     final sendInformationModel = sendInformationModelFromMap(jsonString);

import 'dart:convert';

SendInformationModel sendInformationModelFromMap(String str) =>
    SendInformationModel.fromMap(json.decode(str));

String sendInformationModelToMap(SendInformationModel data) =>
    json.encode(data.toMap());

class SendInformationModel {
  String? placeId;
  String? section;
  String? placeType;
  String? placeTypeName;
  String? acreage;
  String? acreageName;
  String? province;
  String? city;
  String? area;
  String? title;
  String? content;

  SendInformationModel({
    this.placeId,
    this.section = "请选择",
    this.placeType,
    this.placeTypeName = "请选择",
    this.acreage,
    this.acreageName = "请选择",
    this.province = "请选择",
    this.city = "",
    this.area = "",
    this.title = "",
    this.content = "",
  });

  factory SendInformationModel.fromMap(Map<String, dynamic> json) =>
      SendInformationModel(
        placeId: json["placeId"],
        section: json["section"],
        placeType: json["placeType"],
        acreage: json["acreage"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        title: json["title"],
        content: json["content"],
      );

  Map<String, dynamic> toMap() => {
        "placeId": placeId,
        "section": section == "场地求租求购" ? "ask" : "rent",
        "placeType": placeType,
        "acreage": acreage,
        "province": province,
        "city": city,
        "area": area,
        "title": title,
        "content": content,
      };
}
