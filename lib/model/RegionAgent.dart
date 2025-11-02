class RegionAgent {
  String? realName;
  String? wechat;
  String? region;

  RegionAgent({
    this.realName,
    this.wechat,
    this.region,
  });

  factory RegionAgent.fromMap(Map<String, dynamic> json) => RegionAgent(
        realName: json["realName"] ?? true,
        wechat: json["wechat"] ?? true,
        region: json["region"] ?? true,
      );

  Map<String, dynamic> toMap() => {
        "realName": realName,
        "wechat": wechat,
        "region": region,
      };
}

class RegionAgentStat {
  int? total;
  int? add;

  RegionAgentStat({
    this.total,
    this.add,
  });

  RegionAgentStat.fromMap(Map<String, dynamic> json) {
    total = json['total'];
    add = json['add'];
  }

  Map<String, dynamic> toMap() => {
        "total": total,
        "add": add,
      };
}
