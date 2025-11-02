// To parse this JSON data, do
//
//     final loginResponse = loginResponseFromMap(jsonString);

import 'dart:convert';

LoginResponse loginResponseFromMap(String str) =>
    LoginResponse.fromMap(json.decode(str));

String loginResponseToMap(LoginResponse data) => json.encode(data.toMap());

class LoginResponse {
  LoginResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  final int code;
  final UserData data;
  final String msg;

  factory LoginResponse.fromMap(Map<String, dynamic> json) => LoginResponse(
        code: json["code"],
        data: UserData.fromMap(json["data"]),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": data.toMap(),
        "msg": msg,
      };
}

class UserData {
  UserData({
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
    required this.createdAt,
    required this.updatedAt,
    required this.token,
    required this.shareId,
  });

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
  final DateTime createdAt;
  final DateTime updatedAt;
  final String token;
  final String shareId;

  bool get isLogin => token.isNotEmpty;

  factory UserData.fromMap(Map<String, dynamic> json) => UserData(
        id: json["id"] ?? "",
        platform: json["platform"] ?? "",
        code: json["code"] ?? "",
        enabled: json["enabled"] ?? false,
        password: json["password"] ?? "",
        username: json["username"] ?? "",
        openid: json["openid"] ?? "",
        phone: json["phone"] ?? "",
        nickName: json["nickName"] ?? "",
        avatar: json["avatar"] ?? "",
        isCard: json["isCard"] ?? false,
        isMember: json["isMember"] ?? false,
        role: json["role"] ?? "",
        createdAt: DateTime.parse(json["createdAt"] ?? "1900"),
        updatedAt: DateTime.parse(json["updatedAt"] ?? "1900"),
        token: json["token"] ?? "",
        shareId: json["shareId"] ?? "",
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
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "token": token,
        "shareId": shareId,
      };
}
