class MediaCollectRequest {
  int? current;
  int? pageSize;
  String? search;

  MediaCollectRequest({
    this.current,
    this.pageSize,
    this.search,
  });

  Map<String, dynamic> toMap() => {
        "current": current,
        "pageSize": pageSize,
        "search": search,
      };
}

class MediaCollectResponse {
  int? code;
  List<MediaCollectItem>? data;
  String? msg;
  int? total;

  MediaCollectResponse({this.code, this.data, this.msg, this.total});

  MediaCollectResponse.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <MediaCollectItem>[];
      json['data'].forEach((v) {
        data!.add(MediaCollectItem.fromMap(v));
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

class MediaCollectItem {
  String id;
  String mediaType;
  String userId;
  String mediaId;
  String mediaUserId;
  String content;
  String username;
  String avatar;
  String zhiwei;
  String companyName;
  bool isMember;

  MediaCollectItem({
    required this.id,
    required this.mediaType,
    required this.userId,
    required this.mediaId,
    required this.mediaUserId,
    required this.content,
    required this.username,
    required this.avatar,
    required this.zhiwei,
    required this.companyName,
    required this.isMember,
  });

  factory MediaCollectItem.fromMap(Map<String, dynamic> json) =>
      MediaCollectItem(
        id: json['id'],
        mediaType: json['mediaType'],
        userId: json['userId'],
        mediaId: json['mediaId'],
        mediaUserId: json['mediaUserId'],
        content: json['content'],
        username: json['username'],
        avatar: json['avatar'],
        zhiwei: json['zhiwei'],
        companyName: json['companyName'],
        isMember: json['isMember'],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "mediaType": mediaType,
        "userId": userId,
        "mediaId": mediaId,
        "mediaUserId": mediaUserId,
        "content": content,
        "username": username,
        "avatar": avatar,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "isMember": isMember,
      };
}
