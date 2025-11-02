// To parse this JSON data, do
//
//     final creatCardProductModel = creatCardProductModelFromMap(jsonString);

import 'dart:convert';

CreatCardProductResponse creatCardProductResponseFromMap(String str) =>
    CreatCardProductResponse.fromMap(json.decode(str));

String creatCardProductResponseToMap(CreatCardProductResponse data) =>
    json.encode(data.toMap());

class CreatCardProductResponse {
  final int code;
  final List<CreatCardProductModel> data;
  final String msg;
  final int total;

  CreatCardProductResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory CreatCardProductResponse.fromMap(Map<String, dynamic> json) =>
      CreatCardProductResponse(
        code: json["code"],
        data: List<CreatCardProductModel>.from(
            json["data"].map((x) => CreatCardProductModel.fromMap(x))),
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

CreatCardProductModel creatCardProductModelFromMap(String str) =>
    CreatCardProductModel.fromMap(json.decode(str));

String creatCardProductModelToMap(CreatCardProductModel data) =>
    json.encode(data.toMap());

class CreatCardProductModel {
  String? id;
  String? category;
  String? name;
  String? image;
  String? style;
  double? originalPrice;
  double? retailPrice;

  CreatCardProductModel({
    this.id,
    this.category = "",
    this.name = "",
    this.image = "",
    this.style = "",
    this.originalPrice = 0,
    this.retailPrice = 0,
  });

  factory CreatCardProductModel.fromMap(Map<String, dynamic> json) =>
      CreatCardProductModel(
        id: json["id"],
        category: json["category"],
        name: json["name"],
        image: json["image"],
        style: json["style"],
        originalPrice: json["originalPrice"] / 100.0,
        retailPrice: json["retailPrice"] / 100.0,
      );

  Map<String, dynamic> toMapNet() {
    Map<String, dynamic> netMap = toMap();
    if (id == null) {
      netMap.remove("id");
    }
    return netMap;
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "category": category,
        "name": name,
        "image": image,
        "style": style,
        "originalPrice": (originalPrice! * 100).toInt(),
        "retailPrice": (retailPrice! * 100).toInt(),
      };
}
