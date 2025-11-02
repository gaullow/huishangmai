// To parse this JSON data, do
//
//     final creatDynamicModel = creatDynamicModelFromMap(jsonString);

import 'dart:convert';

CreatDynamicModel creatDynamicModelFromMap(String str) =>
    CreatDynamicModel.fromMap(json.decode(str));

String creatDynamicModelToMap(CreatDynamicModel data) =>
    json.encode(data.toMap());

class CreatDynamicModel {
  CreatDynamicModel({
    this.id,
    this.content,
    this.photos,
    this.pubQuantity,
    this.pubMoney,
    this.viewIncome,
    this.payment = "",
  });

  String? id;
  String? content;
  String? photos;
  int? pubQuantity;
  double? pubMoney;
  double? viewIncome;
  String payment;

  factory CreatDynamicModel.fromMap(Map<String, dynamic> json) =>
      CreatDynamicModel(
        id: json["id"],
        content: json["content"],
        photos: json["photos"],
        pubQuantity: json["pubQuantity"],
        pubMoney: json["pubMoney"],
        viewIncome: json["viewIncome"],
        payment: json["payment"],
      );

  Map<String, dynamic> toNetMap() {
    Map<String, dynamic> netPap = {};
    if (id != null) {
      netPap["id"] = id;
    }
    if (content != null) {
      netPap["content"] = content;
    }
    if (photos != null) {
      netPap["photos"] = photos;
    }
    if (pubQuantity != null) {
      netPap["pubQuantity"] = pubQuantity;
    }
    if (pubMoney != null) {
      netPap["pubMoney"] = pubMoney == null ? null : (pubMoney! * 100).toInt();
    }
    if (viewIncome != null) {
      netPap["viewIncome"] =
          viewIncome == null ? null : (viewIncome! * 100).toInt();
    }
    netPap["payment"] = payment;
    return netPap;
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "content": content,
        "photos": photos,
        "pubQuantity": pubQuantity == null ? 0 : pubQuantity,
        "pubMoney": pubMoney == null ? 0 : pubMoney! * 100,
        "viewIncome": viewIncome == null ? 0 : (viewIncome! * 100).toInt(),
        "payment": payment,
      };
}
