import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CreateBusinessOrg.dart';
import 'package:hsm/model/SelectMubanResponse.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'SelectMubanPage.dart';

class CreatOrgPage extends StatefulWidget {
  const CreatOrgPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatOrgPageState createState() {
    CreatOrgPageState state = CreatOrgPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatOrgPageState extends BaseState<CreatOrgPage> {
  var createBusinessOrg = CreateBusinessOrg(
    orgType: "商业圈",
  ).obs;
  late List chinaAreaList;
  List<BusinessOrgType> businessOrgTypeList = [];

  @override
  void initData() async {
    String chinaAreaString = await DefaultAssetBundle.of(context)
        .loadString("china_area.json".jsonAssts);
    List<ChinaArea> temoData = [ChinaArea(name: "全国", code: "00")];
    temoData.addAll(chinaAreaFromMap(chinaAreaString));

    chinaAreaList = temoData.map((e) {
      return {
        e.name: e.children == null || e.children!.isEmpty
            ? ["无"]
            : e.children
                    ?.map((e1) => {
                          e1.name: e1.children == null || e1.children!.isEmpty
                              ? ["无"]
                              : e1.children?.map((e2) => e2.name).toList()
                        })
                    .toList() ??
                []
      };
    }).toList();
    var response = await NetWork.getHttp(
      Api.businessOrgType,
    );
    if (response["code"] == 1) {
      BusinessOrgTypeResponse res = BusinessOrgTypeResponse.fromMap(response);
      businessOrgTypeList.addAll(res.data);
      setState(() {});
    }
  }

  sendCreatOrg() async {
    if (createBusinessOrg.value.muban == null ||
        createBusinessOrg.value.muban!.isEmpty) {
      showToast("请添加社群背景图片");
      return;
    }
    if (createBusinessOrg.value.logo == null) {
      showToast("请添加Logo");
      return;
    }
    if (createBusinessOrg.value.orgName == null ||
        createBusinessOrg.value.orgName!.isEmpty) {
      showToast("请添加社群名称");
      return;
    }
    if (createBusinessOrg.value.keyword == null ||
        createBusinessOrg.value.keyword!.isEmpty) {
      showToast("请添加社群口号");
      return;
    }
    if (createBusinessOrg.value.tel == null ||
        createBusinessOrg.value.tel!.isEmpty) {
      showToast("请添手机号");
      return;
    }
    if (createBusinessOrg.value.wechat == null ||
        createBusinessOrg.value.wechat!.isEmpty) {
      showToast("请添微信号");
      return;
    }
    if (createBusinessOrg.value.address == null ||
        createBusinessOrg.value.address!.isEmpty) {
      showToast("请添详细地址");
      return;
    }
    if (createBusinessOrg.value.orgKind == 1 &&
        (createBusinessOrg.value.companyLicense == null ||
            createBusinessOrg.value.companySignature == null)) {
      showToast("请添加缺失的资料");
      return;
    }
    var response = await NetWork.postWithTokenHttp(
        Api.businessOrgCreate, createBusinessOrg.value.toMap());
    if (response["code"] == 1) {
      popWidget();
    }
  }

  List<DropdownMenuItem> getDropdownMenuItemList() {
    List<DropdownMenuItem> dropdownMenuItemList = [];
    for (var element in businessOrgTypeList) {
      dropdownMenuItemList.add(
        DropdownMenuItem(
          value: element,
          child: Text(element.name, style: TextStyle(fontSize: 13.sp)),
        ),
      );
    }
    return dropdownMenuItemList;
  }

  @override
  Widget initView(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.only(top: 15.w),
                child: Column(
                  children: <Widget>[
                    Text(
                      "免费创建社群/商协会/商圈",
                      style: TextStyle(
                          fontSize: 15.sp,
                          color: aFF333333,
                          fontWeight: FontWeight.w600),
                    ),
                    Container(
                      margin:
                          EdgeInsets.only(top: 13.w, left: 12.w, right: 12.w),
                      padding: EdgeInsets.only(bottom: 20.w),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(13.rdus)),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.only(top: 10.w, bottom: 8.w),
                            color: aFFBB937A,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Container(
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "普通用户",
                                    style: TextStyle(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "认证会员",
                                    style: TextStyle(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "官方社群",
                                    style: TextStyle(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "贵宾伙伴",
                                    style: TextStyle(
                                        fontSize: 13.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Container(
                                  margin: EdgeInsets.only(right: 26.w),
                                  child: Text(
                                    "可创建数量",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "30个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "90个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 20.w),
                                  child: Text(
                                    "500个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 51.w,
                                  // margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "不限",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFFBB937A,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Container(
                                  margin: EdgeInsets.only(right: 26.w),
                                  child: Text(
                                    "可加入数量",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "60个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "200个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 20.w),
                                  child: Text(
                                    "200个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 51.w,
                                  // margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "不限",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFFBB937A,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Container(
                                  margin: EdgeInsets.only(right: 26.w),
                                  child: Text(
                                    "可结盟数量",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "60个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "300个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 51.w,
                                  margin: EdgeInsets.only(right: 20.w),
                                  child: Text(
                                    "1000个",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFF333333,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 51.w,
                                  // margin: EdgeInsets.only(right: 14.w),
                                  child: Text(
                                    "不限",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: aFFBB937A,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(left: 12.w, top: 9.w),
                      child: Text(
                        "非同社群成员无法查看群内成员的信息\n结盟后的社群，成员可相互进入对方圈子结识商脉\n群里成员可设置手机号、微信号的隐私保护\n已创建两个月未满100人的社群，将可能被平台清理解散",
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: aFF7D563E,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            getEditWidgets(),
          ],
        ),
      ),
    );
  }

  getEditWidgets() {
    return SliverToBoxAdapter(
      child: Container(
        color: Colors.white,
        margin: EdgeInsets.only(
          top: 12.w,
        ),
        padding:
            EdgeInsets.only(left: 12.w, right: 12.w, top: 12.w, bottom: 12.w),
        child: Column(
          children: <Widget>[
            Row(
              children: [
                Container(
                  width: 4.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                      color: aFFBB937A, borderRadius: BorderRadius.all(2.rdus)),
                ),
                Container(
                  margin: EdgeInsets.only(left: 6.w),
                  child: Text(
                    "社群编辑",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: aFF333333,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: 8.w),
                  child: Text(
                    "(建议自行设计上传，像素700*400)",
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: aFF666666,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              margin: EdgeInsets.only(top: 20.w),
              child: Stack(
                children: [
                  Container(
                    alignment: Alignment.center,
                    width: double.infinity,
                    height: 200.w,
                    decoration: BoxDecoration(
                        color: aFFDFDFDF,
                        borderRadius: BorderRadius.all(2.rdus)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Button(
                            onPressed: () {
                              getImageFile((response) {
                                createBusinessOrg.update((val) {
                                  val?.muban = response!.key;
                                  val?.isMuban = false;
                                });
                              });
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Image.asset("addimg.png".imgAssts,
                                    width: 35.w, height: 35.w),
                                Container(
                                  margin:
                                      EdgeInsets.only(top: 15.w, bottom: 30.w),
                                  child: Text(
                                    "拍照/上传",
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: aFFAAAAAA,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Button(
                            onPressed: () async {
                              var response =
                                  await NetWork.getHttp(Api.businessOrgMuban);
                              if (response["code"] == 1) {
                                SelectMubanResponse selectMubanResponse =
                                    SelectMubanResponse.fromMap(response);
                                String? selectMubanImg = await pushWidget(
                                    SelectMubanPage(
                                        selectMubanList:
                                            selectMubanResponse.data));
                                if (selectMubanImg != null) {
                                  createBusinessOrg.update((val) {
                                    val?.muban = selectMubanImg;
                                    val?.isMuban = true;
                                  });
                                }
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Image.asset("addimg.png".imgAssts,
                                    width: 35.w, height: 35.w),
                                Container(
                                  margin:
                                      EdgeInsets.only(top: 15.w, bottom: 30.w),
                                  child: Text(
                                    "模板选择",
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: aFFAAAAAA,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  createBusinessOrg.value.muban == null
                      ? Container()
                      : Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: CachedNetworkImage(
                            imageUrl: createBusinessOrg.value.muban!.imgURL,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                  Positioned(
                    bottom: 0,
                    child: Button(
                      onPressed: () {
                        createBusinessOrg.update((val) {
                          val?.muban = null;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 64.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                            color: aFF4C4C4C.withAlpha(80),
                            borderRadius: BorderRadius.all(2.rdus)),
                        child: Text(
                          "重置",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Button(
                      onPressed: () async {
                        var response =
                            await NetWork.getHttp(Api.businessOrgMuban);
                        if (response["code"] == 1) {
                          SelectMubanResponse selectMubanResponse =
                              SelectMubanResponse.fromMap(response);
                          String? selectMubanImg = await pushWidget(
                              SelectMubanPage(
                                  selectMubanList: selectMubanResponse.data));
                          if (selectMubanImg != null) {
                            createBusinessOrg.update((val) {
                              val?.muban = selectMubanImg;
                              val?.isMuban = true;
                            });
                          }
                        }
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 64.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                            color: aFF4C4C4C.withAlpha(80),
                            borderRadius: BorderRadius.all(2.rdus)),
                        child: Text(
                          "更换模板",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            getItemWidget(
              title: "选择文字颜色",
              rightWidget: Button(
                onPressed: () {
                  Get.defaultDialog(
                    title: "请选择字体颜色",
                    content: SingleChildScrollView(
                      child: ColorPicker(
                        enableAlpha: false,
                        pickerColor: createBusinessOrg.value.color!.toColor,
                        onColorChanged: (color) {
                          createBusinessOrg.update((val) {
                            val?.color = color.str;
                          });
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 80.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                      color: createBusinessOrg.value.color?.toColor,
                      borderRadius: BorderRadius.all(2.rdus)),
                ),
              ),
            ),
            getItemWidget(
              title: "社群类型",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                height: 24.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                    icon: Padding(
                      padding: EdgeInsets.only(
                        left: 6.w,
                        right: 12.w,
                      ),
                      child: Image.asset(
                        "arrd.png".imgAssts,
                        width: 8.w,
                        height: 12.w,
                      ),
                    ),
                    items: getDropdownMenuItemList(),
                    hint: Container(
                      width: 66.w,
                      height: 16.w,
                      child: Text(
                        createBusinessOrg.value.orgType!,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.clip,
                        style: TextStyle(fontSize: 13.sp),
                      ),
                    ),
                    onChanged: (value) {
                      createBusinessOrg.update((val) {
                        val?.orgType = value.name;
                      });
                    },
                  ),
                ),
              ),
            ),
            getItemWidget(
              title: "选择城市",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                height: 24.w,
                child: Button(
                    onPressed: () {
                      showPicker(context);
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: 12.w),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(createBusinessOrg.value.city!,
                              style:
                                  TextStyle(fontSize: 13.sp, color: aFF666666)),
                          Image.asset(
                            "arrd.png".imgAssts,
                            width: 8.w,
                            height: 12.w,
                          ),
                        ],
                      ),
                    )),
              ),
            ),
            getItemWidget(
              title: "社群logo",
              top: 8.w,
              bottom: 8.w,
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: Button(
                  onPressed: () {
                    getImageFile((response) {
                      createBusinessOrg.update((val) {
                        val?.logo = response!.key;
                      });
                    });
                  },
                  child: ClipOval(
                    child: Container(
                      color: aFFDBDBDB,
                      width: 50.w,
                      height: 50.w,
                      child: createBusinessOrg.value.logo == null
                          ? Container()
                          : CachedNetworkImage(
                              imageUrl: createBusinessOrg.value.logo!.imgURL,
                              fit: BoxFit.fill,
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            getItemWidget(
              title: "社群名称",
              bottom: 8.w,
              subtitle: Container(
                margin: EdgeInsets.only(
                  top: 4.w,
                  bottom: 4.w,
                ),
                alignment: Alignment.centerRight,
                width: double.infinity,
                child: Text(
                  "注：一年仅可修改2次名称均需提交审核",
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: aFF999999,
                  ),
                ),
              ),
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(createBusinessOrg.value.orgName,
                    onChanged: (str) {
                  createBusinessOrg.value.orgName = str;
                }),
              ),
            ),
            getItemWidget(
              title: "社群口号",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(createBusinessOrg.value.keyword,
                    onChanged: (str) {
                  createBusinessOrg.value.keyword = str;
                }),
              ),
            ),
            getItemWidget(
              title: "联系电话",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(createBusinessOrg.value.tel,
                    onChanged: (str) {
                  createBusinessOrg.value.tel = str;
                }),
              ),
            ),
            getItemWidget(
              title: "合作微信号",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(createBusinessOrg.value.wechat,
                    onChanged: (str) {
                  createBusinessOrg.value.wechat = str;
                }),
              ),
            ),
            getItemWidget(
              title: "详细地址",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(createBusinessOrg.value.address,
                    onChanged: (str) {
                  createBusinessOrg.value.address = str;
                }),
              ),
            ),
            getItemWidget(
              title: "入会费用",
              subtitle: Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                    left: 8.w, right: 20.w, top: 18.w, bottom: 18.w),
                color: aFFF7F6FB,
                child: Text(
                  "注: 入会费由创建社群方自行设定和更改，用户申请入会的费用\n创建方与申请者私下对接，会商脉不干涉，也不负责资金来往",
                  style: TextStyle(color: aFFBB937A, fontSize: 11.sp),
                ),
              ),
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 30.w,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      margin: EdgeInsets.only(right: 20.w),
                      child: Button(
                        onPressed: () {
                          createBusinessOrg.update((val) {
                            val?.feeType = 0;
                          });
                        },
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 5.w),
                              child: Image.asset(
                                createBusinessOrg.value.feeType == 0
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            ),
                            Text(
                              "免费",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(right: 2.w),
                      child: Button(
                        onPressed: () {
                          createBusinessOrg.update((val) {
                            val?.feeType = 1;
                          });
                        },
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 5.w),
                              child: Image.asset(
                                createBusinessOrg.value.feeType == 1
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            ),
                            Text(
                              "入会费",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: getInPutWidget(
                          createBusinessOrg.value.fee?.toStringAsFixed(0),
                          hitTextColor: aFFBB937A,
                          inputFormatter: FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9]')), onChanged: (str) {
                        if (str != null) {}
                        createBusinessOrg.value.fee =
                            double.tryParse(str!) ?? 0;
                      }),
                    ),
                    Text(
                      "元 起",
                      style: TextStyle(color: aFF333333, fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
            ),
            getItemWidget(
              title: "社群性质",
              subtitle: createBusinessOrg.value.orgKind == 0
                  ? Container()
                  : Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: aFFF2F2F2, width: 0.5),
                          borderRadius: BorderRadius.all(5.rdus)),
                      padding: EdgeInsets.only(
                          left: 8.w, right: 28.w, top: 18.w, bottom: 18.w),
                      child: Column(
                        children: [
                          Text(
                            "官方需上传执照和证明盖章",
                            style: TextStyle(color: aFF333333, fontSize: 11.sp),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 18.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Button(
                                  onPressed: () {
                                    getImageFile((response) {
                                      createBusinessOrg.update((val) {
                                        val?.companyLicense = response!.key;
                                      });
                                    });
                                  },
                                  child: Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                        color: aFFECECEC,
                                        borderRadius: BorderRadius.all(5.rdus)),
                                    child: Stack(
                                      children: [
                                        Container(
                                          alignment: Alignment.center,
                                          width: 80.w,
                                          height: 80.w,
                                          padding:
                                              EdgeInsets.only(bottom: 12.w),
                                          child: Image.asset(
                                              "plus.png".imgAssts,
                                              width: 24.w,
                                              height: 24.w),
                                        ),
                                        createBusinessOrg
                                                    .value.companyLicense ==
                                                null
                                            ? Container()
                                            : Positioned(
                                                child: CachedNetworkImage(
                                                  imageUrl: createBusinessOrg
                                                      .value
                                                      .companyLicense!
                                                      .imgURL,
                                                  width: 80.w,
                                                  fit: BoxFit.cover,
                                                  errorWidget: (context, url,
                                                          error) =>
                                                      const Icon(Icons.error),
                                                ),
                                              ),
                                        Positioned(
                                          left: 0,
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            color: aFF4C4C4C.withAlpha(47),
                                            alignment: Alignment.center,
                                            height: 18.w,
                                            child: Text(
                                              "执照上传",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12.sp),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  children: <Widget>[
                                    Button(
                                      onPressed: () {
                                        getImageFile((response) {
                                          createBusinessOrg.update((val) {
                                            val?.companySignature =
                                                response!.key;
                                          });
                                        });
                                      },
                                      child: Container(
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(
                                            color: aFFECECEC,
                                            borderRadius:
                                                BorderRadius.all(5.rdus)),
                                        child: Stack(
                                          children: [
                                            Container(
                                              alignment: Alignment.center,
                                              width: 80.w,
                                              height: 80.w,
                                              padding:
                                                  EdgeInsets.only(bottom: 12.w),
                                              child: Image.asset(
                                                  "plus.png".imgAssts,
                                                  width: 24.w,
                                                  height: 24.w),
                                            ),
                                            createBusinessOrg.value
                                                        .companySignature ==
                                                    null
                                                ? Container()
                                                : Positioned(
                                                    child: CachedNetworkImage(
                                                      imageUrl:
                                                          createBusinessOrg
                                                              .value
                                                              .companySignature!
                                                              .imgURL,
                                                      width: 80.w,
                                                      fit: BoxFit.cover,
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const Icon(
                                                              Icons.error),
                                                    ),
                                                  ),
                                            Positioned(
                                              left: 0,
                                              bottom: 0,
                                              right: 0,
                                              child: Container(
                                                color: aFF4C4C4C.withAlpha(47),
                                                alignment: Alignment.center,
                                                height: 18.w,
                                                child: Text(
                                                  "证明上传",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12.sp),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(top: 10.w),
                                      child: Button(
                                          child: Text(
                                        "证明样本",
                                        style: TextStyle(
                                            color: const Color(0xFF076EED),
                                            decoration:
                                                TextDecoration.underline,
                                            fontSize: 10.sp),
                                      )),
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      margin: EdgeInsets.only(right: 36.w),
                      child: Button(
                        onPressed: () {
                          createBusinessOrg.update((val) {
                            val?.orgKind = 0;
                          });
                        },
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 5.w),
                              child: Image.asset(
                                createBusinessOrg.value.orgKind == 0
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            ),
                            Text(
                              "民办",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(right: 94.w),
                      child: Button(
                        onPressed: () {
                          createBusinessOrg.update((val) {
                            val?.orgKind = 1;
                          });
                        },
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 5.w),
                              child: Image.asset(
                                createBusinessOrg.value.orgKind == 1
                                    ? "didselect.png".imgAssts
                                    : "disselect.png".imgAssts,
                                width: 20.w,
                                height: 20.w,
                              ),
                            ),
                            Text(
                              "官方",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: 32.w,
              ),
              child: Button(
                onPressed: () {
                  sendCreatOrg();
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
                    "提交审核",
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
              margin: EdgeInsets.only(top: 16.w, bottom: 100.w),
              child: Text(
                "是否通过24小时内请查看系统消息\n审核通过后可在编辑社群里进行编辑",
                style: TextStyle(
                  color: aFF333333,
                  fontSize: 11.sp,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget getInPutWidget(String? hitText,
      {Color textColor = aFF666666,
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
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: textInputAction,
        keyboardType: TextInputType.text,
        inputFormatters: inputFormats,
        decoration: getInputDecoration(
            hitText == null || hitText.isEmpty ? "请填写" : hitText,
            hitTextColor: hitTextColor),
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
      double top = 20,
      double bottom = 12,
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
                  left: 12.w,
                ),
                child: Text.rich(
                  TextSpan(
                      text: "* ",
                      style: TextStyle(color: aFFF80202, fontSize: 14.sp),
                      children: [
                        TextSpan(
                          text: title,
                          style: TextStyle(color: aFF333333, fontSize: 14.sp),
                        )
                      ]),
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
    );
  }

  getImageFile(void Function(PutResponse? response) fn) {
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

  showPicker(BuildContext context) async {
    Picker picker = Picker(
        adapter: PickerDataAdapter<String>(pickerData: chinaAreaList),
        changeToFirst: false,
        textAlign: TextAlign.left,
        textStyle: const TextStyle(color: aFF333333),
        selectedTextStyle: const TextStyle(color: aFFBB937A),
        columnPadding: const EdgeInsets.all(8.0),
        cancelTextStyle: TextStyle(
            color: aFFBB937A, fontWeight: FontWeight.w400, fontSize: 16.sp),
        confirmTextStyle: TextStyle(
            color: aFFBB937A, fontWeight: FontWeight.w400, fontSize: 16.sp),
        onConfirm: (Picker picker, List value) {
          createBusinessOrg.update((val) {
            List selectdValues = picker.getSelectedValues();

            if (selectdValues.length == 1) {
              val?.province = selectdValues[0];
            }
            if (selectdValues.length == 2) {
              val?.province = selectdValues[0];
              val?.city =
                  selectdValues[1] == "无" ? selectdValues[0] : selectdValues[1];
            }
            if (selectdValues.length == 3) {
              val?.province = selectdValues[0];
              val?.city =
                  selectdValues[1] == "无" ? selectdValues[0] : selectdValues[1];
              val?.area = selectdValues[2] == "无" ? val.city : selectdValues[2];
            }
          });
        });
    picker.showModal(context);
  }
}
