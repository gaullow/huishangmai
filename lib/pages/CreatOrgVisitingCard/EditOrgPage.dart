import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/BusinessOrgTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CreateBusinessOrg.dart';
import 'package:hsm/model/OrgSummaryDetailResponse.dart';
import 'package:hsm/model/SelectMubanResponse.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'SelectMubanPage.dart';

class EditOrgPage extends StatefulWidget {
  final BusinessOrg org;
  const EditOrgPage({Key? key, required this.org}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  EditOrgPageState createState() {
    EditOrgPageState state = EditOrgPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class EditOrgPageState extends BaseState<EditOrgPage> {
  var createBusinessOrg = CreateBusinessOrg().obs;
  late List chinaAreaList;
  final FocusNode _focusNode = FocusNode();
  quillprefix.QuillController? _controller;
  Timer? _selectAllTimer;
  SelectionType _selectionType = SelectionType.none;
  var isUnfold = true.obs;

  List<BusinessOrgType> businessOrgTypeList = [];
  Map<String, TextEditingController> textEditingControllerMap = {};

  @override
  void initData() async {
    try {
      createBusinessOrg.update((val) {
        val?.id = widget.org.id;
        val?.muban = widget.org.muban;
        val?.isMuban = widget.org.isMuban;
        val?.color = widget.org.color;
        val?.orgType = widget.org.orgType;
        val?.province = widget.org.province;
        val?.city = widget.org.city;
        val?.area = widget.org.area;
        val?.address = widget.org.address;
        val?.logo = widget.org.logo;
        val?.orgName = widget.org.orgName;
        val?.keyword = widget.org.keyword;
        val?.tel = widget.org.tel;
        val?.wechat = widget.org.wechat;
        val?.feeType = widget.org.feeType.number;
        val?.fee = widget.org.fee;
        val?.orgKind = widget.org.orgKind.number;
      });

      final doc = quillprefix.Document();

      _controller = quillprefix.QuillController(
          document: doc, selection: const TextSelection.collapsed(offset: 0));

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
      }
      response = await NetWork.getWithTokenHttp(
        Api.orgSummaryDetail + "/${createBusinessOrg.value.id}",
      );
      if (response["code"] == 1) {
        OrgSummaryDetailResponse res =
            OrgSummaryDetailResponse.fromMap(response);
        if (res.data.content != null && res.data.content!.isNotEmpty) {
          final doc =
              quillprefix.Document.fromJson(jsonDecode(res.data.content!));

          _controller?.document = doc;
        }

        createBusinessOrg.update((val) {
          val?.video = res.data.video;
          val?.content = res.data.content;
        });
      }
    } catch (e) {}
    dismissLoading();
  }

  sendCreateBusinessOrg() async {
    createBusinessOrg.value.content =
        jsonEncode(_controller?.document.toDelta().toJson());
    await NetWork.putWithTokenHttp(Api.orgSummaryUpdate, {
      "orgId": createBusinessOrg.value.id,
      "video": createBusinessOrg.value.video,
      "content": createBusinessOrg.value.content,
    });
  }

  sendCreatOrg() async {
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
    if (createBusinessOrg.value.muban == null ||
        createBusinessOrg.value.muban!.isEmpty) {
      showToast("请添加社群图片");
      return;
    }

    await sendCreateBusinessOrg();
    var response = await NetWork.putWithTokenHttp(
        Api.businessOrgUpdate, createBusinessOrg.value.toMap());
    if (response["code"] == 1) {
      showToast("编辑成功");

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
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          leading: Builder(
            builder: (BuildContext context) {
              return IconButton(
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  popWidget();
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          elevation: 0.0,
          title: Text(
            "编辑社群",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: CustomScrollView(
          slivers: [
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
                        val?.orgType = value;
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
                    "createBusinessOrg.value.orgName", onChanged: (str) {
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
                    "createBusinessOrg.value.keyword", onChanged: (str) {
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
                child: getInPutWidget(
                    createBusinessOrg.value.tel, "createBusinessOrg.value.tel",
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
                    "createBusinessOrg.value.wechat", onChanged: (str) {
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
                    "createBusinessOrg.value.address", onChanged: (str) {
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
                      margin: EdgeInsets.only(right: 36.w),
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
                          "createBusinessOrg.value.fee",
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
            Container(
              margin: EdgeInsets.only(top: 18.w, bottom: 18.w),
              child: Button(
                onPressed: () {
                  isUnfold.value = !isUnfold.value;
                },
                child: Row(
                  children: [
                    Container(
                        padding: EdgeInsets.only(
                            top: 2.w, bottom: 2.w, left: 6.w, right: 6.w),
                        decoration: BoxDecoration(
                            border: Border.all(color: aFFBB937A, width: 0.5),
                            borderRadius: BorderRadius.all(2.rdus)),
                        child: Obx(
                          () => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(isUnfold.value ? "收 起" : "展 开",
                                  style: TextStyle(
                                      color: aFFBB937A, fontSize: 10.sp)),
                              Icon(
                                  isUnfold.value
                                      ? Icons.keyboard_arrow_down
                                      : Icons.keyboard_arrow_up,
                                  size: 10.w,
                                  color: aFFBB937A)
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
            Obx(() => isUnfold.value
                ? Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: [
                            Container(
                              width: 4.w,
                              height: 18.w,
                              decoration: BoxDecoration(
                                  color: aFFBB937A,
                                  borderRadius: BorderRadius.all(2.rdus)),
                            ),
                            Container(
                              margin: EdgeInsets.only(left: 6.w),
                              child: Text(
                                "编辑社群介绍内容",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: aFF333333,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          margin: EdgeInsets.only(top: 18.w),
                          width: 344.w,
                          height: 180.w,
                          decoration: BoxDecoration(
                              color: aFFDFDFDF,
                              borderRadius: BorderRadius.all(2.rdus)),
                          child: Button(
                            onPressed: () {
                              getVideoFile((response) {
                                createBusinessOrg.update((val) {
                                  val?.video = response!.key;
                                });
                              });
                            },
                            child: Stack(
                              children: [
                                SizedBox.expand(
                                  child: Obx(
                                    () => createBusinessOrg.value.video !=
                                                null &&
                                            createBusinessOrg
                                                .value.video!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: createBusinessOrg
                                                .value.video!.videoImg,
                                            fit: BoxFit.cover,
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              Image.asset("addimg.png".imgAssts,
                                                  width: 35.w, height: 35.w),
                                              Container(
                                                margin: EdgeInsets.only(
                                                  top: 15.w,
                                                ),
                                                child: Text(
                                                  "请上传社群介绍视频",
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    color: aFFAAAAAA,
                                                  ),
                                                ),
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
                          margin: EdgeInsets.only(top: 18.w, bottom: 8.w),
                          child: Text(
                            "编辑内容",
                            style: TextStyle(fontSize: 15.w, color: aFF333333),
                          ),
                        ),
                        Container(
                          width: 344.w,
                          // height: 750.w,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: aFFF1F1F1, width: 0.5),
                              borderRadius: BorderRadius.all(15.rdus)),
                          child: Column(
                            // crossAxisAlignment: CrossAxisAlignment.center,
                            // mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              quillprefix.QuillEditor(
                                minHeight: 750.w,
                                controller: _controller!,
                                scrollController: ScrollController(),
                                scrollable: false,
                                focusNode: _focusNode,
                                autoFocus: false,
                                readOnly: false,
                                placeholder: '请输入内容...',
                                enableSelectionToolbar: true,
                                expands: false,
                                padding: EdgeInsets.all(12.w),
                                onImagePaste: (Uint8List imageBytes) {
                                  return onImagePaste(imageBytes,
                                      () => _controller!.moveCursorToEnd());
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
                                child: getQuillToolbar(
                                    _controller!, _focusNode.requestFocus),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Container()),
            Container(
              margin: EdgeInsets.only(top: 32.w, bottom: 100.w),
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
                    "完成提交",
                    maxLines: 1,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getInPutWidget(String? initText, String id,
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
    TextEditingController? textEditingController = textEditingControllerMap[id];
    if (textEditingController == null) {
      textEditingController = TextEditingController(text: initText);
      textEditingControllerMap[id] = textEditingController;
    }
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
            String city = selectdValues.last;
            if (city == "无") {
              city = selectdValues[1];
            }
            if (city == "无") {
              city = selectdValues[0];
            }

            val?.city = city;
          });
        });
    picker.showModal(context);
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

  void _startTripleClickTimer() {
    _selectAllTimer = Timer(const Duration(milliseconds: 900), () {
      _selectionType = SelectionType.none;
    });
  }
}

class NotesEmbedBuilder extends quillprefix.EmbedBuilder {
  NotesEmbedBuilder({required this.addEditNote});

  Future<void> Function(BuildContext context, {quillprefix.Document? document})
      addEditNote;

  @override
  String get key => 'notes';

  @override
  Widget build(
    BuildContext context,
    quillprefix.QuillController controller,
    quillprefix.Embed node,
    bool readOnly,
    bool inline,
  ) {
    final notes = NotesBlockEmbed(node.value.data).document;

    return Material(
      color: Colors.transparent,
      child: ListTile(
        title: Text(
          notes.toPlainText().replaceAll('\n', ' '),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        leading: const Icon(Icons.notes),
        onTap: () => addEditNote(context, document: notes),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }
}

class NotesBlockEmbed extends quillprefix.CustomBlockEmbed {
  const NotesBlockEmbed(String value) : super(noteType, value);

  static const String noteType = 'notes';

  static NotesBlockEmbed fromDocument(quillprefix.Document document) =>
      NotesBlockEmbed(jsonEncode(document.toDelta().toJson()));

  quillprefix.Document get document =>
      quillprefix.Document.fromJson(jsonDecode(data));
}
