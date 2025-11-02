import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/model/SettingPrivacy.dart';

class MyPrivacySetting extends StatefulWidget {
  const MyPrivacySetting({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MyPrivacySetting> {
  SettingPrivacyDetail detail = SettingPrivacyDetail();
  Timer? countdownTimer;
  var countdownNum = 0.obs;
  String phone = "";
  String code = "";
  bool loading = false;

  @override
  void initState() {
    _init();
    super.initState();
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    countdownTimer = null;
    super.dispose();
  }

  Future<void> _init() async {
    final result = await NetWork.getWithTokenHttp(Api.userSettingPrivacy);
    if (result['code'] == 1) {
      SettingPrivacyResponse res = SettingPrivacyResponse.fromMap(result);
      detail = res.data!;
      setState(() {});
    }
  }

  ///获取验证码
  getPhoneCode() async {
    if (countdownNum > 0) {
      return;
    }
    if (phone.isEmpty) {
      showToast("手机号不能为空");
      return;
    }
    if (!Validate.isPhone(phone)) {
      showToast("请填写正确的手机号");
      return;
    }

    var response =
        await NetWork.postHttp(Api.smsSend, {"tel": phone, "channel": "login"});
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

  Future<void> _onSave() async {
    if (loading) return;
    loading = true;
    final result =
        await NetWork.postWithTokenHttp(Api.userSettingPrivacy, detail.toMap());
    if (result["code"] == 1) {
      showToast("设置更新成功");
    }
    loading = false;
  }

  Future<void> getUserInfoData() async {
    var response = await NetWork.getWithTokenHttp(Api.authUserInfo);
    if (response["code"] == 1) {
      globalUserData = UserData.fromMap(response["data"]);
      Serialization.writeUser(globalUserData!);
      setState(() {});
    }
  }

  Future<void> _updatePhone() async {
    if (loading) return;
    loading = true;
    final result = await NetWork.putWithTokenHttp(Api.authUserPhone, {
      "newTel": phone,
      "code": code,
    });
    if (result["code"] == 1) {
      showToast("更新手机号成功");
      getUserInfoData();
    } else {
      showToast(result["msg"]);
    }
    loading = false;
  }

  Future<void> _onUpdatePhone() async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("更新手机号"),
          content: Container(
            height: 140.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                TextField(
                  // cursorHeight: 12.w,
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
                  onChanged: (value) {
                    setState(() {
                      phone = value;
                    });
                  },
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
                TextField(
                  textInputAction: TextInputAction.go,
                  keyboardType: TextInputType.text,
                  style: TextStyle(
                    textBaseline: TextBaseline.alphabetic,
                    fontSize: 15.sp,
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(8) //限制长度
                  ],
                  onChanged: (value) {
                    setState(() {
                      code = value;
                    });
                  },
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
                    contentPadding:
                        EdgeInsets.only(left: 8.w, top: 9.w, bottom: 9.w),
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
                                      color: Colors.black54, fontSize: 12.sp),
                                )
                              : Text(
                                  "${countdownNum.value.toString().padLeft(2, "0")}秒后重发",
                                  style: TextStyle(
                                      color: Colors.black54, fontSize: 12.sp),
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
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () async {
                await _updatePhone();
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                Get.back();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "隐私设置",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: detail.allowCopyPhoneForFriend == null
          ? Container()
          : Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '商友可复制手机号',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: detail.allowCopyPhoneForFriend!,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              detail.allowCopyPhoneForFriend = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '商友可复制微信号',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: detail.allowCopyWxcodeForFriend!,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              detail.allowCopyWxcodeForFriend = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '组织成员和盟友可复制手机号',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: detail.allowCopyPhoneForOrg!,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              detail.allowCopyPhoneForOrg = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '组织成员和盟友可复制微信号',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: detail.allowCopyWxcodeForOrg!,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              detail.allowCopyWxcodeForOrg = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '所有商友可查看我的地址',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: detail.allowViewAddressForFriend!,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              detail.allowViewAddressForFriend = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => _onUpdatePhone(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '更新手机号',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          Text(
                            globalUserData!.phone,
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                      top: 10.w,
                    ),
                    width: 360.w,
                    child: ElevatedButton(
                      onPressed: _onSave,
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                            HexColor("#BC947B")), //背景颜色
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white), //字体颜色
                        overlayColor: MaterialStateProperty.all(
                            const Color(0xffFFF8E5)), // 高亮色
                        shadowColor: MaterialStateProperty.all(
                            const Color(0xffffffff)), //阴影颜色
                        elevation: MaterialStateProperty.all(0), //阴影值
                        textStyle: MaterialStateProperty.all(
                            const TextStyle(fontSize: 12)), //字体
                        side: MaterialStateProperty.all(const BorderSide(
                            width: 1, color: Color(0xffffffff))), //边框
                        shape: MaterialStateProperty.all(
                          const StadiumBorder(
                              side: BorderSide(
                            //设置 界面效果
                            style: BorderStyle.solid,
                            color: Color(0xffFF7F24),
                          )),
                        ),
                        //圆角弧度/圆形弧度
                      ),
                      child: const Text('确定'),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
