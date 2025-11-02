import 'package:flutter/cupertino.dart';
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/model/RtcGift.dart';

enum MetaType {
  // 信息
  messageTypeInfo,
  // 在线数量
  messageTypeOnline,

  // 连麦默认关闭状态
  audienceMicOffline,
  // 发起连麦请求
  audienceMicRequest,
  // 取消连麦请求
  audienceMicCancel,
  // 接受连麦请求
  broadcasterMicAccept,
  // 拒绝连接请求
  broadcasterMicRefuse,
  // 加入连麦
  audienceMicJoin,
  // 关闭连麦
  connectMicClose,

  // 发起pk请求
  pkRequest,
  // 接受pk请求
  pkAccept,
  // 加入pk
  pkConnect,
  // 关闭pk
  pkClose,

  // 点赞
  audienceLike,
  // 发送礼物
  audienceGiftSend,
}

class RtcMetaData {
  MetaType metaType;
  UserData user;
  int? streamId;

  RtcMetaData({required this.user, required this.metaType, this.streamId});
}

class RtcMetaDataGift {
  String? username;
  RtcGiftItem? gift;

  RtcMetaDataGift({this.username, this.gift});

  RtcMetaDataGift.fromMap(Map<String, dynamic> json) {
    username = json['username'];
    gift = json['gift'] != null ? RtcGiftItem.fromMap(json['gift']) : null;
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['username'] = username;
    if (gift != null) {
      data['user'] = gift!.toMap();
    }
    return data;
  }
}

class RtcMicType {
  int status;
  IconData icon;
  MetaType metaType;

  RtcMicType(
      {required this.status, required this.icon, required this.metaType});
}
