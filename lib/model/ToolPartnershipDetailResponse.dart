// To parse this JSON data, do
//
//     final toolPartnershipDetailResponse = toolPartnershipDetailResponseFromMap(jsonString);

import 'dart:convert';

ToolPartnershipDetailResponse toolPartnershipDetailResponseFromMap(String str) => ToolPartnershipDetailResponse.fromMap(json.decode(str));

String toolPartnershipDetailResponseToMap(ToolPartnershipDetailResponse data) => json.encode(data.toMap());

class ToolPartnershipDetailResponse {
    final int code;
    final ToolPartnershipDetail data;
    final String msg;

    ToolPartnershipDetailResponse({
        required this.code,
        required this.data,
        required this.msg,
    });

    factory ToolPartnershipDetailResponse.fromMap(Map<String, dynamic> json) => ToolPartnershipDetailResponse(
        code: json["code"],
        data: ToolPartnershipDetail.fromMap(json["data"]),
        msg: json["msg"],
    );

    Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
    };
}

class ToolPartnershipDetail {
    final String id;
    final String userId;
    final String section;
    final String partnershipType;
    final String hangyeCode;
    final String hangye;
    final String advantage;
    final String province;
    final String city;
    final String area;
    final String title;
    final String content;
    final int view;
    final int likes;
    final int collect;
    final DateTime createdAt;
    final DateTime updatedAt;
    final String username;
    final String avatar;
    final bool isMember;
    final String code;
    final String companyName;
    final String zhiwei;
    final bool isCollect;
    final bool isLike;
    final bool isView;

    ToolPartnershipDetail({
        required this.id,
        required this.userId,
        required this.section,
        required this.partnershipType,
        required this.hangyeCode,
        required this.hangye,
        required this.advantage,
        required this.province,
        required this.city,
        required this.area,
        required this.title,
        required this.content,
        required this.view,
        required this.likes,
        required this.collect,
        required this.createdAt,
        required this.updatedAt,
        required this.username,
        required this.avatar,
        required this.isMember,
        required this.code,
        required this.companyName,
        required this.zhiwei,
        required this.isCollect,
        required this.isLike,
        required this.isView,
    });

    factory ToolPartnershipDetail.fromMap(Map<String, dynamic> json) => ToolPartnershipDetail(
        id: json["id"],
        userId: json["userId"],
        section: json["section"],
        partnershipType: json["partnershipType"],
        hangyeCode: json["hangyeCode"],
        hangye: json["hangye"],
        advantage: json["Advantage"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        title: json["title"],
        content: json["content"],
        view: json["view"],
        likes: json["likes"],
        collect: json["collect"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        avatar: json["avatar"],
        isMember: json["isMember"],
        code: json["code"],
        companyName: json["companyName"],
        zhiwei: json["zhiwei"],
        isCollect: json["isCollect"],
        isLike: json["isLike"],
        isView: json["isView"],
    );

    Map<String, dynamic> toMap() => {
        "id": id,
        "userId": userId,
        "section": section,
        "partnershipType": partnershipType,
        "hangyeCode": hangyeCode,
        "hangye": hangye,
        "Advantage": advantage,
        "province": province,
        "city": city,
        "area": area,
        "title": title,
        "content": content,
        "view": view,
        "likes": likes,
        "collect": collect,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "username": username,
        "avatar": avatar,
        "isMember": isMember,
        "code": code,
        "companyName": companyName,
        "zhiwei": zhiwei,
        "isCollect": isCollect,
        "isLike": isLike,
        "isView": isView,
    };
}
