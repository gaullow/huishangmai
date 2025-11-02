class SettingPrivacyResponse {
  int? code;
  SettingPrivacyDetail? data;
  String? msg;

  SettingPrivacyResponse({code, data, msg});

  SettingPrivacyResponse.fromMap(Map<String, dynamic> json) {
    code = json['code'];
    data = json['data'] != null
        ? SettingPrivacyDetail.fromMap(json['data'])
        : null;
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

class SettingPrivacyDetail {
  bool? allowCopyPhoneForFriend;
  bool? allowCopyWxcodeForFriend;
  bool? allowCopyPhoneForOrg;
  bool? allowCopyWxcodeForOrg;
  bool? allowViewAddressForFriend;

  SettingPrivacyDetail({
    this.allowCopyPhoneForFriend,
    this.allowCopyWxcodeForFriend,
    this.allowCopyPhoneForOrg,
    this.allowCopyWxcodeForOrg,
    this.allowViewAddressForFriend,
  });

  factory SettingPrivacyDetail.fromMap(Map<String, dynamic> json) =>
      SettingPrivacyDetail(
        allowCopyPhoneForFriend: json["allowCopyPhoneForFriend"] ?? true,
        allowCopyWxcodeForFriend: json["allowCopyWxcodeForFriend"] ?? true,
        allowCopyPhoneForOrg: json["allowCopyPhoneForOrg"] ?? true,
        allowCopyWxcodeForOrg: json["allowCopyWxcodeForOrg"] ?? true,
        allowViewAddressForFriend: json["allowViewAddressForFriend"] ?? true,
      );

  Map<String, dynamic> toMap() => {
        "allowCopyPhoneForFriend": allowCopyPhoneForFriend,
        "allowCopyWxcodeForFriend": allowCopyWxcodeForFriend,
        "allowCopyPhoneForOrg": allowCopyPhoneForOrg,
        "allowCopyWxcodeForOrg": allowCopyWxcodeForOrg,
        "allowViewAddressForFriend": allowViewAddressForFriend,
      };
}
