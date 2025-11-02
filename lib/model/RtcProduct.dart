// 直播间商品列表
class RtcProductListResponseEntity {
  int? code;
  List<RtcProductItem>? data;
  String? msg;
  int? total;

  RtcProductListResponseEntity({this.code, this.data, this.msg, this.total});

  RtcProductListResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <RtcProductItem>[];
      json['data'].forEach((v) {
        data!.add(RtcProductItem.fromMap(v));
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

class RtcProductDetailResponseEntity {
  int? code;
  RtcProductItem? data;
  String? msg;

  RtcProductDetailResponseEntity({code, data, msg});

  RtcProductDetailResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    data = json['data'] != null ? RtcProductItem.fromMap(json['data']) : null;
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

class RtcProductItem {
  String? id;
  String? name;
  String? image;
  int? retailPrice;
  String? taobao;
  bool? isEdit;

  RtcProductItem(
      {this.id,
      this.name,
      this.image,
      this.retailPrice,
      this.taobao,
      this.isEdit});

  RtcProductItem.fromMap(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    retailPrice = json['retailPrice'];
    taobao = json['taobao'];
    isEdit = json['isEdit'];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "image": image,
        "retailPrice": retailPrice,
        "taobao": taobao,
        "isEdit": isEdit,
      };
}
