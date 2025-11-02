// 礼物列表
class RtcGiftListResponseEntity {
  int? code;
  List<RtcGiftItem>? data;
  String? msg;
  int? total;

  RtcGiftListResponseEntity({this.code, this.data, this.msg, this.total});

  RtcGiftListResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <RtcGiftItem>[];
      json['data'].forEach((v) {
        data!.add(RtcGiftItem.fromMap(v));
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

class RtcGiftItem {
  String? id;
  String? name;
  String? image;
  String? gif;
  int? gold;

  RtcGiftItem({this.id, this.name, this.image, this.gif, this.gold});

  RtcGiftItem.fromMap(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    gif = json['gif'];
    gold = json['gold'];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "image": image,
        "gif": gif,
        "gold": gold,
      };
}
