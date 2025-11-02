// To parse this JSON data, do
//
//     final userSearchPhoneResponse = userSearchPhoneResponseFromMap(jsonString);

import 'dart:convert';

UserSearchPhoneResponse userSearchPhoneResponseFromMap(String str) =>
    UserSearchPhoneResponse.fromMap(json.decode(str));

String userSearchPhoneResponseToMap(UserSearchPhoneResponse data) =>
    json.encode(data.toMap());

class UserSearchPhoneResponse {
  final int code;
  final List<UserSearchPhone> data;
  final String msg;

  UserSearchPhoneResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory UserSearchPhoneResponse.fromMap(Map<String, dynamic> json) =>
      UserSearchPhoneResponse(
        code: json["code"],
        data: List<UserSearchPhone>.from(
            json["data"].map((x) => UserSearchPhone.fromMap(x))),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
        "msg": msg,
      };
}

class UserSearchPhone {
  final String id;
  final String code;
  final String username;
  final String avatar;
  final String openid;
  final String phone;
  final bool isFriend;

  UserSearchPhone({
    required this.id,
    required this.code,
    required this.username,
    required this.avatar,
    required this.openid,
    required this.phone,
    required this.isFriend,
  });

  factory UserSearchPhone.fromMap(Map<String, dynamic>? json) {
    if (json != null) {
      return UserSearchPhone(
        id: json["id"],
        code: json["code"],
        username: json["username"],
        avatar: json["avatar"],
        openid: json["openid"],
        phone: json["phone"],
        isFriend: json["isFriend"],
      );
    }
    return UserSearchPhone(
      id: "",
      code: "",
      username: "",
      avatar: "",
      openid: "",
      phone: "",
      isFriend: false,
    );
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "code": code,
        "username": username,
        "avatar": avatar,
        "openid": openid,
        "phone": phone,
        "isFriend": isFriend,
      };
}
