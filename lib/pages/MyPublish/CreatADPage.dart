import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:alipay_kit/alipay_kit.dart';
import 'package:fluwx/fluwx.dart';

import 'package:flutter/services.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessOrgTypeResponse.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CreatAdModel.dart';
import 'package:hsm/model/GetXBalanceModel.dart';
import 'package:hsm/model/PublishAdvertiseWaitResponse.dart';
import 'package:hsm/pages/MyPublish/DraftListWidget.dart';
import 'package:hsm/service/Pay.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:hsm/tool/UserTextInputFormatter.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

class CreatADPage extends StatefulWidget {
  const CreatADPage({Key? key}) : super(key: key);

  @override
  CreatADPageState createState() {
    CreatADPageState state = CreatADPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatADPageState extends BaseState<CreatADPage> {
  GetXBalanceController getXBalanceController = Get.find();
  var currentIndex = 0.obs;
  var creatAdModel = CreatAdModel().obs;
  var selectImagePath = ["", "", ""].obs;

  var agreement = false.obs;
  late List chinaAreaList;
  late List cityAreaList;
  var convention = false.obs;
  int current = 1;
  RxList<BusinessOrgType> didSelectBusinessOrgList = RxList<BusinessOrgType>();
  List<BusinessTypeModel> didSelectbusinessTypeModelList = [];

  int pageSize = 20;
  late List provinceAreaList;
  final RefreshController refreshController = RefreshController();

  ///起步价
  var startingPrice = 0.1.obs;

  ///总金额
  var totalAmount = 0.0.obs;

  ///服务费
  var totalFees = 0.0.obs;

  quillprefix.QuillController? _controller;
  final FocusNode _focusNode = FocusNode();
  Timer? _selectAllTimer;
  SelectionType _selectionType = SelectionType.none;

  late final StreamSubscription<AlipayResp> _alipaySubs;
  late final StreamSubscription<BaseWeChatResponse> _weChatPaySubs;

  @override
  void deactivate() {
    // TODO: implement deactivate
    _selectAllTimer?.cancel();
    super.deactivate();
  }

  @override
  void initData() async {
    _alipaySubs =
        AlipayKitPlatform.instance.payResp().listen(PayService.alipayListen);
    _weChatPaySubs =
        weChatResponseEventHandler.listen(PayService.wechatpayListen);

    final doc = quillprefix.Document();

    _controller = quillprefix.QuillController(
        document: doc, selection: const TextSelection.collapsed(offset: 0));
    String chinaAreaString = await DefaultAssetBundle.of(context)
        .loadString("china_area.json".jsonAssts);
    List<ChinaArea> temoData = chinaAreaFromMapNotNull(chinaAreaString);

    provinceAreaList = temoData.map((e) => e.name).toList();
    cityAreaList = temoData
        .map((e) => {e.name: e.children?.map((e) => e.name).toList()})
        .toList();

    chinaAreaList = temoData.map((e) {
      return {
        e.name: e.children == null || e.children!.isEmpty
            ? [""]
            : e.children
                    ?.map((e1) => {
                          e1.name: e1.children == null || e1.children!.isEmpty
                              ? [""]
                              : e1.children?.map((e2) => e2.name).toList()
                        })
                    .toList() ??
                []
      };
    }).toList();

    List<String>? phosts = creatAdModel.value.photos?.split(",");
    if (phosts != null) {
      creatAdModel.value.adCoverType = 1;
      for (int i = 0; i < phosts.length; i) {
        selectImagePath[i] = phosts[i];
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _alipaySubs.cancel();
    _weChatPaySubs.cancel();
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
                            "发布广告",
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
                          "草稿/已发",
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
                        getEditADWidget(),
                        if (globa_isShow) getADIncomeWidget(),
                        getADEditTextFieldWidget(),
                      ],
                    )
                  : DraftListWidget(
                      onValueChanged: (CreatAdModel item) {
                        currentIndex.value = 0;
                        creatAdModel.value = item;
                        selectImagePath.value = item.photos!.split(",");

                        if (item.viewIncome! > 0) {
                          creatAdModel.value.viewIncome =
                              item.viewIncome! / 100;
                          totalAmount.value =
                              ((creatAdModel.value.pubQuantity ?? 100) *
                                  creatAdModel.value.viewIncome! /
                                  0.8);
                          totalFees.value =
                              ((creatAdModel.value.pubQuantity ?? 100) *
                                  creatAdModel.value.viewIncome! /
                                  0.8 *
                                  0.2);
                        }

                        if (item.content!.startsWith("[")) {
                          final doc = quillprefix.Document.fromJson(
                              jsonDecode(item.content!));
                          _controller?.document = doc;
                          setState(() {});
                        }
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  sendADData([bool isPublishAdvertiseDraft = true]) async {
    if (!isPublishAdvertiseDraft) {
      if (creatAdModel.value.video == null &&
          creatAdModel.value.adCoverType! == 0) {
        showToast("请添加广告视频封面");
        return;
      }

      if (selectImagePath.first.isEmpty &&
          creatAdModel.value.adCoverType! == 1) {
        showToast("请添加广告封面图片");
        return;
      }

      if (creatAdModel.value.adCoverType! == 2 &&
          (selectImagePath.first.isEmpty || selectImagePath[1].isEmpty)) {
        showToast("请添加完整的广告封面图片");
        return;
      }

      if (creatAdModel.value.adCoverType! == 3 &&
          (selectImagePath.first.isEmpty ||
              selectImagePath[1].isEmpty ||
              selectImagePath[2].isEmpty)) {
        showToast("请添加完整的广告封面图片");
        return;
      }
    }
    if (creatAdModel.value.title == null) {
      showToast("请添加广告标题");
      return;
    }
    if (_controller?.document.length == 0) {
      showToast("请添加完整的广告内容");
      return;
    }
    if (creatAdModel.value.pubQuantity! < 100) {
      showToast("请修改投放人数");
      return;
    }
    if (creatAdModel.value.viewIncome! < startingPrice.value) {
      showToast("请修改用户查看收益");
      return;
    }
    if (creatAdModel.value.payment == null) {
      showToast("请选择支付方式");
      return;
    }
    creatAdModel.value.pubMoney = (creatAdModel.value.pubQuantity! *
        creatAdModel.value.viewIncome! /
        0.8);

    creatAdModel.value.content =
        jsonEncode(_controller?.document.toDelta().toJson());
    if (creatAdModel.value.adCoverType != 0) {
      selectImagePath.removeWhere((element) => element.isEmpty);
      creatAdModel.value.photos = selectImagePath.join(",");
    }
    var response = await NetWork.postWithTokenHttp(
        isPublishAdvertiseDraft
            ? (creatAdModel.value.id == null
                ? Api.publishAdvertiseDraftCreate
                : Api.publishAdvertiseDraftUpdate)
            : Api.publishAdvertiseWait,
        creatAdModel.value.toNetMap());
    if (response["code"] == 1) {
      if (isPublishAdvertiseDraft) {
        showToast("保存草稿成功");
        currentIndex.value = 1;
        return;
      }
      PublishAdvertiseWaitResponse res =
          PublishAdvertiseWaitResponse.fromMap(response);
      FocusManager.instance.primaryFocus?.unfocus();
      creatAdModel.value = CreatAdModel();
      _controller?.clear();
      selectImagePath.clear();
      selectImagePath.addAll(["", "", ""]);

      if (res.data.isPayed) {
        popWidget();
      } else {
        PayService.TradePay(res.data.payment, res.data.no);
      }
    }
  }

  getEditADWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            height: 34.w,
            color: aFFEEEEEE,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  "定向行业精准人群投放,可在PC端编辑投放",
                  style: TextStyle(color: aFF7D563E, fontSize: 11.sp),
                ),
                Button(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(
                        text: "https://merchant.huishangmai.cn/"));
                    showToast("复制完成");
                  },
                  child: Container(
                    padding: EdgeInsets.only(
                        left: 6.w, top: 2.w, bottom: 2.w, right: 6.w),
                    decoration: BoxDecoration(
                        border: Border.all(color: aFFFF6600, width: 1.w),
                        borderRadius: BorderRadius.all(2.rdus)),
                    child: const Text("复制网址",
                        style: TextStyle(color: aFFFF6600, fontSize: 10)),
                  ),
                )
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            child: Row(
              children: <Widget>[
                Text(
                  "选择地区",
                  style: TextStyle(fontSize: 15.sp, color: aFF333333),
                ),
                Container(
                  margin: EdgeInsets.only(left: 13.w, right: 5.w),
                  width: 20.w,
                  height: 20.w,
                  child: Obx(
                    () => Checkbox(
                      value: creatAdModel.value.isAllAddress,
                      onChanged: (value) {
                        creatAdModel.update((val) {
                          val!.isAllAddress = value;
                        });
                      },
                    ),
                  ),
                ),
                Text(
                  "全国",
                  style: TextStyle(fontSize: 13.sp, color: aFF333333),
                ),
                Button(
                  onPressed: () {
                    showPicker(context, provinceAreaList, (picker, value) {
                      creatAdModel.update((val) {
                        List selectdValues = picker.getSelectedValues();
                        val?.province = selectdValues.first;
                        val?.city = "";
                        val?.area = "";
                        // String province = selectdValues.first;
                        // if (val?.province != null) {
                        //   List<String> didSelect = val!.province!.split("|");
                        //   didSelect.add(province);
                        //   val.province = didSelect.join("|");
                        // } else {
                        //   val?.province = province;
                        // }
                      });
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: 25.w, right: 20.w),
                    child: Row(
                      children: [
                        Text("省",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 5.w,
                        ),
                      ],
                    ),
                  ),
                ),
                Button(
                  onPressed: () {
                    showPicker(context, cityAreaList, (picker, value) {
                      creatAdModel.update((val) {
                        List selectdValues = picker.getSelectedValues();
                        val?.province = selectdValues.first;
                        val?.city = selectdValues.last;
                        val?.area = "";
                        // String city = selectdValues.last;
                        // if (val?.city != null) {
                        //   List<String> didSelect = val!.city!.split("|");
                        //   didSelect.add(city);
                        //   val.city = didSelect.join("|");
                        // } else {
                        //   val?.city = city;
                        // }
                      });
                    });
                  },
                  child: Container(
                    child: Row(
                      children: [
                        Text("市",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 5.w,
                        ),
                      ],
                    ),
                  ),
                ),
                Button(
                  onPressed: () {
                    showPicker(context, chinaAreaList, (picker, value) {
                      creatAdModel.update((val) {
                        List selectdValues = picker.getSelectedValues();
                        val?.province = selectdValues.first;
                        val?.city = selectdValues[1];
                        val?.area = selectdValues.last;
                        // String area = selectdValues.last;
                        // if (val?.area != null) {
                        //   List<String> didSelect = val!.area!.split("|");
                        //   didSelect.add(area);
                        //   val.area = didSelect.join("|");
                        // } else {
                        //   val?.area = area;
                        // }
                      });
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: 20.w, right: 12.w),
                    child: Row(
                      children: [
                        Text("区县",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 5.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(minHeight: 46.w),
            width: double.infinity,
            margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.w),
            padding:
                EdgeInsets.only(left: 8.w, right: 8.w, top: 7.w, bottom: 7.w),
            decoration: BoxDecoration(
                border: Border.all(color: aFFEEEEEE, width: 1.w),
                borderRadius: BorderRadius.all(2.rdus)),
            child: Obx(() {
              if (creatAdModel.value.isAllAddress!) {
                return Text("全国",
                    style: TextStyle(fontSize: 8.sp, color: aFF333333));
              } else {
                return Text(
                    "${creatAdModel.value.province ?? ''}${creatAdModel.value.city ?? ''}${creatAdModel.value.area ?? ''}",
                    style: TextStyle(fontSize: 8.sp, color: aFF333333));
                // return Wrap(
                //   // direction: Axis.vertical,
                //   spacing: 12.w,
                //   runSpacing: 4.w,
                //   children: getSendAddressWidgetList(),
                // );
              }
            }),
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            child: Row(
              children: <Widget>[
                Text(
                  "选择群体",
                  style: TextStyle(fontSize: 15.sp, color: aFF333333),
                ),
                Container(
                  margin: EdgeInsets.only(left: 13.w, right: 5.w),
                  width: 20.w,
                  height: 20.w,
                  child: Obx(
                    () => Checkbox(
                      value: creatAdModel.value.isAllGroup,
                      onChanged: (value) {
                        creatAdModel.update((val) {
                          val!.isAllGroup = value;
                        });
                      },
                    ),
                  ),
                ),
                Text(
                  "全选",
                  style: TextStyle(fontSize: 13.sp, color: aFF333333),
                ),
                Button(
                  onPressed: () {
                    showBusinessOrgTypeMultiSelect(context);
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: 25.w, right: 20.w),
                    child: Row(
                      children: [
                        Text("协会",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 5.w,
                        ),
                      ],
                    ),
                  ),
                ),
                Text("(可多选)",
                    style: TextStyle(fontSize: 13.sp, color: aFF333333)),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(minHeight: 46.w),
            width: double.infinity,
            margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.w),
            padding:
                EdgeInsets.only(left: 8.w, right: 8.w, top: 7.w, bottom: 7.w),
            decoration: BoxDecoration(
                border: Border.all(color: aFFEEEEEE, width: 1.w),
                borderRadius: BorderRadius.all(2.rdus)),
            child: Obx(() {
              if (creatAdModel.value.isAllGroup!) {
                return Text("全选",
                    style: TextStyle(fontSize: 8.sp, color: aFF333333));
              } else {
                return Wrap(
                  // direction: Axis.vertical,
                  spacing: 12.w,
                  runSpacing: 4.w,
                  children: getSenBusinessWidgetList(),
                );
              }
            }),
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            child: Row(
              children: <Widget>[
                Text(
                  "选择行业",
                  style: TextStyle(fontSize: 15.sp, color: aFF333333),
                ),
                Container(
                  margin: EdgeInsets.only(left: 13.w, right: 5.w),
                  width: 20.w,
                  height: 20.w,
                  child: Obx(
                    () => Checkbox(
                      value: creatAdModel.value.isAllIndustry,
                      onChanged: (value) {
                        creatAdModel.update((val) {
                          val!.isAllIndustry = value;
                        });
                      },
                    ),
                  ),
                ),
                Text(
                  "全选",
                  style: TextStyle(fontSize: 13.sp, color: aFF333333),
                ),
                Button(
                  onPressed: () {
                    showBusinessTypeMultiSelect(context);
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: 25.w, right: 20.w),
                    child: Row(
                      children: [
                        Text("行业",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF333333)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 5.w,
                        ),
                      ],
                    ),
                  ),
                ),
                Text("(可多选)",
                    style: TextStyle(fontSize: 13.sp, color: aFF333333)),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(minHeight: 46.w),
            width: double.infinity,
            margin:
                EdgeInsets.only(left: 12.w, right: 12.w, top: 8.w, bottom: 8.w),
            padding:
                EdgeInsets.only(left: 8.w, right: 8.w, top: 7.w, bottom: 7.w),
            decoration: BoxDecoration(
                border: Border.all(color: aFFEEEEEE, width: 1.w),
                borderRadius: BorderRadius.all(2.rdus)),
            child: Obx(() {
              if (creatAdModel.value.isAllIndustry!) {
                return Text("全行业",
                    style: TextStyle(fontSize: 8.sp, color: aFF333333));
              } else {
                return Wrap(
                  // direction: Axis.vertical,
                  spacing: 12.w,
                  runSpacing: 4.w,
                  children: getSenBusinessTypWidgetList(),
                );
              }
            }),
          ),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  getADIncomeWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            child: getItemWidget(
              title: "投放人数",
              rightWidget: Row(
                children: [
                  Expanded(
                    child: getInPutWidget(
                        creatAdModel.value.pubQuantity == null
                            ? "（100人起）"
                            : creatAdModel.value.pubQuantity.toString(),
                        inputFormatter:
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        onChanged: (str) {
                      if (str!.isNotEmpty) {
                        creatAdModel.value.pubQuantity = int.parse(str);
                        totalAmount.value =
                            ((creatAdModel.value.pubQuantity ?? 100) *
                                (creatAdModel.value.viewIncome ??
                                    startingPrice.value) /
                                0.8);
                        totalFees.value =
                            ((creatAdModel.value.pubQuantity ?? 100) *
                                (creatAdModel.value.viewIncome ??
                                    startingPrice.value) /
                                0.8 *
                                0.2);
                      }
                    }),
                  ),
                  Text(
                    "人",
                    style: TextStyle(color: aFF333333, fontSize: 14.sp),
                  )
                ],
              ),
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
              rightWidget: Row(children: [
                Expanded(
                  child: getInPutWidget(
                      creatAdModel.value.viewIncome == null
                          ? "（${startingPrice.toStringAsFixed(1)}元起）"
                          : (creatAdModel.value.viewIncome!).toStringAsFixed(1),
                      inputFormatter: UserNumberTextInputFormatter(),
                      onChanged: (str) {
                    if (str!.isNotEmpty) {
                      creatAdModel.value.viewIncome = double.parse(str);
                      totalAmount.value =
                          ((creatAdModel.value.pubQuantity ?? 100) *
                              creatAdModel.value.viewIncome! /
                              0.8);
                      totalFees.value =
                          ((creatAdModel.value.pubQuantity ?? 100) *
                              creatAdModel.value.viewIncome! /
                              0.8 *
                              0.2);
                    }
                  }),
                ),
                Text(
                  "元",
                  style: TextStyle(color: aFF333333, fontSize: 14.sp),
                )
              ]),
            ),
          ),
          Container(
            child: getItemWidget(
              title: "广告时长",
              rightWidget: Container(
                margin: EdgeInsets.only(left: 8.w),
                child: Obx(
                  () => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            getCheckBoxWidget(10),
                            Container(
                              margin: EdgeInsets.only(top: 12.w),
                              child: getCheckBoxWidget(45),
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            getCheckBoxWidget(15),
                            Container(
                              margin: EdgeInsets.only(top: 12.w),
                              child: getCheckBoxWidget(60),
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        child: getCheckBoxWidget(20),
                      ),
                      Expanded(
                        child: getCheckBoxWidget(30),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            color: aFFF7F6FB,
            height: 10.w,
            width: double.infinity,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              creatAdModel.update((val) {
                creatAdModel.value.payment = "wechat";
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
                              creatAdModel.value.payment!.contains("wechat")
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
              creatAdModel.update((val) {
                creatAdModel.value.payment = "alipay";
              });
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              margin: EdgeInsets.only(left: 12.w, right: 12.w),
              child: Row(
                children: [
                  Image.asset("alipay.png".imgAssts, width: 24.w, height: 20.w),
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
                                creatAdModel.value.payment!.contains("alipay")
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
              creatAdModel.update((val) {
                creatAdModel.value.payment = "hsm";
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
                                creatAdModel.value.payment!.contains("hsm")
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

  getADEditTextFieldWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          if (globa_isShow)
            Container(
              padding: EdgeInsets.only(left: 15.w, top: 20.w, bottom: 20.w),
              color: aFFF7F6FB,
              height: 80.w,
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("说明：",
                      style: TextStyle(color: aFF666666, fontSize: 10.sp)),
                  Text(
                      "1.仅选择的行业人群可看到，每人仅能获得一次的查看收益\n2.投放的广告金额，用户查看收益占80%，社群创建者获得10%，\n会商脉区域合伙人获得7%，平台3%",
                      style: TextStyle(color: aFF666666, fontSize: 10.sp)),
                ],
              ),
            ),
          getItemWidget(
              title: "广告标题",
              edgeRight: 8.w,
              subtitle: Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 8.w),
                child: getInPutWidget(
                  creatAdModel.value.title == null
                      ? "填写:具体位置、面积、金额说明附加费用等关注点，方便用户关键词搜索，标题限40字以内"
                      : creatAdModel.value.title!,
                  maxLength: 100,
                  edgeLeft: 4,
                  textAlign: TextAlign.start,
                  keyboardType: TextInputType.text,
                  onChanged: (str) {
                    creatAdModel.value.title = str;
                  },
                ),
              ),
              rightWidget: Container()),

          getItemWidget(
            title: "广告展示封面",
            edgeRight: 8.w,
            crossAxisAlignment: CrossAxisAlignment.start,
            rightWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(left: 8.w, bottom: 20.w),
                  width: double.infinity,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Obx(
                        () => SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: Radio(
                            ///此单选框绑定的值 必选参数
                            value: 0,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            activeColor: aFFC09C84,
                            groupValue: creatAdModel.value.adCoverType,
                            onChanged: (v) {
                              creatAdModel.update((val) {
                                val?.adCoverType = v;
                              });
                            },
                          ),
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                            text: "视频",
                            style: TextStyle(color: aFF333333, fontSize: 14.sp),
                            children: [
                              TextSpan(
                                text: "(不超30秒，仅允许商业类广告)",
                                style: TextStyle(
                                    color: aFF333333, fontSize: 12.sp),
                              ),
                            ]),
                      )
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        margin: EdgeInsets.only(left: 8.w),
                        // width: double.infinity,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(
                              () => SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: Radio(
                                  ///此单选框绑定的值 必选参数
                                  value: 1,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  activeColor: aFFC09C84,
                                  groupValue: creatAdModel.value.adCoverType,
                                  onChanged: (v) {
                                    creatAdModel.update((val) {
                                      val?.adCoverType = v;
                                    });
                                  },
                                ),
                              ),
                            ),
                            Text("单图",
                                style: TextStyle(
                                    color: aFF333333, fontSize: 14.sp))
                          ],
                        )),
                    Container(
                        margin: EdgeInsets.only(left: 8.w),
                        // width: double.infinity,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(
                              () => SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: Radio(
                                  ///此单选框绑定的值 必选参数
                                  value: 2,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  activeColor: aFFC09C84,
                                  groupValue: creatAdModel.value.adCoverType,
                                  onChanged: (v) {
                                    creatAdModel.update((val) {
                                      val?.adCoverType = v;
                                    });
                                  },
                                ),
                              ),
                            ),
                            Text("双图",
                                style: TextStyle(
                                    color: aFF333333, fontSize: 14.sp))
                          ],
                        )),
                    Container(
                      margin: EdgeInsets.only(left: 8.w),
                      // width: double.infinity,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(
                            () => SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: Radio(
                                ///此单选框绑定的值 必选参数
                                value: 3,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                activeColor: aFFC09C84,
                                groupValue: creatAdModel.value.adCoverType,
                                onChanged: (v) {
                                  creatAdModel.update((val) {
                                    val?.adCoverType = v;
                                  });
                                },
                              ),
                            ),
                          ),
                          Text("三图",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 14.sp))
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.only(
                left: 15.w, top: 20.w, right: 15.w, bottom: 20.w),
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Button(
                    onPressed: () async {
                      if (creatAdModel.value.adCoverType! == 0) {
                        Map? videoPaths = await getVideo(Permission.photos, 1,
                            maximumRecordingDuration: 30);
                        if (videoPaths != null && videoPaths.isNotEmpty) {
                          PutResponse? response = await ImageUpload.instance
                              .uploadFile(File(videoPaths["videoFilePath"]));
                          if (response != null) {
                            creatAdModel.update((val) {
                              val?.video = response.key;
                            });
                          }
                        }
                      } else {
                        List<String>? photosPaths =
                            await getPicture(Permission.photos, 1);
                        if (photosPaths != null && photosPaths.isNotEmpty) {
                          PutResponse? response = await ImageUpload.instance
                              .uploadFile(File(photosPaths.first));
                          if (response != null) {
                            selectImagePath[0] = response.key!;
                          }
                        }
                      }
                    },
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                          color: aFFECECEC,
                          borderRadius: BorderRadius.all(5.rdus)),
                      width: 80.w,
                      height: 80.w,
                      child: Stack(
                        children: [
                          Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                                color: aFFECECEC,
                                borderRadius: BorderRadius.all(5.rdus)),
                            width: 80.w,
                            height: 80.w,
                            child: Image.asset("plus.png".imgAssts,
                                width: 24.w, height: 24.w),
                          ),
                          (creatAdModel.value.adCoverType == 0 &&
                                      (creatAdModel.value.video == null ||
                                          creatAdModel.value.video!.isEmpty)) ||
                                  (creatAdModel.value.adCoverType == 1 &&
                                      selectImagePath[0].isEmpty)
                              ? Container()
                              : CachedNetworkImage(
                                  imageUrl: creatAdModel.value.adCoverType == 0
                                      ? creatAdModel.value.video!.videoImg
                                      : selectImagePath[0].imgURL,
                                  fit: BoxFit.fill,
                                  width: 80.w,
                                  height: 80.w,
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                          (creatAdModel.value.adCoverType == 0 &&
                                      (creatAdModel.value.video == null ||
                                          creatAdModel.value.video!.isEmpty)) ||
                                  (creatAdModel.value.adCoverType! > 0 &&
                                      selectImagePath[0].isEmpty)
                              ? Container()
                              : Positioned(
                                  top: -10.w,
                                  right: -10.w,
                                  child: IconButton(
                                      onPressed: () {
                                        if (creatAdModel.value.adCoverType ==
                                            0) {
                                          creatAdModel.update((val) {
                                            val?.video = null;
                                          });
                                        } else {
                                          selectImagePath[0] = "";
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.remove_circle_rounded,
                                        color: aFFF80303,
                                      )))
                        ],
                      ),
                    ),
                  ),
                  creatAdModel.value.adCoverType! > 1
                      ? Button(
                          onPressed: () async {
                            List<String>? photosPaths =
                                await getPicture(Permission.photos, 1);
                            if (photosPaths != null && photosPaths.isNotEmpty) {
                              PutResponse? response = await ImageUpload.instance
                                  .uploadFile(File(photosPaths.first));
                              if (response != null) {
                                selectImagePath[1] = response.key!;
                              }
                            }
                          },
                          child: Stack(
                            children: [
                              Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                    color: aFFECECEC,
                                    borderRadius: BorderRadius.all(5.rdus)),
                                width: 80.w,
                                height: 80.w,
                                child: Image.asset("plus.png".imgAssts,
                                    width: 24.w, height: 24.w),
                              ),
                              selectImagePath[1].isEmpty
                                  ? Container()
                                  : CachedNetworkImage(
                                      width: 80.w,
                                      height: 80.w,
                                      imageUrl: selectImagePath[1].imgURL,
                                      fit: BoxFit.fill,
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                              selectImagePath[1].isEmpty
                                  ? Container()
                                  : Positioned(
                                      top: -10.w,
                                      right: -10.w,
                                      child: IconButton(
                                          onPressed: () {
                                            selectImagePath[1] = "";
                                          },
                                          icon: const Icon(
                                            Icons.remove_circle_rounded,
                                            color: aFFF80303,
                                          )))
                            ],
                          ),
                        )
                      : SizedBox(
                          width: 80.w,
                          height: 80.w,
                        ),
                  creatAdModel.value.adCoverType! > 2
                      ? Button(
                          onPressed: () async {
                            List<String>? photosPaths =
                                await getPicture(Permission.photos, 1);
                            if (photosPaths != null && photosPaths.isNotEmpty) {
                              PutResponse? response = await ImageUpload.instance
                                  .uploadFile(File(photosPaths.first));
                              if (response != null) {
                                selectImagePath[2] = response.key!;
                              }
                            }
                          },
                          child: Stack(
                            children: [
                              Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                    color: aFFECECEC,
                                    borderRadius: BorderRadius.all(5.rdus)),
                                width: 80.w,
                                height: 80.w,
                                child: Image.asset("plus.png".imgAssts,
                                    width: 24.w, height: 24.w),
                              ),
                              selectImagePath[2].isEmpty
                                  ? Container()
                                  : CachedNetworkImage(
                                      width: 80.w,
                                      height: 80.w,
                                      imageUrl: selectImagePath[2].imgURL,
                                      fit: BoxFit.fill,
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                              selectImagePath[2].isEmpty
                                  ? Container()
                                  : Positioned(
                                      top: -10.w,
                                      right: -10.w,
                                      child: IconButton(
                                          onPressed: () {
                                            selectImagePath[2] = "";
                                          },
                                          icon: const Icon(
                                            Icons.remove_circle_rounded,
                                            color: aFFF80303,
                                          )))
                            ],
                          ),
                        )
                      : SizedBox(
                          width: 80.w,
                          height: 80.w,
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
            width: double.infinity,
            margin: EdgeInsets.only(top: 18.w, bottom: 8.w, left: 15.w),
            child: Text(
              "编辑内容",
              style: TextStyle(fontSize: 15.w, color: aFF333333),
            ),
          ),
          Container(
            margin: EdgeInsets.only(left: 15.w, right: 15.w, top: 13.w),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: aFFF1F1F1, width: 0.5),
                borderRadius: BorderRadius.all(15.rdus)),
            child: Column(
              children: <Widget>[
                quillprefix.QuillEditor(
                  controller: _controller!,
                  scrollController: ScrollController(),
                  minHeight: 750.w,
                  scrollable: false,
                  focusNode: _focusNode,
                  autoFocus: false,
                  readOnly: false,
                  placeholder: '请输入内容...',
                  enableSelectionToolbar: true,
                  expands: false,
                  padding: EdgeInsets.only(
                      top: 10.w, bottom: 60.w, left: 10.w, right: 10.w),
                  onImagePaste: (Uint8List imageBytes) {
                    return onImagePaste(
                        imageBytes, () => _controller!.moveCursorToEnd());
                  },
                  onTapUp: (details, p1) {
                    return _onTripleClickSelection();
                  },
                  customStyles: quillprefix.DefaultStyles(
                    h1: quillprefix.DefaultTextBlockStyle(
                        TextStyle(
                          fontSize: 14.sp,
                          color: Colors.black,
                          height: 1.15,
                          fontWeight: FontWeight.w300,
                        ),
                        const quillprefix.VerticalSpacing(16, 0),
                        const quillprefix.VerticalSpacing(0, 0),
                        null),
                    sizeSmall: const TextStyle(fontSize: 9),
                  ),
                  embedBuilders: [
                    ...FlutterQuillEmbeds.builders(),
                  ],
                ),
                Container(
                  margin: EdgeInsets.only(
                    top: 15.w,
                  ),
                  child: getQuillToolbar(_controller!, _focusNode.requestFocus),
                )
              ],
            ),
          ),

          //确定按钮
          Container(
            margin: EdgeInsets.only(top: 25.w, bottom: 10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Button(
                  onPressed: () {
                    sendADData(true);
                  },
                  padding: EdgeInsets.only(
                      left: 18.w, right: 18.w, top: 8.w, bottom: 8.w),
                  border: Border.all(color: aFF9C7A64, width: 0.5),
                  borderRadius: BorderRadius.all(8.rdus),
                  child: Text(
                    "保存草稿",
                    style: TextStyle(color: aFF9C7A64, fontSize: 15.sp),
                  ),
                ),
                Button(
                  onPressed: () {
                    sendADData(false);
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
                    "提交审核",
                    style: TextStyle(color: Colors.white, fontSize: 15.sp),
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
      double edgeLeft = 8,
      double edgeRight = 0,
      int maxLength = 24,
      TextInputType? keyboardType = TextInputType.number,
      void Function(String? str)? onChanged,
      TextAlign textAlign = TextAlign.right,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      // constraints: BoxConstraints(maxWidth: 120.w, minWidth: 50.w),
      color: Colors.white,
      margin: EdgeInsets.only(
        left: edgeLeft.w,
        right: edgeRight,
      ),
      child: TextField(
        textAlign: textAlign,
        textInputAction: TextInputAction.next,
        keyboardType: keyboardType,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        maxLines: 2,
        minLines: 1,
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

  List<Widget> getSendAddressWidgetList() {
    List<Widget> addressWidegetList = [];
    if (creatAdModel.value.province != null) {
      List<String>? provinceList = creatAdModel.value.province?.split("|");
      provinceList?.removeWhere((element) => element.isEmpty);
      if (provinceList != null && provinceList.isNotEmpty) {
        addressWidegetList.addAll(provinceList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                      Button(
                          onPressed: () {
                            provinceList.remove(e);
                            if (provinceList.isNotEmpty) {
                              creatAdModel.update((val) {
                                val?.province = provinceList.join("|");
                              });
                            } else {
                              creatAdModel.update((val) {
                                val?.province = null;
                              });
                            }
                          },
                          child: Icon(
                            Icons.close_sharp,
                            size: 8.w,
                          ))
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (creatAdModel.value.city != null) {
      List<String>? cityList = creatAdModel.value.city?.split("|");
      cityList?.removeWhere((element) => element.isEmpty);

      if (cityList != null) {
        addressWidegetList.addAll(cityList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                      Button(
                          onPressed: () {
                            cityList.remove(e);
                            if (cityList.isNotEmpty) {
                              creatAdModel.update((val) {
                                val?.city = cityList.join("|");
                              });
                            } else {
                              creatAdModel.update((val) {
                                val?.city = null;
                              });
                            }
                          },
                          child: Icon(
                            Icons.close_sharp,
                            size: 8.w,
                          ))
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (creatAdModel.value.area != null) {
      List<String>? areaList = creatAdModel.value.area?.split("|");
      areaList?.removeWhere((element) => element.isEmpty);
      if (areaList != null) {
        addressWidegetList.addAll(areaList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                      Button(
                          onPressed: () {
                            areaList.remove(e);
                            if (areaList.isNotEmpty) {
                              creatAdModel.update((val) {
                                val?.area = areaList.join("|");
                              });
                            } else {
                              creatAdModel.update((val) {
                                val?.area = null;
                              });
                            }
                          },
                          child: Icon(
                            Icons.close_sharp,
                            size: 8.w,
                          ))
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (addressWidegetList.isEmpty) {
      addressWidegetList.add(
          Text("请选择投放地", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return addressWidegetList;
  }

  List<Widget> getSenBusinessWidgetList() {
    List<Widget> hangyeWidegetList = [];

    if (didSelectBusinessOrgList.isNotEmpty) {
      hangyeWidegetList.addAll(didSelectBusinessOrgList
          .map((e) => Container(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e.name,
                        style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                    Button(
                        onPressed: () {
                          didSelectBusinessOrgList.remove(e);
                          if (didSelectBusinessOrgList.isNotEmpty) {
                            creatAdModel.update((val) {
                              val?.orgType = (didSelectBusinessOrgList
                                      .map((e) => e.name)
                                      .toList())
                                  .join(",");
                            });
                          } else {
                            creatAdModel.update((val) {
                              val?.hangyeCode = null;
                              val?.hangye = null;
                            });
                          }
                        },
                        child: Icon(
                          Icons.close_sharp,
                          size: 8.w,
                        ))
                  ],
                ),
              ))
          .toList());
    }

    if (hangyeWidegetList.isEmpty) {
      hangyeWidegetList.add(
          Text("请选择社群", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return hangyeWidegetList;
  }

  List<Widget> getSenBusinessTypWidgetList() {
    List<Widget> hangyeWidegetList = [];

    if (didSelectbusinessTypeModelList.isNotEmpty) {
      hangyeWidegetList.addAll(didSelectbusinessTypeModelList
          .map((e) => Container(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e.name,
                        style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                    Button(
                        onPressed: () {
                          didSelectbusinessTypeModelList.remove(e);
                          if (didSelectbusinessTypeModelList.isNotEmpty) {
                            creatAdModel.update((val) {
                              val?.hangye = (didSelectbusinessTypeModelList
                                      .map((e) => e.name)
                                      .toList())
                                  .join("|");
                              val?.hangyeCode = (didSelectbusinessTypeModelList
                                      .map((e) => e.code)
                                      .toList())
                                  .join("|");
                            });
                          } else {
                            creatAdModel.update((val) {
                              val?.hangyeCode = null;
                              val?.hangye = null;
                            });
                          }
                        },
                        child: Icon(
                          Icons.close_sharp,
                          size: 8.w,
                        ))
                  ],
                ),
              ))
          .toList());
    }

    if (hangyeWidegetList.isEmpty) {
      hangyeWidegetList.add(
          Text("请选择投行业", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return hangyeWidegetList;
  }

  Widget getCheckBoxWidget(
    int duration,
  ) {
    return Container(
      child: Button(
        debouncedOn: false,
        onPressed: () {
          creatAdModel.update((val) {
            val?.duration = duration;
          });
          switch (duration) {
            case 10:
              startingPrice.value = 0.1;
              break;
            case 15:
              startingPrice.value = 0.2;
              break;
            case 20:
              startingPrice.value = 0.3;
              break;
            case 30:
              startingPrice.value = 0.5;
              break;
            case 45:
              startingPrice.value = 1;
              break;
            case 60:
              startingPrice.value = 2;
              break;
            default:
          }
        },
        child: Row(
          children: [
            Container(
              margin: EdgeInsets.only(right: 5.w),
              child: Image.asset(
                creatAdModel.value.duration == duration
                    ? "didselect.png".imgAssts
                    : "disselect.png".imgAssts,
                width: 20.w,
                height: 20.w,
              ),
            ),
            Text(
              "$duration秒",
              style: TextStyle(color: aFF333333, fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }

  showPicker(BuildContext context, List pickerData,
      void Function(Picker picker, List value) fn) async {
    Picker picker = Picker(
        adapter: PickerDataAdapter<String>(pickerData: pickerData),
        changeToFirst: true,
        textAlign: TextAlign.left,
        textStyle: const TextStyle(color: aFF333333),
        selectedTextStyle: const TextStyle(color: aFFBB937A),
        columnPadding: const EdgeInsets.all(8.0),
        cancelTextStyle: TextStyle(
            color: aFFBB937A, fontWeight: FontWeight.w400, fontSize: 16.sp),
        confirmTextStyle: TextStyle(
            color: aFFBB937A, fontWeight: FontWeight.w400, fontSize: 16.sp),
        onConfirm: fn);
    picker.showModal(context);
  }

  void showOrgTypeMultiSelect(BuildContext context) async {
    List<BusinessTypeModel> businessTypeModelList = [];
    var response = await NetWork.getHttp(Api.businessList);
    if (response["code"] == 1) {
      BusinessTypeResponse res = BusinessTypeResponse.fromMap(response);
      businessTypeModelList.addAll(res.data);
    }
    final items = businessTypeModelList
        .map(
            (animal) => MultiSelectItem<BusinessTypeModel>(animal, animal.name))
        .toList();
    List<BusinessTypeModel> initialValue = [];
    for (var animal in businessTypeModelList) {
      if (didSelectbusinessTypeModelList.any((element) {
        return animal.code.contains(element.code);
      })) {
        initialValue.add(animal);
      }
    }
    // ignore: use_build_context_synchronously
    await showModalBottomSheet(
      isScrollControlled: true, // required for min/max child size
      context: context,
      builder: (ctx) {
        return MultiSelectBottomSheet(
          selectedColor: aFFBB937A,
          items: items,
          title:
              Text("请选择", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          cancelText:
              Text("取消", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          confirmText:
              Text("确定", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          initialValue: initialValue,
          onConfirm: (values) {
            didSelectbusinessTypeModelList.clear();
            didSelectbusinessTypeModelList.addAll(values);
            if (values.isNotEmpty) {
              creatAdModel.update((val) {
                val?.hangye = (values.map((e) => e.name).toList()).join("|");
                val?.hangyeCode =
                    (values.map((e) => e.code).toList()).join("|");
              });
            }
          },
          maxChildSize: 0.8,
        );
      },
    );
  }

  void showBusinessOrgTypeMultiSelect(BuildContext context) async {
    List<BusinessOrgType> businessOrgTypeList = [];
    var response = await NetWork.getHttp(
      Api.businessOrgType,
    );
    if (response["code"] == 1) {
      BusinessOrgTypeResponse res = BusinessOrgTypeResponse.fromMap(response);
      businessOrgTypeList.addAll(res.data);
    }

    final items = businessOrgTypeList
        .map((animal) => MultiSelectItem<BusinessOrgType>(animal, animal.name))
        .toList();
    List<BusinessOrgType> initialValue = [];
    for (var animal in businessOrgTypeList) {
      if (didSelectBusinessOrgList.any((element) {
        return animal.code.contains(element.code);
      })) {
        initialValue.add(animal);
      }
    }
    // ignore: use_build_context_synchronously
    await showModalBottomSheet(
      isScrollControlled: true, // required for min/max child size
      context: context,
      builder: (ctx) {
        return MultiSelectBottomSheet(
          selectedColor: aFFBB937A,
          items: items,
          title:
              Text("请选择", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          cancelText:
              Text("取消", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          confirmText:
              Text("确定", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          initialValue: initialValue,
          onConfirm: (values) {
            didSelectBusinessOrgList.clear();
            didSelectBusinessOrgList.addAll(values);
            if (values.isNotEmpty) {
              creatAdModel.update((val) {
                val?.hangye = (values.map((e) => e.name).toList()).join("|");
                val?.hangyeCode =
                    (values.map((e) => e.code).toList()).join("|");
              });
            }
          },
          maxChildSize: 0.8,
        );
      },
    );
  }

  void showBusinessTypeMultiSelect(BuildContext context) async {
    List<BusinessTypeModel> businessTypeModelList = [];
    var response = await NetWork.getHttp(Api.businessList);
    if (response["code"] == 1) {
      BusinessTypeResponse res = BusinessTypeResponse.fromMap(response);
      businessTypeModelList.addAll(res.data);
    }
    final items = businessTypeModelList
        .map(
            (animal) => MultiSelectItem<BusinessTypeModel>(animal, animal.name))
        .toList();
    List<BusinessTypeModel> initialValue = [];
    for (var animal in businessTypeModelList) {
      if (didSelectbusinessTypeModelList.any((element) {
        return animal.code.contains(element.code);
      })) {
        initialValue.add(animal);
      }
    }
    // ignore: use_build_context_synchronously
    await showModalBottomSheet(
      isScrollControlled: true, // required for min/max child size
      context: context,
      builder: (ctx) {
        return MultiSelectBottomSheet(
          selectedColor: aFFBB937A,
          items: items,
          title:
              Text("请选择", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          cancelText:
              Text("取消", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          confirmText:
              Text("确定", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          initialValue: initialValue,
          onConfirm: (values) {
            didSelectbusinessTypeModelList.clear();
            didSelectbusinessTypeModelList.addAll(values);
            if (values.isNotEmpty) {
              creatAdModel.update((val) {
                val?.hangye = (values.map((e) => e.name).toList()).join("|");
                val?.hangyeCode =
                    (values.map((e) => e.code).toList()).join("|");
              });
            }
          },
          maxChildSize: 0.8,
        );
      },
    );
  }

  void _startTripleClickTimer() {
    _selectAllTimer = Timer(const Duration(milliseconds: 900), () {
      _selectionType = SelectionType.none;
    });
  }

  bool _onTripleClickSelection() {
    final controller = _controller!;

    _selectAllTimer?.cancel();
    _selectAllTimer = null;

    if (controller.selection.isCollapsed) {
      _selectionType = SelectionType.none;
    }

    if (_selectionType == SelectionType.none) {
      _selectionType = SelectionType.word;
      _startTripleClickTimer();
      return false;
    }

    if (_selectionType == SelectionType.word) {
      final child = controller.document.queryChild(
        controller.selection.baseOffset,
      );
      final offset = child.node?.documentOffset ?? 0;
      final length = child.node?.length ?? 0;

      final selection = TextSelection(
        baseOffset: offset,
        extentOffset: offset + length,
      );

      controller.updateSelection(selection, quillprefix.ChangeSource.REMOTE);

      // _selectionType = _SelectionType.line;

      _selectionType = SelectionType.none;

      _startTripleClickTimer();

      return true;
    }

    return false;
  }
}
