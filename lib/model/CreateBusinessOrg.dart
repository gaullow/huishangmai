// To parse this JSON data, do
//
//     final createBusinessOrg = createBusinessOrgFromMap(jsonString);

import 'dart:convert';

CreateBusinessOrg createBusinessOrgFromMap(String str) =>
    CreateBusinessOrg.fromMap(json.decode(str));

String createBusinessOrgToMap(CreateBusinessOrg data) =>
    json.encode(data.toMap());

class CreateBusinessOrg {
  CreateBusinessOrg({
    this.id,
    this.muban,
    this.isMuban,
    this.color = "#BB937A",
    this.orgType,
    this.province,
    this.city = "全国",
    this.area,
    this.address,
    this.logo,
    this.orgName,
    this.keyword,
    this.tel,
    this.wechat,
    this.feeType = 0,
    this.fee = 0,
    this.orgKind = 0,
    this.companyLicense,
    this.companySignature,
    this.content,
    this.video,
  });

  String? id;
  String? muban;
  bool? isMuban;
  String? color;
  String? orgType;
  String? province;
  String? city;
  String? area;
  String? address;
  String? logo;
  String? orgName;
  String? keyword;
  String? tel;
  String? wechat;
  int? feeType;
  double? fee;
  int? orgKind;
  String? companyLicense;
  String? companySignature;
  String? content;
  String? video;

  factory CreateBusinessOrg.fromMap(Map<String, dynamic> json) =>
      CreateBusinessOrg(
        id: json["id"],
        muban: json["muban"],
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
        feeType: json["feeType"],
        fee: json["fee"],
        orgKind: json["orgKind"],
        companyLicense: json["companyLicense"],
        companySignature: json["companySignature"],
      );
  Map<String, dynamic> toMapNotNull() {
    Map<String, dynamic> map = toMap();
    if (id == null) {
      map.remove("id");
    }
    return map;
  }

  Map<String, dynamic> toMap() => {
        "id": id,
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
        "fee": fee! * 100,
        "orgKind": orgKind,
        "companyLicense": companyLicense,
        "companySignature": companySignature,
        "isMuban": isMuban,
      };
}
