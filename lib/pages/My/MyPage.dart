import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_scankit/flutter_scankit.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/model/AppVersionResponse.dart';
import 'package:hsm/model/BalanceInfoResponse.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/GetXBalanceModel.dart';
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/pages/CreatOrgVisitingCard/EditOrgPage.dart';
import 'package:hsm/pages/CreatOrgVisitingCard/EditOrgVisitingCardPage.dart';
import 'package:hsm/pages/LoginAndRegistration/LoginPage.dart';
import 'package:hsm/pages/My/CashOutPage.dart';
import 'package:hsm/pages/My/CertifiedMemberPage.dart';
import 'package:hsm/pages/My/MyGoldPage.dart';
import 'package:hsm/pages/My/WebLoginPage.dart';
import 'package:hsm/pages/MyPublish/SelectBusinessOrgLisPage.dart';
import 'package:hsm/pages/Rtc/RtcHome.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'Logout.dart';
import 'MemberManagementPage.dart';
import 'MyAgentPage.dart';
import 'MyPrivacySetting.dart';
import 'MySecurityPage.dart';
import 'MyStatPage.dart';
import 'QrcodeShowPage.dart';

class MyClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0.0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height / 9)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class MyPage extends StatefulWidget {
  const MyPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyPageState createState() {
    MyPageState state = MyPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class MyPageState extends BaseState<MyPage> {
  ScrollController scrollController = ScrollController();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();
  late FlutterScankit scanKit;
  GetXBalanceController getXBalanceController = Get.find();

  @override
  void initData() {
    scanKit = FlutterScankit();
    scanKit.addResultListen((val) {
      debugPrint("scanning result:$val");
      if (val.isNotEmpty) {
        List qrcodeList = val.split("::");
        if (qrcodeList.length > 1) {
          if (qrcodeList.first == "LOGIN") {
            pushWidget(WebLoginPage(
              qrcode: qrcodeList.last,
            ));
            return;
          }
        }

        // var uri =
        //     Uri.parse("web://1691173215.d13fe6789e3e4fa2bf157fd791d84cce");
      }
      pushWidget(QrcodeShowPage(
        qrcode: val,
      ));
      // setState(() {
      //   // code = val;
      // });
    });
    getUserInfoData();
  }

  getBalanceInfo() async {
    if (!(globalUserData?.isLogin ?? false)) {
      return;
    }
    var response = await NetWork.getWithTokenHttp(Api.balanceInfo);
    if (response["code"] == 1) {
      BalanceInfoResponse res = BalanceInfoResponse.fromMap(response);
      getXBalanceController.balanceInfo.value = res.data;
    }
  }

  getUserInfoData() async {
    if (!(globalUserData?.isLogin ?? false)) {
      dismissLoading();
      return;
    }
    var response = await NetWork.getWithTokenHttp(Api.authUserInfo);
    if (response["code"] == 1) {
      globalUserData = UserData.fromMap(response["data"]);
      Serialization.writeUser(globalUserData!);
      setState(() {});
    }
    dismissLoading();
    getBalanceInfo();
  }

// 扫码
  Future<void> startScan() async {
    try {
      bool isGranted = await Permission.camera.isGranted;
      if (!isGranted) {
        PermissionStatus status = await Permission.camera.request();
        isGranted = status.isGranted;
      }
      if (isGranted) {
        await scanKit.startScan(scanTypes: [ScanTypes.ALL]);
      } else {
        await showConfirmDialog(
            context: Get.context,
            content: Container(
              // color: FXColor.a1e,
              width: double.infinity,
              height: 62,
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                children: [
                  Text('未开启摄像头权限',
                      style: TextStyle(
                          color: aE6FFFFFF,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            leftBtn: Text('取消',
                style: TextStyle(
                    color: aFF515362,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500)),
            rightBtn: Text('去设置',
                style: TextStyle(
                    color: aFFBB937A,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500)),
            leftBtnCallback: () {
              Get.back();
            },
            rightBtnCallback: () async {
              bool fi = await openAppSettings();
              Get.back();
            });
      }
    } on PlatformException {}
  }

  upAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      var response = await NetWork.getHttp(
          Api.appVersion, {"platform": Platform.isIOS ? "IOS" : "ANDROID"});
      String packageVersion = packageInfo.version;
      if (response["code"] == 1) {
        AppVersionResponse res = AppVersionResponse.fromMap(response);
        var lastVersion = res.data.lastVersion;
        List<int> packageVersionList =
            packageVersion.split(".").map((e) => int.parse(e)).toList();
        List<int> lastVersionList =
            lastVersion.split(".").map((e) => int.parse(e)).toList();

        for (var i = 0; i < packageVersionList.length; i++) {
          if (packageVersionList[i] < lastVersionList[i]) {
            Get.defaultDialog(
              confirmTextColor: Colors.white,
              title: "版本更新提示",
              content: Container(
                padding: EdgeInsets.all(16.w),
                height: 120.w,
                child: Text.rich(
                  TextSpan(
                      style: TextStyle(
                        color: aFF333333,
                        fontSize: 16.sp,
                      ),
                      children: [
                        TextSpan(
                          text: "找到新版本是否更新",
                        ),
                      ]),
                ),
              ),
              textConfirm: "更新",
              textCancel: "取消",
              onCancel: () {
                popWidget();
              },
              onConfirm: () {
                popWidget();
                if (Platform.isAndroid) {
                  launchURL("https://img.huishangmai.cn/apk/huishangmai.apk");
                } else if (Platform.isIOS) {
                  launchURL("https://apps.apple.com/cn/app/id1633654370");
                }
              },
            );

            return;
          }
        }
        showToast("当前已是最新版");
      }
    } catch (e) {}

    return true;
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
        backgroundColor: aFFFAFAFA,
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          title: Text(
            "我的",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: Container(
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              getUserNameIconWidget(),
              getOutCashWidget(),
              getMyAssetsSettingWidget(),
              getToolsWidget(),
              SliverPadding(
                padding: EdgeInsets.only(top: 15.w, bottom: 40.w),
                sliver: SliverToBoxAdapter(
                  child: Button(
                    isPublicBtn: true,
                    onPressed: () {
                      Serialization.deleteUser();
                      globalUserData = null;

                      setState(() {
                        globalUserData = null;
                      });
                      scrollController.jumpTo(0);
                      TIMUIKitCore.getInstance().logout();
                      showToast("退出成功");
                    },
                    child: Container(
                      alignment: Alignment.center,
                      color: Colors.white,
                      width: double.infinity,
                      padding: EdgeInsets.only(top: 15.w, bottom: 15.w),
                      child: Text(
                        "退出登录",
                        style: TextStyle(fontSize: 15.sp, color: aFF333333),
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ));
  }

  getUserNameIconWidget() {
    return SliverToBoxAdapter(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(
              top: 10.w,
              left: 33.w,
              right: 20.w,
            ),
            child: ClipOval(
              child: globalUserData == null
                  ? Image.asset(
                      "userInfoIcon.png".imgAssts,
                      width: 50.w,
                      height: 50.w,
                    )
                  : CachedNetworkImage(
                      imageUrl: globalUserData!.avatar.imgURL,
                      fit: BoxFit.cover,
                      width: 50.w,
                      height: 50.w,
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(
              top: 10.w,
            ),
            child: globalUserData != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        margin: EdgeInsets.only(bottom: 6.w),
                        child: Text(
                          globalUserData!.nickName,
                          style: TextStyle(
                              color: aFF333333,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Button(
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: globalUserData!.code));
                          showToast("复制完成");
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 2.w),
                              child: Text(
                                globalUserData!.code,
                                style: TextStyle(
                                    color: aFFA0A0A0,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            Image.asset("copy.png".imgAssts,
                                width: 12.w, height: 12.w)
                          ],
                        ),
                      )
                    ],
                  )
                : Button(
                    isPublicBtn: true,
                    onPressed: () {
                      pushWidget(const LoginPage())
                          .then((value) => getUserInfoData());
                    },
                    border: Border.all(color: aFFBB937A, width: 2),
                    borderRadius: const BorderRadius.all(Radius.circular(24)),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.w),
                      child: Text(
                        "登录/注册",
                        style: TextStyle(
                            color: aFFBB937A,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
          )
        ],
      ),
    );
  }

  getOutCashWidget() {
    return SliverToBoxAdapter(
      child: Stack(children: [
        SizedBox(
          width: double.infinity,
          height: 160.w,
        ),
        Positioned(
          top: 28.w,
          left: 12.w,
          right: 12.w,
          child: Image.asset(
            "myBacImg.png".imgAssts,
          ),
        ),
        if (globa_isShow)
          Positioned(
            top: 35.w,
            left: 24.w,
            right: 24.w,
            child: Row(
              children: [
                Image.asset(
                  "renzheng.png".imgAssts,
                  width: 20.w,
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(left: 8.w),
                    child: Text("认证会员，获得更多权益及信任",
                        style: TextStyle(fontSize: 13.sp, color: aFFBA9C8E)),
                  ),
                ),
                Button(
                  onPressed: () {
                    if (globalUserData?.id == null) {
                      showToast("请登录");
                      return;
                    }
                    if (globalUserData?.isCard != true) {
                      showToast("请到首页免费创建名片后方能查看");
                      return;
                    }
                    pushWidget(CertifiedMemberPage());
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(16.w)),
                      color: aFFBB937A,
                      border: Border.all(color: aFFBB937A, width: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("认证会员",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          child: Image.asset(
                            "heiArr.png".imgAssts,
                            width: 5.w,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        Positioned(
          left: 0.w,
          right: 0.w,
          bottom: 0.w,
          child: ClipPath(
            clipper: MyClipper(),
            child: Container(
              height: 96.w,
              color: aFFFAFAFA,
            ),
          ),
        ),
        Positioned(
          left: 16.w,
          right: 18.w,
          bottom: 12.w,
          child: Row(
            children: [
              Expanded(
                child: Button(
                  onPressed: () {
                    pushWidget(MyGoldPage(
                      balanceInfo: getXBalanceController.balanceInfo.value,
                    )).then((value) {
                      setState(() {});
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 6.w),
                    padding:
                        EdgeInsets.only(left: 13.w, top: 12.w, bottom: 12.w),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                            color: a21000000,
                            blurRadius: 10.0.w,
                            spreadRadius: 1.w)
                      ],
                      color: Colors.white,
                      borderRadius: BorderRadius.circular((4.0.w)),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          "jinbiguanli.png".imgAssts,
                          width: 24.w,
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 6.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Obx(
                                () => Text(
                                    "金币数：${getXBalanceController.balanceInfo.value.gold}",
                                    style: TextStyle(
                                        fontSize: 13.sp,
                                        color: aFF333333,
                                        fontWeight: FontWeight.w600)),
                              ),
                              Container(
                                margin: EdgeInsets.only(top: 8.w),
                                child: Text("我的金币",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: aFF8D8C8C,
                                        fontWeight: FontWeight.w600)),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Button(
                  onPressed: () {
                    pushWidget(
                      CashOutPage(
                        balanceInfo: getXBalanceController.balanceInfo.value,
                      ),
                    ).then((value) {
                      setState(() {});
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: 6.w),
                    padding:
                        EdgeInsets.only(left: 13.w, top: 12.w, bottom: 12.w),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                            color: a21000000,
                            blurRadius: 10.0.w,
                            spreadRadius: 1.w)
                      ],
                      color: Colors.white,
                      borderRadius: BorderRadius.circular((4.0.w)),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          "daitixian.png".imgAssts,
                          width: 24.w,
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 8.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Obx(() => Text(
                                  "待提现：${getXBalanceController.balanceInfo.value.balance}元",
                                  style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                      fontWeight: FontWeight.w600))),
                              Container(
                                margin: EdgeInsets.only(top: 6.w),
                                child: Text("待提现",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: aFF8D8C8C,
                                        fontWeight: FontWeight.w600)),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ]),
    );
  }

  getMyAssetsSettingWidget() {
    return SliverToBoxAdapter(
        child: Container(
      padding: EdgeInsets.only(
        bottom: 16.w,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(
              left: 20.w,
              top: 15.w,
              right: 20.w,
            ),
            child: Text(
              "资源管理",
              style: TextStyle(
                  fontSize: 15.sp,
                  color: aFF333333,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            child: SizedBox(
              width: double.infinity,
              child: ButtonBar(
                alignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    iconSize: 60.w,
                    onPressed: () {
                      if (globalUserData?.id == null) {
                        showToast("请登录");
                        return;
                      }
                      if (globalUserData?.isCard != true) {
                        showToast("请到首页免费创建名片后方能查看");
                        return;
                      }
                      pushWidget(const EditOrgVisitingCardPage());
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          "bianjimingpian.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "编辑名片",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.sp,
                          ),
                        )
                      ],
                    ),
                  ),
                  IconButton(
                    iconSize: 60.w,
                    onPressed: () {
                      if (globalUserData?.id == null) {
                        showToast("请登录");
                        return;
                      }
                      if (globalUserData?.isCard != true) {
                        showToast("请到首页免费创建名片后方能查看");
                        return;
                      }
                      pushWidget(SelectBusinessOrgLisPage(
                          maxSelect: 1,
                          didSelectBusinessOrgList: [])).then((value) {
                        if (value != null) {
                          BusinessOrg org = (value as List).first;
                          // 延时1s执行返回
                          Future.delayed(Duration(microseconds: 100), () {
                            pushWidget(EditOrgPage(
                              org: org,
                            ));
                          });
                        }
                      });
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          "bianjishequ.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "编辑社群",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.sp,
                          ),
                        )
                      ],
                    ),
                  ),
                  IconButton(
                    iconSize: 60.w,
                    onPressed: () {
                      if (globalUserData?.id == null) {
                        showToast("请登录");
                        return;
                      }
                      if (globalUserData?.isCard != true) {
                        showToast("请到首页免费创建名片后方能查看");
                        return;
                      }
                      pushWidget(const MemberManagementPage());
                      // pushWidget(const EditOrgVisitingCardPage());
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          "chengyuanguanli.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "成员管理",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.sp,
                          ),
                        )
                      ],
                    ),
                  ),
                  IconButton(
                    iconSize: 60.w,
                    onPressed: () {
                      if (globalUserData?.id == null) {
                        showToast("请登录");
                        return;
                      }
                      if (globalUserData?.isCard != true) {
                        showToast("请到首页免费创建名片后方能查看");
                        return;
                      }
                      pushWidget(MyStatPage(
                        balanceInfo: getXBalanceController.balanceInfo.value,
                      ));
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Image.asset(
                          "shouzhitongji.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "收支统计",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12.sp,
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }

  getToolsWidget() {
    return SliverPadding(
      padding: EdgeInsets.only(top: 12.w),
      sliver: SliverToBoxAdapter(
        child: Container(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
          ),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(
                  top: 15.w,
                ),
                child: Text(
                  "常用工具",
                  style: TextStyle(
                      fontSize: 15.sp,
                      color: aFF333333,
                      fontWeight: FontWeight.w600),
                ),
              ),
              if (globa_isShow)
                createtToolsItemWidget(
                  icon: "kefufuwu.png",
                  title: "直播间",
                  rightWidget: Image.asset(
                    "rarr.png".imgAssts,
                    width: 5.w,
                  ),
                  onTap: () => pushWidget(const RtcHome()),
                ),
              createtToolsItemWidget(
                icon: "dailihezuo.png",
                title: "代理合作",
                rightWidget: Image.asset(
                  "rarr.png".imgAssts,
                  width: 5.w,
                ),
                onTap: () => pushWidget(const MyAgentPage()),
              ),
              createtToolsItemWidget(
                icon: "scan.png",
                title: "扫一扫",
                rightWidget: Image.asset(
                  "rarr.png".imgAssts,
                  width: 5.w,
                ),
                onTap: () {
                  startScan();
                },
              ),
              createtToolsItemWidget(
                  icon: "kefufuwu.png",
                  title: "客服服务",
                  rightWidget: Image.asset(
                    "rarr.png".imgAssts,
                    width: 5.w,
                  ),
                  onTap: () async {
                    final conversationID = "c2c_custom";
                    final res = await _sdkInstance
                        .getConversationManager()
                        .getConversation(conversationID: conversationID);
                    if (res.code == 0) {
                      final conversation = V2TimConversation(
                          type: 1,
                          showName: "客服",
                          userID: "custom",
                          conversationID: conversationID);

                      pushWidget(
                        TIMUIKitChat(
                          customStickerPanel: renderCustomStickerPanel,
                          conversation: conversation,
                          onTapAvatar: (String userID) {},
                          config: chatConfig,
                        ),
                      );
                    }
                  }),
              createtToolsItemWidget(
                icon: "yinsi.png",
                title: "隐私设置",
                rightWidget: Image.asset(
                  "rarr.png".imgAssts,
                  width: 5.w,
                ),
                onTap: () => pushWidget(const MyPrivacySetting()),
              ),
              if (globa_isShow)
                createtToolsItemWidget(
                  onTap: upAppVersion,
                  icon: "gengxin.png",
                  title: "应用更新",
                  rightWidget: Image.asset(
                    "rarr.png".imgAssts,
                    width: 5.w,
                  ),
                ),
              createtToolsItemWidget(
                icon: "fuwuxieyi.png",
                title: "安全中心",
                rightWidget: Image.asset(
                  "rarr.png".imgAssts,
                  width: 5.w,
                ),
                onTap: () => Get.to(const MySecurityPage()),
              ),
              createtToolsItemWidget(
                icon: "zhuxiao.png",
                title: "注销账号",
                rightWidget: Image.asset(
                  "rarr.png".imgAssts,
                  width: 5.w,
                ),
                onTap: () => pushWidget(const LogoutPage()),
              ),
              if (globa_isShow)
                createtToolsItemWidget(
                  icon: "fikom.png",
                  title: "附近社群",
                  rightWidget: Image.asset(
                    "rarr.png".imgAssts,
                    width: 5.w,
                  ),
                  onTap: () {
                    showToast("附近商脉社群正在开发中...");
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget createtToolsItemWidget({
    required String icon,
    required String title,
    required Widget rightWidget,
    double top = 20,
    double bottom = 12,
    Widget? subtitle,
    void Function()? onTap,
  }) {
    return Button(
      onPressed: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(top: top.w),
            margin: EdgeInsets.only(
              bottom: bottom.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset(icon.imgAssts, width: 16.w),
                Container(
                  margin: EdgeInsets.only(
                    left: 12.w,
                  ),
                  child: Text(
                    title,
                    style: TextStyle(color: aFF333333, fontSize: 14.sp),
                  ),
                ),
                Expanded(
                  child: Container(
                    alignment: Alignment.centerRight,
                    child: rightWidget,
                  ),
                ),
              ],
            ),
          ),
          subtitle ?? Container(),
          Container(
            height: 0.48.w,
            width: double.infinity,
            color: aFFF1F1F1,
          )
        ],
      ),
    );
  }
}
