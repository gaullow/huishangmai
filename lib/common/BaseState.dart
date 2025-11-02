// ignore: file_names
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hsm/common/Animation_route.dart';
import 'dart:ui';

import 'package:hsm/tool/ColorTool.dart';

export 'ShareView.dart';

export 'package:get/get.dart';
export 'package:hsm/service/NetWork.dart';
export 'package:oktoast/oktoast.dart';
export 'package:flutter/material.dart';
export 'package:flutter_screenutil/flutter_screenutil.dart';
export 'package:hsm/tool/StringTool.dart';
export 'package:hsm/tool/ColorTool.dart';
export 'package:cached_network_image/cached_network_image.dart';
export 'package:hsm/tool/NumTool.dart';
export 'button.dart';
export 'package:hsm/tool/validator.dart';
export 'package:hsm/tool/SerializationTool.dart';
export 'package:hsm/common/GlobalVar.dart';
export 'package:hsm/common/GlobalFunction.dart';
export 'package:hsm/tool/DateTimeTool.dart';
export 'package:hsm/model/GetXHomePageModel.dart';
import 'package:tencent_chat_push_for_china/tencent_chat_push_for_china.dart';
import 'package:tencent_chat_push_for_china/model/appInfo.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class ChannelPush {
  static final TimUiKitPushPlugin cPush = TimUiKitPushPlugin();

  static init(PushClickAction pushClickAction) async {
    await cPush.init(
      pushClickAction: pushClickAction,
      appInfo: PushConfig.appInfo,
    );

    cPush.createNotificationChannel(
        channelId: "new_message",
        channelName: "消息推送",
        channelDescription: "推送新聊天消息");
    cPush.createNotificationChannel(
        channelId: "high_system",
        channelName: "新消息提醒",
        channelDescription: "推送新聊天消息");
    return;
  }

  static requestPermission() {
    cPush.requireNotificationPermission();
  }

  static Future<String> getDeviceToken() async {
    return cPush.getDevicePushToken();
  }

  static setBadgeNum(int badgeNum) {
    return cPush.setBadgeNum(badgeNum);
  }

  static clearAllNotification() {
    return cPush.clearAllNotification();
  }

  static Future<bool> uploadToken(PushAppInfo appInfo) async {
    return cPush.uploadToken(appInfo);
  }

  static displayNotification(String title, String body, [String? ext]) {
    cPush.displayNotification(
        channelID: "new_message",
        channelName: "消息推送",
        title: title,
        body: body,
        ext: ext);
  }

  static displayDefaultNotificationForMessage(V2TimMessage message) {
    cPush.displayDefaultNotificationForMessage(
        message: message, channelID: "new_message", channelName: "消息推送");
  }
}

class PushConfig {
  //These `Business ID` can be found in the offline push section for each manufacturers,
  // on the main page of console from Tencent Cloud IM.

  // Business ID for HUAWEI
  static const HWPushBuzID = 0;

  // Business ID for XiaoMi
  static const XMPushBuzID = 30835;

  // APP Info of XiaoMi
  static const String XMPushAPPID = "2882303761520261890";
  static const String XMPushAPPKEY = "5572026167890";

  // Business ID for Meizu
  static const MZPushBuzID = 0;

  // APP Info of Meizu
  static const String MZPushAPPID = "";
  static const String MZPushAPPKEY = "";

  // Business ID for Vivo
  static const VIVOPushBuzID = 30836;

  // Business ID for OPPO
  static const OPPOPushBuzID = 0;

  // APP Info of OPPO
  static const String OPPOPushAPPKEY = "";
  static const String OPPOPushAPPSECRET = "";
  static const String OPPOPushAPPID = "";
  static const String OPPOChannelID = "new_message";

  // Business ID for Apple APNS 对应的证书ID
  static const ApplePushBuzID = kDebugMode ? 39362 : 39367;

