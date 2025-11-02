// To parse this JSON data, do
//
//     final chinaArea = chinaAreaFromMap(jsonString);

import 'dart:convert';

List<ChinaArea> chinaAreaFromMap(String str) =>
    List<ChinaArea>.from(json.decode(str).map((x) => ChinaArea.fromMap(x)));
List<ChinaArea> chinaAreaFromMapNotNull(String str) => List<ChinaArea>.from(
    json.decode(str).map((x) => ChinaArea.fromMapNotNull(x)));

String chinaAreaToMap(List<ChinaArea> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toMap())));

List chinaAreaToPieckerMap(List<ChinaArea> data) =>
    List<dynamic>.from(data.map((x) => x.toPickerMap()));

class ChinaArea {
  ChinaArea({
    required this.name,
    this.children,
    required this.code,
  });

  final String name;
  final List<ChinaArea>? children;
  final String code;

  factory ChinaArea.fromMap(Map<String, dynamic> json) => ChinaArea(
        name: json["name"],
        children: json["children"] == null ? [] : getChilderList(json),
        code: json["code"],
      );
  static List<ChinaArea> getChilderList(Map<String, dynamic> json) {
    List<ChinaArea> childerList = [ChinaArea(code: "00", name: "无")];
    childerList.addAll(List<ChinaArea>.from(
        json["children"]!.map((x) => ChinaArea.fromMap(x))));
    return childerList;
  }

  factory ChinaArea.fromMapNotNull(Map<String, dynamic> json) => ChinaArea(
        name: json["name"],
        children: json["children"] == null ? [] : getChilderListNotNull(json),
        code: json["code"],
      );
  static List<ChinaArea> getChilderListNotNull(Map<String, dynamic> json) {
    return List<ChinaArea>.from(
        json["children"]!.map((x) => ChinaArea.fromMapNotNull(x)));
  }

  Map<String, dynamic> toMap() => {
        "name": name,
        "children": children == null
            ? []
            : List<dynamic>.from(children!.map((x) => x.toMap())),
        "code": code,
      };
  Map<String, dynamic> toPickerMap() => {
        "name": name,
        "children": children == null
            ? []
            : List<dynamic>.from(children!.map((x) => x.toMap())),
      };
}

// class ChinaAreaChild {
//   ChinaAreaChild({
//     required this.name,
//     required this.code,
//     this.children,
//   });

//   final String name;
//   final String code;
//   final List<ChildChild>? children;

//   factory ChinaAreaChild.fromMap(Map<String, dynamic> json) => ChinaAreaChild(
//         name: json["name"],
//         code: json["code"],
//         children: json["children"] == null
//             ? []
//             : List<ChildChild>.from(
//                 json["children"]!.map((x) => ChildChild.fromMap(x))),
//       );

//   Map<String, dynamic> toMap() => {
//         "name": name,
//         "code": code,
//         "children": children == null
//             ? []
//             : List<dynamic>.from(children!.map((x) => x.toMap())),
//       };
// }

// class ChildChild {
//   ChildChild({
//     required this.name,
//     required this.code,
//   });

//   final String name;
//   final String code;

//   factory ChildChild.fromMap(Map<String, dynamic> json) => ChildChild(
//         name: json["name"],
//         code: json["code"],
//       );

//   Map<String, dynamic> toMap() => {
//         "name": name,
//         "code": code,
//       };
// }
