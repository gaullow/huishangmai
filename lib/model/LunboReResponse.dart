// To parse this JSON data, do
//
//     final lunboReResponse = lunboReResponseFromMap(jsonString);

import 'dart:convert';

LunboReResponse lunboReResponseFromMap(String str) =>
    LunboReResponse.fromMap(json.decode(str));

String lunboReResponseToMap(LunboReResponse data) => json.encode(data.toMap());

class LunboReResponse {
  LunboReResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<LunBo> data;
  final String msg;
  final int total;

  factory LunboReResponse.fromMap(Map<String, dynamic> json) => LunboReResponse(
        code: json["code"],
        data: List<LunBo>.from(json["data"].map((x) => LunBo.fromMap(x))),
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

class LunBo {
  LunBo({
    required this.id,
    required this.targetType,
    required this.image,
    required this.link,
    required this.score,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String targetType;
  final String image;
  final String link;
  final int score;
  final int createdAt;
  final int updatedAt;

  factory LunBo.fromMap(Map<String, dynamic> json) => LunBo(
        id: json["id"],
        targetType: json["targetType"],
        image: json["image"],
        link: json["link"] ?? "",
        score: json["score"] ?? 0,
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "targetType": targetType,
        "image": image,
        "link": link,
        "score": score,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
      };
}
