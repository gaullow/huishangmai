class MediaViewRequest {
  int? current;
  int? pageSize;
  String? search;

  MediaViewRequest({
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

class MediaViewResponse {
  int? code;
  List<MediaViewItem>? data;
  String? msg;
  int? total;

  MediaViewResponse({this.code, this.data, this.msg, this.total});

  MediaViewResponse.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <MediaViewItem>[];
      json['data'].forEach((v) {
        data!.add(MediaViewItem.fromMap(v));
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

class MediaViewItem {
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
  bool isCollect;

  MediaViewItem({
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
    required this.isCollect,
  });

  factory MediaViewItem.fromMap(Map<String, dynamic> json) => MediaViewItem(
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
        isCollect: json['isCollect'],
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
        "isCollect": isCollect,
      };
}
