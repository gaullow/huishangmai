class RtcTokenResponseEntity {
  int? code;
  RtcTokenItem? data;
  String? msg;

  RtcTokenResponseEntity({code, data, msg});

  RtcTokenResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    data = json['data'] != null ? RtcTokenItem.fromMap(json['data']) : null;
    msg = json['msg'];
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    if (this.data != null) {
      data['data'] = this.data!.toMap();
    }
    data['msg'] = msg;
    return data;
  }
}

class RtcTokenItem {
  String? token;
  int? uid;
  bool? isFollow;
  int? roomUid;
  String? roomUsername;
  String? roomAvatar;
  String? roomZhiwei;
  String? roomCompanyName;

  RtcTokenItem(
      {this.token,
      this.uid,
      this.isFollow,
      this.roomUid,
      this.roomUsername,
      this.roomAvatar,
      this.roomZhiwei,
      this.roomCompanyName});

  RtcTokenItem.fromMap(Map<String, dynamic> json) {
    token = json['token'];
    uid = json['uid'];
    isFollow = json['isFollow'];
    roomUid = json['roomUid'];
    roomUsername = json['roomUsername'];
    roomAvatar = json['roomAvatar'];
    roomZhiwei = json['roomZhiwei'];
    roomCompanyName = json['roomCompanyName'];
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['uid'] = uid;
    data['isFollow'] = isFollow;
    data['roomUid'] = roomUid;
    data['roomUsername'] = roomUsername;
    data['roomAvatar'] = roomAvatar;
    data['roomZhiwei'] = roomZhiwei;
    data['roomCompanyName'] = roomCompanyName;
    return data;
  }
}
