import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:fluwx/fluwx.dart' as fluwx;
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/pages/My/MySecurityFuwuxieyiPage.dart';
import 'package:hsm/pages/My/MySecurityYinsibaohuPage.dart';
import 'package:tencent_chat_push_for_china/tencent_chat_push_for_china.dart';
import 'package:tencent_cloud_chat_uikit/data_services/core/core_services.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  LoginPageState createState() {
    LoginPageState state = LoginPageState();
    state.isShowLoading = false;
    return state;
  }
}

class LoginPageState extends BaseState<LoginPage> {
  late TextEditingController phoneTextController = TextEditingController();
  late TextEditingController shareTextController = TextEditingController();
  late TextEditingController phoneCodeTextController = TextEditingController();
  final CoreServicesImpl _coreInstance = TIMUIKitCore.getInstance();

  Timer? countdownTimer;
  var countdownNum = 0.obs;
  late StreamSubscription wxlogin;
  var canWxLogin = false.obs;
  bool isWechatBind = false;

  Rx<bool> consentAgreement = Rx<bool>(false);
  @override
  void dispose() {
    countdownTimer?.cancel();
    countdownTimer = null;
    wxlogin.cancel();
    super.dispose();
  }

  loginTim() async {
    if (globalUserData?.token != null) {
      var response = await NetWork.postWithTokenHttp(Api.timUserSig);
      if (response["code"] == 1) {
        _coreInstance.login(
            userID: globalUserData!.code, userSig: response["data"]["sig"]);
      }
    }
  }

  @override
  void initData() {
    _coreInstance.init(
        sdkAppID:
            1400812295, // Replace 0 with the SDKAppID of your IM application when integrating
        language: LanguageEnum.zhHans, // 界面语言配置，若不配置，则跟随系统语言
        loglevel: LogLevelEnum.V2TIM_LOG_DEBUG,
        onTUIKitCallbackListener: (TIMCallback
            callbackValue) {}, // [建议配置，详见此部分](https://cloud.tencent.com/document/product/269/70746#callback)
        listener: V2TimSDKListener());
    wxlogin = fluwx.weChatResponseEventHandler
        .distinct((a, b) => a == b)
        .listen((res) {
      if (res is fluwx.WeChatAuthResponse) {
        if (res.code == null || res.code == '') return;
        Map<String, dynamic>? params = {
          'code': res.code,
          // 'platformType': 2,

          // 'appType': 1
        };
        if (isWechatBind) {
          wechatBind(params);
        } else {
          wechatLogin(params);
        }
      }
    });
    wxInstalled();
  }

  void wxInstalled() async {
    canWxLogin.value = await fluwx.isWeChatInstalled;
    // canWxLogin.value = true;
  }

  ///调用微信登录
  wechatAuth(bool isVerify) async {
    canWxLogin.value = await fluwx.sendWeChatAuth(
        scope: "snsapi_userinfo", state: 'hsm_wechat');
  }

  ///微信登录app
  wechatLogin(Map<String, dynamic>? params) async {
    var response = await NetWork.getHttp(Api.wechatLogin, params);
    if (response["code"] == 1) {}
  }

  ///绑定微信
  wechatBind(Map<String, dynamic>? params) async {
    var response = await NetWork.getHttp(Api.wechatLogin, params);
    if (response["code"] == 1) {
      var wechatBindresponse = await NetWork.postHttp(Api.wechatBind, {
        "phone": phoneTextController.text,
        "openid": response["data"]["openid"],
        "nickName": response["data"]["nickName"],
        "avatar": response["data"]["avatar"],
        "shareCode": shareTextController.text,
      });
      if (wechatBindresponse["code"] == 1) {
        LoginResponse loginResponse = LoginResponse.fromMap(wechatBindresponse);
        globalUserData = loginResponse.data;
        Serialization.writeUser(globalUserData!);
        loginTim();
        final bool isUploadSuccess =
            await ChannelPush.uploadToken(PushConfig.appInfo);
        print("Push token upload result: $isUploadSuccess");

        popWidget();
      }
    }
    isWechatBind = false;
  }

