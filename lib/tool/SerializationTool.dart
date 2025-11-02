import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:hsm/model/LoginResponse.dart';

class Serialization {
  static Serialization get instance => _;
  static final Serialization _ = Serialization._internal();
  static String userDataKey = "userDataKey";
  static String qiniuTokenKey = "qiniuTokenKey";
  static String firstRunKey = "firstRunKey";

  factory Serialization() {
    return _;
  }
  Serialization._internal();
  late GetStorage storage = GetStorage();
  static writeUser(UserData data) {
    instance.storage.write(userDataKey, jsonEncode(data.toMap()));
  }

  static UserData? readUser() {
    String? userDataJson = instance.storage.read(userDataKey);
    if (userDataJson == null || userDataJson.isEmpty) {
      return null;
    }
    return UserData.fromMap(jsonDecode(userDataJson));
  }

  static deleteUser() {
    instance.storage.remove(userDataKey);
  }

  static writeQiniuToken(Map<String, dynamic> data) {
    instance.storage.write(qiniuTokenKey, jsonEncode(data));
  }

  static Map<String, dynamic>? readQiniuToken() {
    String? tokenJson = instance.storage.read(qiniuTokenKey);
    if (tokenJson == null || tokenJson.isEmpty) {
      return null;
    }
    return jsonDecode(tokenJson);
  }

  static bool readFirstRun() {
    String? userDataJson = instance.storage.read(firstRunKey);
    if (userDataJson == null || userDataJson.isEmpty) {
      return true;
    }
    return false;
  }

  static writeFirstRun() {
    instance.storage.write(firstRunKey, "1");
  }
}
