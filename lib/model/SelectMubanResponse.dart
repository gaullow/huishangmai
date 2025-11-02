// To parse this JSON data, do
//
//     final selectMubanResponse = selectMubanResponseFromMap(jsonString);

import 'dart:convert';

SelectMubanResponse selectMubanResponseFromMap(String str) =>
    SelectMubanResponse.fromMap(json.decode(str));

String selectMubanResponseToMap(SelectMubanResponse data) =>
    json.encode(data.toMap());

class SelectMubanResponse {
  SelectMubanResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<SelectMuban> data;
  final String msg;
  final int total;

  factory SelectMubanResponse.fromMap(Map<String, dynamic> json) =>
      SelectMubanResponse(
        code: json["code"],
        data: List<SelectMuban>.from(
            json["data"].map((x) => SelectMuban.fromMap(x))),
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

class SelectMuban {
  SelectMuban({
    required this.id,
    required this.image,
  });

  final String id;
  final String image;

  factory SelectMuban.fromMap(Map<String, dynamic> json) => SelectMuban(
        id: json["id"],
        image: json["image"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "image": image,
      };
}
