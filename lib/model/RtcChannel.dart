class RtcChannelListRequestEntity {
  int? current;
  int? pageSize;
  String? userId;
  String? username;

  RtcChannelListRequestEntity({
    this.current,
    this.pageSize,
    this.userId,
    this.username,
  });

  Map<String, dynamic> toMap() => {
        "current": current,
        "pageSize": pageSize,
        "userId": userId,
        "username": username,
      };
}

class RtcChannelListResponseEntity {
  int? code;
  List<RtcChannelItem>? data;
  String? msg;
  int? total;

  RtcChannelListResponseEntity({this.code, this.data, this.msg, this.total});

  RtcChannelListResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <RtcChannelItem>[];
      json['data'].forEach((v) {
        data!.add(RtcChannelItem.fromMap(v));
      });
    }
    msg = json['msg'];
    total = json['total'];
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['code'] = code;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toMap()).toList();
    }
    data['msg'] = msg;
    data['total'] = total;
    return data;
  }
}

class RtcChannelDetailResponseEntity {
  int? code;
  RtcChannelItem? data;
  String? msg;

  RtcChannelDetailResponseEntity({code, data, msg});

  RtcChannelDetailResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    data = json['data'] != null ? RtcChannelItem.fromMap(json['data']) : null;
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

class RtcChannelItem {
  String? id;
  int? uid;
  String? image;
  String? desc;
  bool? isPublic;
  bool? isMic;
  bool? isPk;
  bool? online;
  String? onlineTime;
  String? username;
  String? avatar;
  String? zhiwei;
  String? companyName;
  int? follow;
  bool? isFollow;

  RtcChannelItem({
    this.id,
    this.uid,
    this.image,
    this.desc,
    this.isPublic,
    this.isMic,
    this.isPk,
    this.online,
    this.onlineTime,
    this.username,
    this.avatar,
    this.zhiwei,
    this.companyName,
    this.follow,
    this.isFollow,
  });

  RtcChannelItem.fromMap(Map<String, dynamic> json) {
    id = json['id'];
    uid = json['uid'];
    image = json['image'];
    desc = json['desc'];
    isPublic = json['isPublic'];
    isMic = json['isMic'];
    isPk = json['isPk'];
    online = json['online'];
    onlineTime = json['onlineTime'];
    username = json['username'];
    avatar = json['avatar'];
    zhiwei = json['zhiwei'];
    companyName = json['companyName'];
    follow = json['follow'];
    isFollow = json['isFollow'];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "uid": uid,
        "image": image,
        "desc": desc,
        "isPublic": isPublic,
        "isMic": isMic,
        "isPk": isPk,
        "online": online,
        "onlineTime": onlineTime,
        "username": username,
        "avatar": avatar,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "follow": follow,
        "isFollow": isFollow,
      };
}