  static final PushAppInfo appInfo = PushAppInfo(
      hw_buz_id: PushConfig.HWPushBuzID,
      mi_app_id: PushConfig.XMPushAPPID,
      mi_app_key: PushConfig.XMPushAPPKEY,
      mi_buz_id: PushConfig.XMPushBuzID,
      mz_app_id: PushConfig.MZPushAPPID,
      mz_app_key: PushConfig.MZPushAPPKEY,
      mz_buz_id: PushConfig.MZPushBuzID,
      vivo_buz_id: PushConfig.VIVOPushBuzID,
      oppo_app_key: PushConfig.OPPOPushAPPKEY,
      oppo_app_secret: PushConfig.OPPOPushAPPSECRET,
      oppo_buz_id: PushConfig.OPPOPushBuzID,
      oppo_app_id: PushConfig.OPPOPushAPPID,
      apple_buz_id: PushConfig.ApplePushBuzID);
}

class MySliverDelegate extends SliverPersistentHeaderDelegate {
  MySliverDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });
  final double minHeight; //最小高度
  final double maxHeight; //最大高度
  final Widget child; //子Widget布局

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => max(maxHeight, minHeight);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override //是否需要重建
  bool shouldRebuild(MySliverDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

abstract class BaseState<T extends StatefulWidget> extends State<T>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  @override
  bool get wantKeepAlive => false;
  bool isShowLoading = true;
  bool isError = false;
  String errorStr = "数据丢了呢(⇀‸↼‶)";
  bool isDis = false;
  void initData();
  @override
  void initState() {
    super.initState();
    initData();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final MediaQueryData mediaQueryData = MediaQuery.of(context);
    // dioError
    if (isError) {
      return Scaffold(
          // backgroundColor: FXColor.a1e,
          body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GestureDetector(
            onTap: () {
              popWidget();
            },
            child: ClipOval(
              child: Container(
                margin: EdgeInsets.only(
                    top: mediaQueryData.padding.top + 10.w, left: 10.w),
                color: const Color(0x33000000),
                width: 32.w,
                height: 32.w,
                padding: EdgeInsets.all(4.w),
                // child: Image.asset(img + "c_back.png"),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                margin:
                    EdgeInsets.only(bottom: mediaQueryData.padding.top + 10.w),
                // child: empViewAdapter(errorStr, imgstr: 'c_p_fr.png'),
              ),
            ),
          )
        ],
      ));
    }

    return isShowLoading
        ? loading(context)
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: initView(context),
          );
  }

  void showLoading() {
    setState(() {
      isShowLoading = true;
    });
  }

  void dismissLoading() {
    if (mounted) {
      setState(() {
        isShowLoading = false;
      });
    } else {
      isShowLoading = false;
    }
  }

  Widget loading(BuildContext context) => Container(
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor(),
        child: Center(
            child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: const CircularProgressIndicator(),
        )),
      );

  Widget initView(BuildContext context);
  popWidget({dynamic obj}) {
    FocusScope.of(context).unfocus();
    Get.back(result: obj);
  }

  popView({int popNum = 1}) async {
    FocusScope.of(context).unfocus();
    Get.until((route) => false);
  }

  Future putWidget<T>(Widget widget, {bool isfilter = false}) {
    FocusScope.of(context).unfocus();
    return showCupertinoModalPopup(
      builder: (context) => widget,
      context: context,
      filter: isfilter ? ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0) : null,
    );
  }

  Future pushWidget(Widget scene) async {
    FocusScope.of(context).unfocus();
    return Get.to(scene,
        routeName: "/${scene.runtimeType}" + scene.hashCode.toString());
  }

  animationPush(
    Widget scene, [
    callback,
  ]) {
    final route = Animation_route(
      scene,
      RouteSettings(name: scene.toStringShort()),
    );

    return Get.global(null).currentState?.push(route);
  }

  Future pushReplacement(Widget scene) async {
    FocusScope.of(context).unfocus();
    return Get.off(scene,
        routeName: "/${scene.runtimeType}" + scene.hashCode.toString());
  }

  popToRootPage() {
    Get.until((route) => route.settings.name == "/");
  }

  animationPushWidget(Widget scene, [dynamic callback]) {
    isDis = true;
    // AppNavigator.animationPush(scene, (v) {
    //   isDis = false;
    //   if (callback != null) {
    //     callback(v);
    //   }
    // });
  }
}
