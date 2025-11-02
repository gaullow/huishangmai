// To parse this JSON data, do
//
//     final creatAdModel = creatAdModelFromMap(jsonString);

import 'dart:convert';

CreatAdModelResponse creatAdModelResponseFromMap(String str) =>
    CreatAdModelResponse.fromMap(json.decode(str));

String creatAdModelResponseToMap(CreatAdModelResponse data) =>
    json.encode(data.toMap());

class CreatAdModelResponse {
  CreatAdModelResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  final int code;
  final List<CreatAdModel> data;
  final String msg;
  final int total;

  factory CreatAdModelResponse.fromMap(Map<String, dynamic> json) =>
      CreatAdModelResponse(
        code: json["code"],
        data: List<CreatAdModel>.from(
            json["data"].map((x) => CreatAdModel.fromMap(x))),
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

CreatAdModel creatAdModelFromMap(String str) =>
    CreatAdModel.fromMap(json.decode(str));

String creatAdModelToMap(CreatAdModel data) => json.encode(data.toMap());

enum ADStatusType {
  draft(1, "draft"),
  create(2, "create"),
  wait(3, "wait"),
  audit(4, "audit"),
  reject(5, "reject"),
  unknown(-1, 'unknown');

  const ADStatusType(this.number, this.value);

  final int number;

  final String value;
  static ADStatusType getTypeByTitle(String title) =>
      ADStatusType.values.firstWhere((activity) => activity.name == title,
          orElse: () => ADStatusType.unknown);

  static ADStatusType getType(int number) =>
      ADStatusType.values.firstWhere((activity) => activity.number == number,
          orElse: () => ADStatusType.unknown);

  static String getValue(int number) => ADStatusType.values
      .firstWhere((activity) => activity.number == number,
          orElse: () => ADStatusType.unknown)
      .value;
}

class CreatAdModel {
  CreatAdModel({
    this.id,
    this.province,
    this.city,
    this.area,
    this.orgType,
    this.hangye,
    this.hangyeCode,
    this.title,
    this.duration = 10,
    this.video,
    this.content,
    this.photos,
    this.pubQuantity,
    this.pubMoney,
    this.viewIncome,
    this.payment = "wechat",
    this.isAllAddress = false,
    this.isAllGroup = false,
    this.isAllIndustry = false,
    this.adCoverType = 1,
    this.status,
    this.auditorId,
    this.remark,
    this.createdAt,
    this.updatedAt,
    this.username,
    this.isViewed,
    this.view,
    this.collect,
    this.isCollect,
    this.userId,
    this.avatar,
    this.no,
  });

  String? id;
  String? province;
  String? city;
  String? area;
  String? orgType;
  String? hangye;
  String? hangyeCode;
  String? title;
  int? duration;
  String? video;
  String? content;
  String? photos;
  int? pubQuantity;
  double? pubMoney;
  double? viewIncome;
  String? payment;
  bool? isAllAddress;
  bool? isAllGroup;
  bool? isAllIndustry;
  int? adCoverType;
  ADStatusType? status;
  String? auditorId;
  String? remark;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? username;
  bool? isViewed;
  int? view;
  int? collect;
  bool? isCollect;
  String? userId;
  String? avatar;
  String? no;

  factory CreatAdModel.fromMap(Map<String, dynamic> json) => CreatAdModel(
        id: json["id"],
        province: json["province"],
        city: json["city"],
        area: json["area"],
        orgType: json["orgIds"],
        hangyeCode: json["hangyeCode"],
        title: json["title"],
        duration: json["duration"],
        video: json["video"],
        content: json["content"],
        photos: json["photos"],
        pubQuantity: json["pubQuantity"],
        pubMoney: (json["pubMoney"] as int).toDouble(),
        viewIncome: (json["viewIncome"] as int).toDouble(),
        payment: json["payment"],
        status: ADStatusType.getTypeByTitle(json["status"]),
        auditorId: json["auditorId"],
        remark: json["remark"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        username: json["username"],
        isViewed: json["isViewed"] ?? false,
        view: json["view"],
        collect: json["collect"],
        isCollect: json["isCollect"] ?? false,
        userId: json["userId"],
        avatar: json["avatar"],
        no: json["no"],
      );
  Map<String, dynamic> toNetMap() {
    Map<String, dynamic> netPap = {};
    if (id != null) {
      netPap["id"] = id;
    }
    if (province != null) {
      netPap["province"] = province;
    }
    if (city != null) {
      netPap["city"] = city;
    }
    if (area != null) {
      netPap["area"] = area;
    }
    if (orgType != null) {
      netPap["orgType"] = orgType;
    }
    if (hangyeCode != null) {
      netPap["hangyeCode"] = hangyeCode;
    }
    if (title != null) {
      netPap["title"] = title;
    }
    if (duration != null) {
      netPap["duration"] = duration;
    }
    if (video != null) {
      netPap["video"] = video;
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
    if (payment != null) {
      netPap["payment"] = payment;
    }
    return netPap;
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "province": province,
        "city": city,
        "area": area,
        "orgIds": orgType,
        "hangyeCode": hangyeCode,
        "title": title,
        "duration": duration,
        "video": video,
        "content": content,
        "photos": photos,
        "pubQuantity": pubQuantity,
        "pubMoney": pubMoney == null ? null : (pubMoney! * 100).toInt(),
        "viewIncome": viewIncome == null ? null : (viewIncome! * 100).toInt(),
        "payment": payment,
        "status": status,
        "auditorId": auditorId,
        "remark": remark,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "username": username,
        "isViewed": isViewed,
        "view": view,
        "collect": collect,
        "isCollect": isCollect,
        "no": no,
      };
}
