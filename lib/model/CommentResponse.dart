class CommentResponse {
  final int code;
  final List<CommentItem> data;
  final String msg;

  CommentResponse({
    required this.code,
    required this.data,
    required this.msg,
  });

  factory CommentResponse.fromMap(Map<String, dynamic> json) => CommentResponse(
        code: json["code"],
        data: List<CommentItem>.from(
            json["data"].map((x) => CommentItem.fromMap(x))),
        msg: json["msg"],
      );

  Map<String, dynamic> toMap() => {
        "code": code,
        "data": List<dynamic>.from(data.map((x) => x.toMap())),
        "msg": msg,
      };
}

class CommentItem {
  String id;
  String mediaId;
  String userId;
  String username;
  String commentType;
  String comment;
  String avatar;
  String zhiwei;
  String companyName;
  bool isMember;
  int refer;
  bool isReplyTip = true;
  bool isReply = false;
  List<CommentItem>? replay;
  final DateTime createdAt;
  final DateTime updatedAt;

  CommentItem({
    required this.id,
    required this.mediaId,
    required this.userId,
    required this.username,
    required this.commentType,
    required this.comment,
    required this.avatar,
    required this.zhiwei,
    required this.companyName,
    required this.isMember,
    required this.refer,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommentItem.fromMap(Map<String, dynamic> json) => CommentItem(
        id: json['id'],
        mediaId: json['mediaId'],
        userId: json['userId'],
        username: json['username'],
        commentType: json['commentType'],
        comment: json['comment'],
        avatar: json['avatar'],
        zhiwei: json['zhiwei'],
        companyName: json['companyName'],
        isMember: json['isMember'],
        refer: json['refer'],
        createdAt: DateTime.parse(json["createdAt"]).add(Duration(hours: 8)),
        updatedAt: DateTime.parse(json["updatedAt"]).add(Duration(hours: 8)),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "commentType": commentType,
        "userId": userId,
        "mediaId": mediaId,
        "comment": comment,
        "username": username,
        "avatar": avatar,
        "zhiwei": zhiwei,
        "companyName": companyName,
        "isMember": isMember,
        "refer": refer,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
      };
}
