// To parse this JSON data, do
//
//     final friendWaitResponse = friendWaitResponseFromMap(jsonString);

import 'dart:convert';

import 'package:hsm/common/BaseState.dart';

FriendWaitResponse friendWaitResponseFromMap(String str) =>
    FriendWaitResponse.fromMap(json.decode(str));

String friendWaitResponseToMap(FriendWaitResponse data) =>
    json.encode(data.toMap());

class FriendWaitResponse {
  final int code;
  final List<FriendWait> data;
  final String msg;
  final int total;

  FriendWaitResponse({
    required this.code,
    required this.data,
    required this.msg,
    required this.total,
  });

  factory FriendWaitResponse.fromMap(Map<String, dynamic> json) =>
      FriendWaitResponse(
        code: json["code"],
        data: List<FriendWait>.from(
            json["data"].map((x) => FriendWait.fromMap(x))),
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

class FriendWait {
  final String id;
  final String platform;
  final String code;
  final bool enabled;
  final String password;
  final String username;
  final String openid;
  final String phone;
  final String nickName;
  final String avatar;
  final String role;
  final bool isCard;
  final bool isMember;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String approveId;
  final String approveUserId;
  final String approveUsername;
  final String approveAvatar;
  final String approveStatus;
  final String approveZhiwei;
  final String approveCompanyName;
  final bool approveIsMember;

  final String zhiwei;
  final String companyName;

  String get showAvatar => !isMe ? approveAvatar : avatar;
  String get showUsername => !isMe ? approveUsername : username;
  String get showZhiwei => !isMe ? approveZhiwei : zhiwei;
  String get showCompanyName => !isMe ? approveCompanyName : companyName;
  String get showId => !isMe ? approveUserId : id;
  bool get showIsMember => !isMe ? approveIsMember : isMember;
  bool get isMe => approveUserId == globalUserData?.id;

  FriendWait({
    required this.id,
    required this.platform,
    required this.code,
    required this.enabled,
    required this.password,
    required this.username,
    required this.openid,
    required this.phone,
    required this.nickName,
    required this.avatar,
    required this.role,
    required this.isCard,
    required this.isMember,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.approveId,
    required this.approveUserId,
    required this.approveUsername,
    required this.approveAvatar,
    required this.approveStatus,
    required this.zhiwei,
    required this.companyName,
    required this.approveZhiwei,
    required this.approveCompanyName,
    required this.approveIsMember,
  });

  factory FriendWait.fromMap(Map<String, dynamic> json) => FriendWait(
        id: json["id"],
        platform: json["platform"],
        code: json["code"],
        enabled: json["enabled"],
        password: json["password"],
        username: json["username"],
        openid: json["openid"],
        phone: json["phone"],
        nickName: json["nickName"],
        avatar: json["avatar"],
        role: json["role"],
        isCard: json["isCard"],
        isMember: json["isMember"],
        isDeleted: json["isDeleted"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        approveId: json["approveId"],
        approveUserId: json["approveUserId"],
        approveUsername: json["approveUsername"],
        approveAvatar: json["approveAvatar"],
        approveStatus: json["approveStatus"],
        zhiwei: json["zhiwei"],
        companyName: json["companyName"],
        approveZhiwei: json["approveZhiwei"],
        approveCompanyName: json["approveCompanyName"],
        approveIsMember: json["approveIsMember"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "platform": platform,
        "code": code,
        "enabled": enabled,
        "password": password,
        "username": username,
        "openid": openid,
        "phone": phone,
        "nickName": nickName,
        "avatar": avatar,
        "role": role,
        "isCard": isCard,
        "isMember": isMember,
        "isDeleted": isDeleted,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "approveUserId": approveUserId,
        "approveUsername": approveUsername,
        "approveAvatar": approveAvatar,
        "approveStatus": approveStatus,
        "zhiwei": zhiwei,
        "companyName": companyName,
      };
}
