class ToolDownloadCategoryResponseEntity {
  int? code;
  List<ToolDownloadCategoryItem>? data;
  String? msg;
  int? total;

  ToolDownloadCategoryResponseEntity(
      {this.code, this.data, this.msg, this.total});

  ToolDownloadCategoryResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <ToolDownloadCategoryItem>[];
      json['data'].forEach((v) {
        data!.add(ToolDownloadCategoryItem.fromMap(v));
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

class ToolDownloadCategoryItem {
  final String name;
  final String code;

  ToolDownloadCategoryItem({
    required this.name,
    required this.code,
  });

  factory ToolDownloadCategoryItem.fromMap(Map<String, dynamic> json) =>
      ToolDownloadCategoryItem(
        name: json["name"],
        code: json["code"],
      );

  Map<String, dynamic> toMap() => {
        "name": name,
        "code": code,
      };
}

class ToolDownloadListResponseEntity {
  int? code;
  List<ToolDownloadItem>? data;
  String? msg;
  int? total;

  ToolDownloadListResponseEntity({this.code, this.data, this.msg, this.total});

  ToolDownloadListResponseEntity.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    if (json['data'] != null) {
      data = <ToolDownloadItem>[];
      json['data'].forEach((v) {
        data!.add(ToolDownloadItem.fromMap(v));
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

class ToolDownloadItem {
  final String id;
  final String name;
  final String link;

  ToolDownloadItem({
    required this.id,
    required this.name,
    required this.link,
  });

  factory ToolDownloadItem.fromMap(Map<String, dynamic> json) =>
      ToolDownloadItem(
        id: json["id"],
        name: json["name"],
        link: json["link"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "link": link,
      };
}
