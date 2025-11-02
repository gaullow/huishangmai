import 'dart:async';
import 'dart:io';

import 'package:alipay_kit/alipay_kit.dart';
import 'package:fluwx/fluwx.dart';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CreatDynamicModel.dart';
import 'package:hsm/model/CreatDynamicResponse.dart';
import 'package:hsm/model/GetXBalanceModel.dart';
import 'package:hsm/service/Pay.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:hsm/tool/UserTextInputFormatter.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'DynamicListWidget.dart';

class CreatDynamicPage extends StatefulWidget {
  const CreatDynamicPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatDynamicPageState createState() {
    CreatDynamicPageState state = CreatDynamicPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatDynamicPageState extends BaseState<CreatDynamicPage> {
  GetXBalanceController getXBalanceController = Get.find();
  var currentIndex = 0.obs;
  var creatDynamicModel = CreatDynamicModel().obs;

  RxList<String?> selectImagePath = RxList<String>();

  int maxImgLength = 9;

  var agreement = false.obs;
  var convention = false.obs;

  ///总金额
  var totalAmount = 0.0.obs;

  ///服务费
  var totalFees = 0.0.obs;

  var startingPrice = 0.1.obs;

  late final StreamSubscription<AlipayResp> _alipaySubs;
  late final StreamSubscription<BaseWeChatResponse> _weChatPaySubs;
  @override
  void initData() {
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

  sendDynamicData() async {
    if (creatDynamicModel.value.content == null || selectImagePath.isEmpty) {
      showToast("请添加动态内容或者图片");
      return;
    }

    if (creatDynamicModel.value.pubQuantity! < 100) {
      showToast("请修改投放人数");
      return;
    }

    if (creatDynamicModel.value.payment.isEmpty) {
      showToast("请选择支付方式");
      return;
    }
    creatDynamicModel.value.pubMoney =
        ((creatDynamicModel.value.pubQuantity ?? 100) *
            creatDynamicModel.value.viewIncome! /
            0.8);

    creatDynamicModel.value.photos = selectImagePath.join(",");

    var response = await NetWork.postWithTokenHttp(
        Api.publishDynamicCreate, creatDynamicModel.value.toNetMap());
    if (response["code"] == 1) {
      CreatDynamicResponse creatDynamicResponse =
          CreatDynamicResponse.fromMap(response);
      if (creatDynamicResponse.data.isPayed) {
        popWidget();
      } else {
        PayService.TradePay(
            creatDynamicResponse.data.payment, creatDynamicResponse.data.no);
      }
    }
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(
        () => Column(
          children: [
            Container(
              height: 44.w,
              decoration: BoxDecoration(
                  border: Border.all(color: aFFBB937A, width: 0.5),
                  borderRadius: BorderRadius.all(2.rdus)),
              child: Row(
                children: [
                  Expanded(
                    child: Button(
                        debouncedOn: false,
                        onPressed: () {
                          currentIndex.value = 0;
                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: double.infinity,
                          height: double.infinity,
                          color: currentIndex.value == 0
                              ? aFFBB937A
                              : Colors.white,
                          child: Text(
                            "发布动态",
                            style: TextStyle(
                                fontSize: 13.sp,
                                color: currentIndex.value == 0
                                    ? Colors.white
                                    : aFFBB937A),
                          ),
                        )),
                  ),
                  Expanded(
                    child: Button(
                      debouncedOn: false,
                      onPressed: () {
                        currentIndex.value = 1;
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: double.infinity,
                        height: double.infinity,
                        color:
                            currentIndex.value == 1 ? aFFBB937A : Colors.white,
                        child: Text(
                          "已发动态",
                          style: TextStyle(
                              fontSize: 13.sp,
                              color: currentIndex.value == 1
                                  ? Colors.white
                                  : aFFBB937A),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: currentIndex.value == 0
                  ? CustomScrollView(
                      slivers: [
                        getEditDynamicWidget(),
                        if (globa_isShow) getDynamicIncomeWidget(),
                        getSendButtonEditTextFieldWidget(),
                      ],
                    )
                  : DynamicListWidget(),
            ),
          ],
        ),
      ),
    );
  }

  getEditDynamicWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(
                top: 12.w, left: 12.w, right: 18.w, bottom: 12.w),
            color: aFFEEEEEE,
            child: Text(
              "你的商友、你创建的、加入的、结盟的成员会看到你发布的动态朋友圈\n在你的个人名片里可查看动态发布记录",
              style: TextStyle(color: aFF7D563E, fontSize: 11.sp),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 20.w),
            child: getInPutWidget(
                creatDynamicModel.value.content == null
                    ? "要投放的内容..."
                    : creatDynamicModel.value.content!,
                maxLength: 9999, onChanged: (value) {
              creatDynamicModel.value.content = value;
            },
                textAlign: TextAlign.left,
                maxLines: 20,
                // minLines: 10,
                textInputAction: TextInputAction.send,
                keyboardType: TextInputType.multiline),
          ),
          Container(
            margin: EdgeInsets.only(top: 20.w, left: 12.w, right: 12.w),
            width: double.infinity,
            child: Obx(() => Wrap(
                  // direction: Axis.vertical,
                  // alignment: WrapAlignment.center,
                  // runAlignment: WrapAlignment.center,
                  // crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12.w,
                  runSpacing: 12.w,
                  children: getAddImageButtonWidgetList(),
                )),
          )
        ],
      ),
    );
  }

  getAddImageButtonWidgetList() {
    List<Widget> imageList = [];
    Button addbutton = Button(
      onPressed: () {
        if (selectImagePath.isEmpty) {
          Get.bottomSheet(
              Container(
                child: Wrap(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.panorama),
                      title: const Text('图片'),
                      onTap: () async {
                        popWidget();
                        getImageFile((response) {
                          selectImagePath.add(response!.key);
                        });
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.camera_alt),
                      title: const Text('视频'),
                      onTap: () async {
                        popWidget();
                        getVideoFile((response) {
                          selectImagePath.add(response!.key);
                        });
                      },
                    ),
                  ],
                ),
              ),
              backgroundColor: Colors.white);
        } else {
          getImageFile((response) {
            selectImagePath.add(response!.key);
          });
        }
      },
      child: Image.asset(
        "addButtonImg.png".imgAssts,
        width: 80.w,
        height: 80.w,
      ),
    );

    for (var i = 0; i < selectImagePath.length; i++) {
      var element = selectImagePath[i];
      imageList.add(
        Button(
          onPressed: () {
            if (selectImagePath.length == 1) {
              Get.bottomSheet(
                  Container(
                    child: Wrap(
                      children: <Widget>[
                        ListTile(
                          leading: const Icon(Icons.panorama),
                          title: const Text('图片'),
                          onTap: () async {
                            popWidget();
                            getImageFile((response) {
                              selectImagePath[i] = response!.key;
                            });
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.camera_alt),
                          title: const Text('视频'),
                          onTap: () async {
                            popWidget();
                            getVideoFile((response) {
                              selectImagePath[i] = response!.key;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  backgroundColor: Colors.white);
            } else {
              getImageFile(
                (response) {
                  selectImagePath[i] = response!.key;
                },
                imgMaxLength: 1,
              );
            }
          },
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: aFFECECEC, borderRadius: BorderRadius.all(5.rdus)),
            width: 80.w,
            height: 80.w,
            child: Stack(
              children: [
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      color: aFFECECEC, borderRadius: BorderRadius.all(5.rdus)),
                  width: 80.w,
                  height: 80.w,
                  child: CachedNetworkImage(
                    imageUrl:
                        element!.isVideo ? element.videoImg : element.imgURL,
                    fit: BoxFit.fill,
                    width: 80.w,
                    height: 80.w,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
                element.isVideo
                    ? const Positioned(
                        child: Icon(
                          Icons.play_circle_outlined,
                          // color: aFFF80303,
                        ),
                      )
                    : const SizedBox(),
                Positioned(
                  top: -10.w,
                  right: -10.w,
                  child: IconButton(
                    onPressed: () {
                      selectImagePath.remove(element);
                    },
                    icon: const Icon(
                      Icons.remove_circle_rounded,
                      color: aFFF80303,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    }

    if (selectImagePath.isEmpty ||
        (selectImagePath.length < maxImgLength &&
            !selectImagePath.first!.isVideo)) {
      imageList.add(addbutton);
    }
    return imageList;
  }

  getVideoFile(void Function(PutResponse? response) fn) {
    Get.bottomSheet(
        Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.panorama),
                title: const Text('相册'),
                onTap: () async {
                  popWidget();
                  Map? videoPaths = await getVideo(Permission.photos, 1);
                  if (videoPaths != null && videoPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(videoPaths["videoFilePath"]));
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
                  Map? videoPaths = await getVideo(Permission.camera, 1);
                  if (videoPaths != null && videoPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(videoPaths["videoFilePath"]));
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

  getImageFile(void Function(PutResponse? response) fn,
      {int imgMaxLength = -1}) {
    imgMaxLength = imgMaxLength == -1
        ? maxImgLength - selectImagePath.length
        : imgMaxLength;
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
                      await getPicture(Permission.photos, imgMaxLength);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    for (var element in photosPaths) {
                      PutResponse? response =
                          await ImageUpload.instance.uploadFile(File(element));
                      if (response != null) {
                        fn(response);
                      }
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

  getDynamicIncomeWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            child: getItemWidget(
              title: "投放人数",
              rightWidget: Row(children: [
                Expanded(
                  child: getInPutWidget(
                      creatDynamicModel.value.pubQuantity == null
                          ? "（100人起）"
                          : creatDynamicModel.value.pubQuantity.toString(),
                      inputFormatter:
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      onChanged: (str) {
                    if (str!.isNotEmpty) {
                      creatDynamicModel.value.pubQuantity = int.parse(str);
                      totalAmount.value =
                          ((creatDynamicModel.value.pubQuantity ?? 100) *
                              creatDynamicModel.value.viewIncome! /
                              0.8);
                      totalFees.value =
                          ((creatDynamicModel.value.pubQuantity ?? 100) *
                              creatDynamicModel.value.viewIncome! /
                              0.8 *
                              0.2);
                    }
                  }),
                ),
                Text(
                  "人",
                  style: TextStyle(color: aFF333333, fontSize: 14.sp),
                )
              ]),
            ),
          ),
          Container(
            child: getItemWidget(
                title: "用户查看收益",
                subtitle: Obx(
                  () => Container(
                    margin: EdgeInsets.only(left: 12.w, bottom: 10.w),
                    child: Text(
                      "投放金额: ${totalAmount.toStringAsFixed(2)}元（服务费${totalFees.toStringAsFixed(2)}元）",
                      style: TextStyle(
                        color: aFF999999,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ),
                rightWidget: Row(
                  children: [
                    Expanded(
                      child: getInPutWidget(
                          creatDynamicModel.value.viewIncome == null
                              ? "（0.1元起）"
                              : creatDynamicModel.value.viewIncome!
                                  .toStringAsFixed(1),
                          inputFormatter: UserNumberTextInputFormatter(),
                          onChanged: (str) {
                        if (str!.isNotEmpty) {
                          creatDynamicModel.value.viewIncome =
                              double.parse(str);
                          totalAmount.value =
                              ((creatDynamicModel.value.pubQuantity ?? 100) *
                                  creatDynamicModel.value.viewIncome! /
                                  0.8);
                          totalFees.value =
                              ((creatDynamicModel.value.pubQuantity ?? 100) *
                                  creatDynamicModel.value.viewIncome! /
                                  0.8 *
                                  0.2);
                        }
                      }),
                    ),
                    Text(
                      "元",
                      style: TextStyle(color: aFF333333, fontSize: 14.sp),
                    )
                  ],
                )),
          ),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              creatDynamicModel.update((val) {
                creatDynamicModel.value.payment = "wechat";
              });
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("wechatPay.png".imgAssts, height: 20.w),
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
                          child: Obx(
                            () => Image.asset(
                              creatDynamicModel.value.payment.contains("wechat")
                                  ? "didselect.png".imgAssts
                                  : "disselect.png".imgAssts,
                              width: 20.w,
                              height: 20.w,
                            ),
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
              creatDynamicModel.update((val) {
                creatDynamicModel.value.payment = "alipay";
              });
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("alipay.png".imgAssts, height: 20.w),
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
                            child: Obx(
                              () => Image.asset(
                                creatDynamicModel.value.payment
                                        .contains("alipay")
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            )),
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
              creatDynamicModel.update((val) {
                creatDynamicModel.value.payment = "balance";
              });
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("hsmPay.png".imgAssts, width: 24.w, height: 21.w),
                  Expanded(
                    child: Obx(
                      () => Container(
                          margin: EdgeInsets.only(left: 9.w),
                          child: Text.rich(
                            TextSpan(
                                text: "账户余额支付",
                                style: TextStyle(
                                    color: aFF333333, fontSize: 15.sp),
                                children: [
                                  TextSpan(
                                    text:
                                        "（账户余额：${getXBalanceController.balanceInfo.value.balance}元）",
                                    style: TextStyle(
                                        color: aFF333333, fontSize: 12.sp),
                                  ),
                                ]),
                          )),
                    ),
                  ),
                  Container(
                    child: Row(
                      children: [
                        Container(
                            margin: EdgeInsets.only(right: 5.w),
                            child: Obx(
                              () => Image.asset(
                                creatDynamicModel.value.payment.contains("hsm")
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  getSendButtonEditTextFieldWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          if (globa_isShow)
            Container(
              padding: EdgeInsets.only(left: 15.w, top: 20.w, bottom: 20.w),
              color: aFFF7F6FB,
              height: 80.w,
              width: double.infinity,
              child: Text("说明：用户查看收益可设定0.1元起的任意金额，投放的查看人数不能低于100人。",
                  style: TextStyle(color: aFF666666, fontSize: 10.sp)),
            ),

          //确定按钮
          Container(
            margin: EdgeInsets.only(top: 25.w, bottom: 10.w),
            child: Button(
              onPressed: () {
                sendDynamicData();
              },
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 1.0],
                colors: [aFFCDB4A0, aFFBB937A],
              ),
              padding: EdgeInsets.only(
                  left: 18.w, right: 18.w, top: 10.w, bottom: 10.w),
              border: Border.all(color: aFF9C7A64, width: 0.5),
              borderRadius: BorderRadius.all(8.rdus),
              child: Text(
                "直接发布",
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
              ),
            ),
          ),
          SizedBox(
            height: 40.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CheckboxTheme(
                  data: CheckboxThemeData(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100)),
                  ),
                  child: Obx(() => Checkbox(
                      value: agreement.value,
                      onChanged: (value) {
                        agreement.value = value!;
                      })),
                ),
                Button(
                  child: Text(
                    "同意《会商脉广告投放协议》",
                    style: TextStyle(fontSize: 11.w, color: aFF333333),
                  ),
                )
              ],
            ),
          ),
          SizedBox(
            height: 40.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CheckboxTheme(
                  data: CheckboxThemeData(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100)),
                  ),
                  child: Obx(() => Checkbox(
                      value: convention.value,
                      onChanged: (value) {
                        convention.value = value!;
                      })),
                ),
                Button(
                  child: Text(
                    "同意《互联网广告发布公约》",
                    style: TextStyle(fontSize: 11.w, color: aFF333333),
                  ),
                )
              ],
            ),
          ),

          SizedBox(
            height: 120.w,
          )
        ],
      ),
    );
  }

  Widget getInPutWidget(String hitText,
      {Color textColor = aFF666666,
      Color hitTextColor = aFF999999,
      double edgeRight = 0,
      int maxLength = 24,
      int maxLines = 1,
      int minLines = 1,
      void Function(String? str)? onChanged,
      TextAlign textAlign = TextAlign.right,
      TextInputAction? textInputAction = TextInputAction.next,
      TextInputType? keyboardType = TextInputType.number,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      // constraints: BoxConstraints(maxWidth: 120.w, minWidth: 50.w),
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
        right: edgeRight,
      ),
      child: TextField(
        maxLines: maxLines,
        minLines: minLines,
        textAlign: textAlign,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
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
      CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
      double top = 20,
      double bottom = 12,
      Widget? subtitle,
      AlignmentGeometry? rightWidgetAlignment = Alignment.centerRight,
      double edgeRight = 8}) {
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
            crossAxisAlignment: crossAxisAlignment,
            children: [
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                ),
                child: Text.rich(TextSpan(
                  text: title,
                  style: TextStyle(color: aFF333333, fontSize: 14.sp),
                )),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: edgeRight),
                  alignment: rightWidgetAlignment,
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
    );
  }
}
