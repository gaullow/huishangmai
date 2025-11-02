import 'package:get/get.dart';

class GetXInitController extends GetxController {
  var approveOrgWait = 0.obs;
  var approveInviteOrgWait = 0.obs;
  var approveAllianceWait = 0.obs;
  var approveFriendWait = 0.obs;
}

class InitData {
  int? approveOrgWait;
  int? approveInviteOrgWait;
  int? approveAllianceWait;
  int? approveFriendWait;

  InitData({
    this.approveOrgWait,
    this.approveInviteOrgWait,
    this.approveAllianceWait,
    this.approveFriendWait,
  });

  InitData.fromMap(Map<String, dynamic> json) {
    approveOrgWait = json['approveOrgWait'];
    approveInviteOrgWait = json['approveInviteOrgWait'];
    approveAllianceWait = json['approveAllianceWait'];
    approveFriendWait = json['approveFriendWait'];
  }

  Map<String, dynamic> toMap() => {
        "approveOrgWait": approveOrgWait,
        "approveInviteOrgWait": approveInviteOrgWait,
        "approveAllianceWait": approveAllianceWait,
        "approveFriendWait": approveFriendWait,
      };
}
