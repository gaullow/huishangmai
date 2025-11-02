// To parse this JSON data, do
//
//     final creatVisitingCard = creatVisitingCardFromMap(jsonString);

import 'dart:convert';

CreatVisitingCard creatVisitingCardFromMap(String str) =>
    CreatVisitingCard.fromMap(json.decode(str));

String creatVisitingCardToMap(CreatVisitingCard data) =>
    json.encode(data.toMap());

class CreatVisitingCard {
  CreatVisitingCard({
    this.muban,
    this.isMuban,
    this.color = "#BB937A",
    this.avatar,
    this.username,
    this.zhiwei,
    this.companyName,
    this.hangyeCode,
    this.hangye,
    this.province = "全国",
    this.city = "",
    this.area = "",
    this.address,
    this.wxcode = "",
    this.video,
    this.content,
  });

  String? muban;
  bool? isMuban;
  String? color;
  String? avatar;
  String? username;
  String? wxcode;
  String? zhiwei;
  String? companyName;
  String? hangyeCode;
  String? hangye;
  String? province;
  String? city;
  String? area;
  String? address;
  String? video;
  String? content;

  factory CreatVisitingCard.fromMap(Map<String, dynamic> json) =>
      CreatVisitingCard(
        muban: json["muban"],
        color: json["color"],
        avatar: json["avatar"],
        username: json["username"],
        wxcode: json["wxcode"],
        zhiwei: json["zhiwei"],
        companyName: json["companyName"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        address: json["address"],
        isMuban: json["isMuban"],
        content: json["content"],
        video: json["video"],
      );

  Map<String, dynamic> toMap() => {
        "muban": muban,
        "color": color,
        "avatar": avatar,
        "username": username,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "province": province,
        "city": city,
        "area": area,
        "address": address,
        "wxcode": wxcode,
        "isMuban": isMuban,
        "content": content,
        "video": video,
      };
}