  ///获取验证码
  getPhoneCode() async {
    if (countdownNum > 0) {
      return;
    }
    if (phoneTextController.text.isEmpty) {
      showToast("手机号不能为空");
      return;
    }
    if (!Validate.isPhone(phoneTextController.text)) {
      showToast("请填写正确的手机号");
      return;
    }

    var response = await NetWork.postHttp(
        Api.smsSend, {"tel": phoneTextController.text, "channel": "login"});
    if (response["code"] == 1) {
      countdownNum.value = 59;
      countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          if (countdownNum > 0) {
            countdownNum.value--;
          } else {
            countdownNum.value = 0;

            countdownTimer?.cancel();
            countdownTimer = null;
          }
        }
      });
    }
  }

  smsLogin() async {
    if (!consentAgreement.value) {
      showToast("请先同意隐私政策和用户协议");
      return;
    }
    if (phoneTextController.text.isEmpty) {
      showToast("手机号不能为空");
      return;
    }
    if (!Validate.isPhone(phoneTextController.text)) {
      showToast("请填写正确的手机号");
      return;
    }
    if (phoneCodeTextController.text.isEmpty) {
      showToast("验证码不能为空");
      return;
    }
    FocusScope.of(context).unfocus();
    var response = await NetWork.postHttp(Api.smsLogin, {
      "tel": phoneTextController.text,
      "code": phoneCodeTextController.text
    });
    if (response["code"] == 1) {
      if ((response["data"] as Map).isEmpty) {
        Get.defaultDialog(
            confirmTextColor: Colors.white,
            title: "绑定提示",
            middleText: "您尚未绑定微信是否立刻绑定",
            textConfirm: "确定",
            textCancel: "取消",
            onConfirm: () {
              popWidget();
              isWechatBind = true;
              wechatAuth(true);
            });
        return;
      }
      LoginResponse loginResponse = LoginResponse.fromMap(response);
      if (loginResponse.data.openid.isEmpty) {
        Get.defaultDialog(
            confirmTextColor: Colors.white,
            title: "绑定提示",
            middleText: "您尚未绑定微信是否立刻绑定",
            textConfirm: "确定",
            textCancel: "取消",
            onConfirm: () {
              popWidget();
              isWechatBind = true;
              wechatAuth(true);
            });
      } else {
        globalUserData = loginResponse.data;
        Serialization.writeUser(globalUserData!);
        await loginTim();
        if (Platform.isIOS) {
          uploadBuzIDAndToken();
          ChannelPush.uploadToken(PushConfig.appInfo);
        }

        popWidget();
      }
    }
  }

  uploadBuzIDAndToken() async {
    int? businessID = await TimUiKitPushPlugin.getBuzId(PushConfig.appInfo);
    String token = await ChannelPush.getDeviceToken();
    if (token != "") {
      // Send token and businessID to Tencent Cloud IM Server. Example below:

      V2TimCallback v2TimCallback = await _coreInstance.setOfflinePushConfig(
          token: token, businessID: businessID);
      print(v2TimCallback);
    }
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: aFFFFCB34,
      resizeToAvoidBottomInset: false,
      body: Container(
        padding: EdgeInsets.only(top: 85.w, left: 50.w, right: 50.w),
        child: Column(
          children: <Widget>[
            Image.asset("loginIcon.png".imgAssts, width: 83.w, height: 83.w),
            Container(
              margin: EdgeInsets.only(bottom: 40.w),
              child: Text(
                "会商脉",
                style: TextStyle(
                    color: aFFB77B2A,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600),
              ),
            ),
            TextField(
              // cursorHeight: 12.w,
              controller: phoneTextController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.phone,
              style: TextStyle(
                textBaseline: TextBaseline.alphabetic,
                fontSize: 15.sp,
              ),
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(11) //限制长度
              ],
              decoration: InputDecoration(
                // filled: true,
                isCollapsed: true,
                border: const OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                contentPadding: EdgeInsets.only(
                    left: 8.w, right: 8.w, top: 9.w, bottom: 9.w),
                hintText: "输入手机号",
                hintStyle: TextStyle(color: aFFB77B2A, fontSize: 15.sp),
              ),
              onSubmitted: (text) {},
            ),
            SizedBox(
              height: 30.w,
            ),
            TextField(
              controller: phoneCodeTextController,
              textInputAction: TextInputAction.go,
              keyboardType: TextInputType.text,
              style: TextStyle(
                textBaseline: TextBaseline.alphabetic,
                fontSize: 15.sp,
              ),
              autocorrect: false,
              enableSuggestions: false,
              // inputFormatters: <TextInputFormatter>[
              //   LengthLimitingTextInputFormatter(1200) //限制长度
              // ],
              decoration: InputDecoration(
                // filled: true,
                isCollapsed: true,
                border: const OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                contentPadding: EdgeInsets.only(
                    left: 8.w, right: 8.w, top: 9.w, bottom: 9.w),
                hintText: "输入验证码",
                hintStyle: TextStyle(color: aFFB77B2A, fontSize: 15.sp),

                suffixIcon: Container(
                  margin: EdgeInsets.only(right: 8.w),
                  child: Obx(() {
                    return Button(
                      isPublicBtn: true,
                      child: countdownNum.value == 0
                          ? Text(
                              "获取验证码",
                              style: TextStyle(
                                  color: Colors.white, fontSize: 15.sp),
                            )
                          : Text(
                              "${countdownNum.value.toString().padLeft(2, "0")}秒后重发",
                              style: TextStyle(
                                  color: Colors.white, fontSize: 15.sp),
                            ),
                      onPressed: () {
                        getPhoneCode();
                      },
                    );
                  }),
                ),
                suffixIconConstraints:
                    BoxConstraints(maxWidth: 120.w, maxHeight: 22.w),
              ),
              onSubmitted: (text) {},
            ),
            SizedBox(
              height: 30.w,
            ),
            TextField(
              // cursorHeight: 12.w,
              controller: shareTextController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.phone,
              style: TextStyle(
                textBaseline: TextBaseline.alphabetic,
                fontSize: 15.sp,
              ),
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: <TextInputFormatter>[
                LengthLimitingTextInputFormatter(11) //限制长度
              ],
              decoration: InputDecoration(
                // filled: true,
                isCollapsed: true,
                border: const OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: aFFCA9124),
                ),
                contentPadding: EdgeInsets.only(
                    left: 8.w, right: 8.w, top: 9.w, bottom: 9.w),
                hintText: "分享码(非必填)",
                hintStyle: TextStyle(color: aFFB77B2A, fontSize: 15.sp),
              ),
              onSubmitted: (text) {},
            ),
            Container(
              margin: EdgeInsets.only(
                top: 44.w,
              ),
              child: Button(
                isPublicBtn: true,
                onPressed: () {
                  smsLogin();
                },
                color: aFFF08301,
                borderRadius: const BorderRadius.all(Radius.circular(3)),
                // gradient: const LinearGradient(
                //   begin: Alignment.centerLeft,
                //   end: Alignment.centerRight,
                //   stops: [0.0, 1.0],
                //   colors: [aFFCDB4A0, aFFBB937A],
                // ),
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(bottom: 2.w),
                  width: 138.w,
                  height: 35.w,
                  child: Text(
                    "登        录",
                    maxLines: 1,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Obx(() => SizedBox(
                            width: 16.w,
                            child: Checkbox(
                                value: consentAgreement.value,
                                onChanged: (onChanged) {
                                  consentAgreement.value = onChanged!;
                                }),
                          )),
                      Container(
                        margin: EdgeInsets.only(right: 4.w, left: 4.w),
                        child: Text(
                          "同意",
                          style: TextStyle(
                            color: aFFB77B2A,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      Button(
                        isPublicBtn: true,
                        onPressed: () {
                          pushWidget(MySecurityFuwuxieyiPage());
                        },
                        child: Text(
                          "用户协议",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(right: 4.w, left: 4.w),
                        child: Text(
                          "和",
                          style: TextStyle(
                            color: aFFB77B2A,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      Button(
                          isPublicBtn: true,
                          onPressed: () {
                            pushWidget(MySecurityYinsibaohuPage());
                          },
                          child: Text(
                            "隐私政策",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600),
                          ))
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 50.w, top: 108.w),
                    child: Image.asset("loginTable.png".imgAssts,
                        width: 281.w, height: 58.w),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
