// To parse this JSON data, do
//
//     final visitingCardResponse = visitingCardResponseFromMap(jsonString);

import 'dart:convert';

VisitingCardResponse visitingCardResponseFromMap(String str) =>
    VisitingCardResponse.fromMap(json.decode(str));

String visitingCardResponseToMap(VisitingCardResponse data) =>
    json.encode(data.toMap());

class VisitingCardResponse {
  final int code;
  final VisitingCard data;
  final String msg;

  VisitingCardResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory VisitingCardResponse.fromMap(Map<String, dynamic> json) =>
      VisitingCardResponse(
        code: json["code"],
        data: VisitingCard.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class VisitingCard {
  final String id;
  final String userId;
  final String phone;
  final String muban;
  final bool isMuban;
  final String color;
  final String avatar;
  final String username;
  final String zhiwei;
  final String companyName;
  final String hangyeCode;
  final String hangye;
  final int hangyeUpdate;
  final String province;
  final String city;
  final String area;
  final String address;
  final String wxcode;
  final DateTime createdAt;
  final DateTime updatedAt;
  int view;
  int likes;
  int collect;
  bool isview;
  bool isLike;
  bool isCollect;
  final String code;
  final bool memberVerify;
  final String video;
  final String content;

  VisitingCard({
    required this.id,
    required this.userId,
    required this.phone,
    required this.muban,
    required this.isMuban,
    required this.color,
    required this.avatar,
    required this.username,
    required this.zhiwei,
    required this.companyName,
    required this.hangyeCode,
    required this.hangye,
    required this.hangyeUpdate,
    required this.province,
    required this.city,
    required this.area,
    required this.address,
    required this.wxcode,
    required this.createdAt,
    required this.updatedAt,
    required this.view,
    required this.likes,
    required this.collect,
    required this.isview,
    required this.isLike,
    required this.isCollect,
    required this.code,
    required this.memberVerify,
    required this.video,
    required this.content,
  });

  factory VisitingCard.fromMap(Map<String, dynamic> json) => VisitingCard(
        id: json["id"],
        userId: json["userId"],
        phone: json["phone"],
        muban: json["muban"],
        isMuban: json["isMuban"],
        color: json["color"],
        avatar: json["avatar"],
        username: json["username"],
        zhiwei: json["zhiwei"],
        companyName: json["companyName"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        hangyeUpdate: json["hangyeUpdate"],
        province: json["province"],
        city: json["city"] ?? "",
        area: json["area"] ?? "",
        address: json["address"] ?? "",
        wxcode: json["wxcode"] ?? "",
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        view: json["view"] ?? 0,
        likes: json["likes"] ?? 0,
        collect: json["collect"] ?? 0,
        isview: json["isview"] ?? false,
        isLike: json["isLike"] ?? false,
        isCollect: json["isCollect"] ?? false,
        code: json["code"] ?? "",
        memberVerify: json["memberVerify"] ?? false,
        video: json["video"],
        content: json["content"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "phone": phone,
        "muban": muban,
        "isMuban": isMuban,
        "color": color,
        "avatar": avatar,
        "username": username,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "hangyeUpdate": hangyeUpdate,
        "province": province,
        "city": city,
        "area": area,
        "address": address,
        "wxcode": wxcode,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "view": view,
        "likes": likes,
        "collect": collect,
        "isview": isview,
        "isLike": isLike,
        "isCollect": isCollect,
        "code": code,
        "memberVerify": memberVerify,
        "video": video,
        "content": content,
      };
}
