import 'dart:async';
import 'dart:io';

import 'package:alipay_kit/alipay_kit.dart';
import 'package:fluwx/fluwx.dart';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CertifiedMemberModel.dart';
import 'package:hsm/model/CertifiedMemberModelResponse.dart';
import 'package:hsm/service/Pay.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

///认证会员
class CertifiedMemberPage extends StatefulWidget {
  const CertifiedMemberPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CertifiedMemberPageState createState() {
    CertifiedMemberPageState state = CertifiedMemberPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class CertifiedMemberPageState extends BaseState<CertifiedMemberPage> {
  CertifiedMemberModel certifiedMemberModel = CertifiedMemberModel();

  late final StreamSubscription<AlipayResp> _alipaySubs;
  late final StreamSubscription<BaseWeChatResponse> _weChatPaySubs;

  CertifiedMemberModelRes? certifiedMemberModelRes;

  @override
  void initData() {
    getMemberDetail();
    _alipaySubs =
        AlipayKitPlatform.instance.payResp().listen(PayService.alipayListen);
    _weChatPaySubs =
        weChatResponseEventHandler.listen(PayService.wechatpayListen);
  }

  @override
  void dispose() {
    super.dispose();
    _alipaySubs.cancel();
    _weChatPaySubs.cancel();
  }

  getMemberDetail() async {
    var response = await NetWork.getHttp(Api.memberDetail);
    if (response["code"] == 1) {
      if ((response["data"] as Map).isNotEmpty) {
        CertifiedMemberModelResponse certifiedMemberModelResponse =
            CertifiedMemberModelResponse.fromMap(response);
        certifiedMemberModelRes = certifiedMemberModelResponse.data;
      }
    }
    dismissLoading();
  }

  copyWechat() async {
    var response = await NetWork.getHttp(Api.businessWxcodePlatform);
    if (response["code"] == 1) {
      Clipboard.setData(ClipboardData(text: response["data"]["wxcode"]));
      showToast("复制完成");
    }
  }

  sendMemberCerify() async {
    if (certifiedMemberModel.payment!.isEmpty) {
      showToast("请选择支付方式");
      return;
    }
    if (certifiedMemberModelRes!.isPayed) {
      var response = await NetWork.postWithTokenHttp(
          Api.memberRenew, {"payment": certifiedMemberModel.payment});
      if (response["code"] == 1) {
        CertifiedMemberModelResponse certifiedMemberModelResponse =
            CertifiedMemberModelResponse.fromMap(response);
        if (certifiedMemberModelResponse.data.isPayed) {
          popWidget();
        } else {
          PayService.TradePay(certifiedMemberModel.payment!,
              certifiedMemberModelResponse.data.no);
        }
      }
      return;
    }

    if (certifiedMemberModel.realName!.isEmpty) {
      showToast("请填写你的真实姓名");
      return;
    }
    if (certifiedMemberModel.certificateType!.isEmpty) {
      showToast("请选择身份类型");
      return;
    }
    if (certifiedMemberModel.certificateNo!.isEmpty) {
      showToast("请填写你的证件号码");
      return;
    }
    if (certifiedMemberModel.certificateFront!.isEmpty) {
      showToast("请上传正面图");
      return;
    }
    if (certifiedMemberModel.certificateBack!.isEmpty) {
      showToast("请上传背面图");
      return;
    }
    if (certifiedMemberModel.companyLicense!.isEmpty &&
        certifiedMemberModel.companySignature!.isEmpty) {
      showToast("请上传执照或者盖章证明");
      return;
    }

    var response = await NetWork.postWithTokenHttp(
        Api.memberVerify, certifiedMemberModel.toMap());
    if (response["code"] == 1) {
      CertifiedMemberModelResponse certifiedMemberModelResponse =
          CertifiedMemberModelResponse.fromMap(response);
      if (certifiedMemberModelResponse.data.isPayed) {
        popWidget();
      } else {
        PayService.TradePay(certifiedMemberModel.payment!,
            certifiedMemberModelResponse.data.no);
      }
    }
  }

  Widget initView(BuildContext context) {
    return WillPopScope(
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.white,
            elevation: 0.8,
            title: Text(
              "会员认证",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600),
            ),
            leading: Builder(
              builder: (BuildContext context) {
                return IconButton(
                  icon: Image.asset("back.png".imgAssts,
                      width: 9.w, height: 15.w),
                  onPressed: () async {
                    bool? isBack = await Get.defaultDialog(
                        confirmTextColor: Colors.white,
                        title: "退出提醒",
                        middleText: "是否退出认证页面",
                        textConfirm: "确定",
                        textCancel: "取消",
                        onConfirm: () {
                          popWidget(obj: true);
                        });
                    if (isBack == true) {
                      popWidget();
                    }
                  },
                  tooltip:
                      MaterialLocalizations.of(context).openAppDrawerTooltip,
                );
              },
            ),
          ),
          body: CustomScrollView(
            slivers: [
              getHeard(),
              if (certifiedMemberModelRes!.isPayed == false)
                getCertifiedMemberWidget(),
              getPayWidget(),
            ],
          ),
        ),
        onWillPop: () async {
          return await Get.defaultDialog(
              confirmTextColor: Colors.white,
              title: "退出提醒",
              middleText: "是否退出认证页面",
              textConfirm: "确定",
              textCancel: "取消",
              onConfirm: () {
                popWidget(obj: true);
              });
        });
  }

  getHeard() {
    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
        ),
        child: Image.asset(
          "renzhegntou.png".imgAssts,
          width: double.infinity,
        ),
      ),
    );
  }

  getCertifiedMemberWidget() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(top: 12.w),
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          getItemWidget(
            title: "真实姓名",
            rightWidget: Container(
              padding: EdgeInsets.only(left: 8.w, right: 12.w),
              child: getInPutWidget(certifiedMemberModel.realName,
                  onChanged: (str) {
                certifiedMemberModel.realName = str;
              }),
            ),
          ),
          getItemWidget(
            title: "身份类型",
            bottom: 8.w,
            rightWidget: Container(
              padding: EdgeInsets.only(
                left: 8.w,
              ),
              height: 24.w,
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                    icon: Padding(
                      padding: EdgeInsets.only(
                        right: 8.w,
                      ),
                      child: Image.asset(
                        "rarr.png".imgAssts,
                        width: 5.w,
                        height: 8.w,
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: "身份证",
                        child: Text(
                          "身份证",
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ),
                      DropdownMenuItem(
                        value: "护照",
                        child: Text("护照", style: TextStyle(fontSize: 11.sp)),
                      ),
                    ],
                    hint: SizedBox(
                      width: 34.w,
                      child: Text(
                        certifiedMemberModel.certificateType!.isEmpty
                            ? "请选择"
                            : certifiedMemberModel.certificateType!,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(fontSize: 11.sp),
                      ),
                    ),
                    onChanged: (value) {
                      certifiedMemberModel.certificateType = value;
                      setState(() {});
                    }),
              ),
            ),
          ),
          getItemWidget(
            title: "证件号码",
            rightWidget: Container(
              padding: EdgeInsets.only(left: 8.w, right: 12.w),
              child: getInPutWidget(certifiedMemberModel.certificateNo,
                  onChanged: (str) {
                certifiedMemberModel.certificateNo = str;
              }),
            ),
          ),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          Container(
            margin: EdgeInsets.only(left: 14.w, bottom: 26.w, top: 17.w),
            child: Text(
              "证件照片",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Button(
                onPressed: () {
                  getImageFile((response) {
                    certifiedMemberModel.certificateFront = response!.key;
                    setState(() {});
                  });
                },
                child: certifiedMemberModel.certificateFront!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: certifiedMemberModel.certificateFront!.imgURL,
                        fit: BoxFit.fill,
                        width: 131.w,
                        height: 91,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      )
                    : Image.asset("点击上传正面图.png".imgAssts,
                        width: 131.w, height: 91),
              ),
              Button(
                onPressed: () {
                  getImageFile((response) {
                    certifiedMemberModel.certificateBack = response!.key;
                    setState(() {});
                  });
                },
                child: certifiedMemberModel.certificateBack!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: certifiedMemberModel.certificateBack!.imgURL,
                        fit: BoxFit.fill,
                        width: 131.w,
                        height: 91,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      )
                    : Image.asset("点击上传背面图.png".imgAssts,
                        width: 131.w, height: 91),
              )
            ],
          ),
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 25.w),
            color: "#FFFFF8F0".toColor,
            padding: EdgeInsets.only(left: 14.w, top: 10.w, bottom: 10.w),
            child: Text(
              "温馨提示：上传图片必须真实且字体清晰、边框完整",
              style: TextStyle(
                  color: "#FFA85E31".toColor,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            margin: EdgeInsets.only(left: 14.w, bottom: 26.w, top: 17.w),
            child: Text(
              "单位执照或盖章证明",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Button(
                onPressed: () {
                  getImageFile((response) {
                    certifiedMemberModel.companyLicense = response!.key;
                    setState(() {});
                  });
                },
                child: certifiedMemberModel.companyLicense!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: certifiedMemberModel.companyLicense!.imgURL,
                        fit: BoxFit.fill,
                        width: 131.w,
                        height: 91,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      )
                    : Image.asset(" 上传执照.png".imgAssts,
                        width: 131.w, height: 91),
              ),
              Button(
                onPressed: () {
                  getImageFile((response) {
                    certifiedMemberModel.companySignature = response!.key;
                    setState(() {});
                  });
                },
                child: certifiedMemberModel.companySignature!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: certifiedMemberModel.companySignature!.imgURL,
                        fit: BoxFit.fill,
                        width: 131.w,
                        height: 91,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      )
                    : Image.asset("上传证明.png".imgAssts,
                        width: 131.w, height: 91),
              )
            ],
          ),
        ],
      ),
    );
  }

  getPayWidget() {
    return SliverToBoxAdapter(
        child: Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(top: 26.w),
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          if (certifiedMemberModelRes!.isPayed)
            getItemWidget(
              title: "认证时效",
              rightWidget: Container(
                padding: EdgeInsets.only(left: 8.w, right: 12.w),
                child: Container(
                  child: Text(
                    "${certifiedMemberModelRes!.updatedAt.utcYmdhm} —— ${certifiedMemberModelRes!.expireTime.utcYmdhm}",
                    style: TextStyle(
                        color: "#FFA85E31".toColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "真实身份认证费：",
                    style: TextStyle(
                      color: aFF333333,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(bottom: 2.w),
                  child: Text(
                    "98",
                    style: TextStyle(
                        color: "#FFA85E31".toColor,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  child: Text(
                    "元/年",
                    style: TextStyle(
                      color: aFF333333,
                      fontSize: 13.sp,
                    ),
                  ),
                )
              ],
            ),
          ),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          Container(
              padding: EdgeInsets.only(
                  left: 14.w, top: 18.w, bottom: 23.w, right: 18.w),
              child: Row(
                children: [
                  Container(
                    margin: EdgeInsets.only(right: 12.w),
                    child: Image.asset(
                      "认证标识.png".imgAssts,
                      width: 101.w,
                      height: 101.w,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "每年将随机抽取300位活跃认证会员，给予现金一万元奖励或杭州四天三晚游奖励（机票/车票+酒店住宿）",
                          style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(top: 18.w),
                          child: Text(
                            "注：可免费向客服索取认证会员纪念章",
                            style: TextStyle(
                              color: "#FFC09C84".toColor,
                              fontSize: 11.sp,
                            ),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              )),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              certifiedMemberModel.payment = "wechat";
              setState(() {});
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("wechatPay.png".imgAssts,
                      width: 24.w, height: 21.w),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 9.w),
                      child: Text("微信支付",
                          style: TextStyle(color: aFF333333, fontSize: 15.sp)),
                    ),
                  ),
                  Container(
                    child: Row(
                      children: [
                        Container(
                          margin: EdgeInsets.only(right: 5.w),
                          child: Image.asset(
                            certifiedMemberModel.payment!.contains("wechat")
                                ? "didselect.png".imgAssts
                                : "disselect.png".imgAssts,
                            width: 20.w,
                            height: 20.w,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 0.48.w,
            width: double.infinity,
            color: aFFF1F1F1,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              certifiedMemberModel.payment = "alipay";
              setState(() {});
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("alipay.png".imgAssts, width: 24.w, height: 21.w),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 9.w),
                      child: Text("支付宝支付",
                          style: TextStyle(color: aFF333333, fontSize: 15.sp)),
                    ),
                  ),
                  Container(
                    child: Row(
                      children: [
                        Container(
                          margin: EdgeInsets.only(right: 5.w),
                          child: Image.asset(
                            certifiedMemberModel.payment!.contains("alipay")
                                ? "didselect.png".imgAssts
                                : "disselect.png".imgAssts,
                            width: 20.w,
                            height: 20.w,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 0.48.w,
            width: double.infinity,
            color: aFFF1F1F1,
          ),
          Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(top: 32.w, bottom: 32.w),
            child: Button(
              isPublicBtn: true,
              onPressed: () {
                sendMemberCerify();
              },
              borderRadius: const BorderRadius.all(Radius.circular(3)),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 1.0],
                colors: [aFFCDB4A0, aFFBB937A],
              ),
              child: Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(bottom: 2.w),
                width: 95.w,
                height: 35.w,
                child: Text(
                  certifiedMemberModelRes!.isPayed ? "立即续费" : "提交审核",
                  maxLines: 1,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.only(
                left: 17.w, top: 20.w, bottom: 20.w, right: 25.w),
            width: double.infinity,
            color: aFFF1F1F1,
            child: Text(
              "有实力、有资源、有意向建设全国338个地级市、334个县\n级市、2856个区县的社群组织、行业集群，发展全国资源\n和渠道的互联互通的伙伴请复制微信沟通申请为贵宾伙伴。",
              style: TextStyle(color: "#FFC09C84".toColor, fontSize: 12.sp),
            ),
          ),
          Container(
            margin: EdgeInsets.only(
                top: 14.w, left: 15.w, right: 15.w, bottom: 110.w),
            padding: EdgeInsets.only(left: 32.w, bottom: 24.w),
            constraints: BoxConstraints(minWidth: 344.w),
            height: 150.w,
            decoration: BoxDecoration(
                image: DecorationImage(image: "贵宾背景.png".asstsImg)),
            alignment: Alignment.bottomLeft,
            child: Button(
              onPressed: () {
                copyWechat();
              },
              child: Container(
                padding: EdgeInsets.only(
                    left: 12.w, top: 4.w, bottom: 6.w, right: 12.w),
                decoration: BoxDecoration(color: "#FFFBEFCD".toColor),
                child: Text(
                  "复制微信",
                  maxLines: 1,
                  style: TextStyle(
                    color: aFF333333,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    ));
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = aFF666666,
      String hitText = "请填写",
      Color hitTextColor = aFF666666,
      void Function(String? str)? onChanged,
      TextInputAction textInputAction = TextInputAction.next,
      int maxLength = 24,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
      ),
      child: TextField(
        textAlign: TextAlign.right,
        controller: TextEditingController(text: initText),
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: textInputAction,
        keyboardType: TextInputType.text,
        inputFormatters: inputFormats,
        decoration: getInputDecoration(hitText, hitTextColor: hitTextColor),
        onChanged: (str) {
          if (onChanged != null) {
            onChanged(str);
          }
        },
      ),
    );
  }

  InputDecoration getInputDecoration(String hintText,
      {Color hitTextColor = aFF666666}) {
    return InputDecoration(
      isCollapsed: true,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.only(
        left: 8.w,
      ),
      hintText: hintText,
      hintStyle: TextStyle(color: hitTextColor, fontSize: 12.sp),
    );
  }

  Widget getItemWidget(
      {required String title,
      required Widget rightWidget,
      double top = 16,
      double bottom = 16,
      Widget? subtitle}) {
    return Column(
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
              Container(
                margin: EdgeInsets.only(
                  left: 14.w,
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
              )),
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
    );
  }

  getImageFile(void Function(PutResponse? response) fn) {
    FocusScope.of(context).unfocus();

    Get.bottomSheet(
        Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.panorama),
                title: const Text('相册'),
                onTap: () async {
                  popWidget();
                  List<String>? photosPaths =
                      await getPicture(Permission.photos, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('相机'),
                onTap: () async {
                  popWidget();

                  List<String>? photosPaths =
                      await getPicture(Permission.camera, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white);
  }
}
