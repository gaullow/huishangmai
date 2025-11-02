import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CreatVisitingCard.dart';

import 'package:hsm/model/SelectMubanResponse.dart';
import 'package:hsm/model/VisitingCardResponse.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:path/path.dart' as pathprefix;

import 'SelectMubanPage.dart';

enum _SelectionType {
  none,
  word,
  // line,
}

class EditOrgVisitingCardPage extends StatefulWidget {
  const EditOrgVisitingCardPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  EditOrgVisitingCardPageState createState() {
    EditOrgVisitingCardPageState state = EditOrgVisitingCardPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class EditOrgVisitingCardPageState extends BaseState<EditOrgVisitingCardPage> {
  var creatVisitingCard = CreatVisitingCard().obs;
  late List chinaAreaList;
  List<BusinessTypeModel> didSelectbusinessTypeModelList = [];
  final FocusNode _focusNode = FocusNode();
  quillprefix.QuillController? _controller;
  Timer? _selectAllTimer;
  _SelectionType _selectionType = _SelectionType.none;
  Map<String, TextEditingController> textEditingControllerMap = {};

  getVisitingCardData([bool upDate = false]) async {
    var response = await NetWork.getWithTokenHttp(Api.businessCardDetail);
    try {
      if (response["code"] == 1) {
        VisitingCardResponse res = VisitingCardResponse.fromMap(response);
        VisitingCard visitingCard = res.data;
        creatVisitingCard.update((val) {
          val?.address = visitingCard.address;
          val?.area = visitingCard.area;
          val?.avatar = visitingCard.avatar;
          val?.city = visitingCard.city;
          val?.color = visitingCard.color;
          val?.companyName = visitingCard.companyName;
          val?.hangye = visitingCard.hangye;
          val?.isMuban = visitingCard.isMuban;
          val?.wxcode = visitingCard.wxcode;
          val?.hangyeCode = visitingCard.hangyeCode;
          val?.muban = visitingCard.muban;
          val?.province = visitingCard.province;
          val?.username = visitingCard.username;
          val?.zhiwei = visitingCard.zhiwei;
          val?.video = visitingCard.video;
          val?.content = visitingCard.content;
        });

        if (res.data.content.isNotEmpty) {
          final doc =
              quillprefix.Document.fromJson(jsonDecode(res.data.content));
          _controller?.document = doc;
        } else {
          final doc = quillprefix.Document();
          _controller?.document = doc;
        }
      }
    } catch (e) {}
    dismissLoading();
  }

  @override
  void initData() async {
    getVisitingCardData();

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
    _focusNode.unfocus();
  }

  sendCreatOrg() async {
    if (creatVisitingCard.value.avatar == null) {
      showToast("请添加头像");
      return;
    }
    if (creatVisitingCard.value.username == null ||
        creatVisitingCard.value.username!.isEmpty) {
      showToast("请添加名称");
      return;
    }
    if (creatVisitingCard.value.zhiwei == null ||
        creatVisitingCard.value.zhiwei!.isEmpty) {
      showToast("请添加职位");
      return;
    }
    if (creatVisitingCard.value.companyName == null ||
        creatVisitingCard.value.companyName!.isEmpty) {
      showToast("请添公司名");
      return;
    }
    if (creatVisitingCard.value.hangyeCode == null ||
        creatVisitingCard.value.hangyeCode!.isEmpty) {
      showToast("请添所属行业");
      return;
    }
    if (creatVisitingCard.value.address == null ||
        creatVisitingCard.value.address!.isEmpty) {
      showToast("请添详细地址");
      return;
    }

    if (creatVisitingCard.value.muban == null ||
        creatVisitingCard.value.muban!.isEmpty) {
      showToast("请添加名片背景图片");
      return;
    }

    creatVisitingCard.value.content =
        jsonEncode(_controller?.document.toDelta().toJson());

    Map creatVisitingCardMap = creatVisitingCard.value.toMap();
    var response = await NetWork.putWithTokenHttp(
        Api.businessCardUpdate, creatVisitingCardMap);
    if (response["code"] == 1) {
      showToast("编辑成功");
      //使用TIMUIKitCore.getInstance()进行修改个人资料
      // creatVisitingCardMap.remove(key);
      final CoreServicesImpl coreInstance = TIMUIKitCore.getInstance();
      //用户资料设置信息
      V2TimUserFullInfo userFullInfo = V2TimUserFullInfo(
        nickName: creatVisitingCard.value.username, // 用户昵称
        faceUrl: creatVisitingCard.value.avatar!.imgURL, //用户头像 url
        // customInfo:
      );
      V2TimCallback setSelfInfoRes =
          await coreInstance.setSelfInfo(userFullInfo: userFullInfo); //用户资料设置信息
      if (setSelfInfoRes.code == 0) {
        // 修改成功
      }
      popWidget();
    }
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
            "编辑名片",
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
                    "个人名片内容填写",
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
                    "(建议自行设计上传，像素688*300)",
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
                    height: 180.w,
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
                                creatVisitingCard.update((val) {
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
                                  await NetWork.getHttp(Api.bannerMuban);
                              if (response["code"] == 1) {
                                SelectMubanResponse selectMubanResponse =
                                    SelectMubanResponse.fromMap(response);
                                String? selectMubanImg = await pushWidget(
                                    SelectMubanPage(
                                        selectMubanList:
                                            selectMubanResponse.data));
                                if (selectMubanImg != null) {
                                  creatVisitingCard.update((val) {
                                    val?.isMuban = true;
                                    val?.muban = selectMubanImg;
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
                  creatVisitingCard.value.muban == null
                      ? Container()
                      : Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: CachedNetworkImage(
                            imageUrl: creatVisitingCard.value.muban!.imgURL,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                  Positioned(
                    bottom: 0,
                    child: Button(
                      onPressed: () {
                        creatVisitingCard.update((val) {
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
                        var response = await NetWork.getHttp(Api.bannerMuban);
                        if (response["code"] == 1) {
                          SelectMubanResponse selectMubanResponse =
                              SelectMubanResponse.fromMap(response);
                          String? selectMubanImg = await pushWidget(
                              SelectMubanPage(
                                  selectMubanList: selectMubanResponse.data));
                          if (selectMubanImg != null) {
                            creatVisitingCard.update((val) {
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
                        pickerColor: creatVisitingCard.value.color!.toColor,
                        onColorChanged: (color) {
                          creatVisitingCard.update((val) {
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
                      color: creatVisitingCard.value.color?.toColor,
                      borderRadius: BorderRadius.all(2.rdus)),
                ),
              ),
            ),
            getItemWidget(
              title: "上传头像",
              top: 8.w,
              bottom: 8.w,
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: Button(
                  onPressed: () {
                    getImageFile((response) {
                      creatVisitingCard.update((val) {
                        val?.avatar = response!.key;
                      });
                    });
                  },
                  child: ClipOval(
                    child: Container(
                      color: aFFDBDBDB,
                      width: 50.w,
                      height: 50.w,
                      child: creatVisitingCard.value.avatar == null
                          ? Container()
                          : CachedNetworkImage(
                              imageUrl: creatVisitingCard.value.avatar!.imgURL,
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
              title: "输入姓名",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(
                  creatVisitingCard.value.username,
                  "creatVisitingCard.value.username",
                  onChanged: (str) {
                    creatVisitingCard.value.username = str;
                  },
                ),
              ),
            ),
            getItemWidget(
              title: "职位职称",
              rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                    creatVisitingCard.value.zhiwei,
                    "creatVisitingCard.value.zhiwei",
                    onChanged: (str) {
                      creatVisitingCard.value.zhiwei = str;
                    },
                  )),
            ),
            getItemWidget(
              title: "公司名称",
              rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                    creatVisitingCard.value.companyName,
                    "creatVisitingCard.value.companyName",
                    onChanged: (str) {
                      creatVisitingCard.value.companyName = str;
                    },
                  )),
            ),
            getItemWidget(
              title: "微信号",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(
                  creatVisitingCard.value.wxcode,
                  "creatVisitingCard.value.wxcode",
                  onChanged: (str) {
                    creatVisitingCard.value.wxcode = str;
                  },
                ),
              ),
            ),
            getItemWidget(
              title: "所属行业",
              bottom: 8.w,
              subtitle: Container(
                margin: EdgeInsets.only(
                  top: 4.w,
                  bottom: 4.w,
                ),
                alignment: Alignment.centerRight,
                width: double.infinity,
                child: Text(
                  "最多选择三个行业，3个月方可以更改1次",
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
                height: 24.w,
                child: Button(
                  onPressed: () {
                    showMultiSelect(context);
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 12.w),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(creatVisitingCard.value.hangye ?? "请选择",
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF666666)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 12.w,
                        ),
                      ],
                    ),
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
                        Text(
                            creatVisitingCard.value.province! +
                                creatVisitingCard.value.city! +
                                creatVisitingCard.value.area!,
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF666666)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 12.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            getItemWidget(
              title: "详细地址",
              rightWidget: Container(
                padding: EdgeInsets.only(
                  left: 8.w,
                ),
                child: getInPutWidget(
                  creatVisitingCard.value.address,
                  "creatVisitingCard.value.address",
                  onChanged: (str) {
                    creatVisitingCard.value.address = str;
                  },
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 18.w, bottom: 18.w),
              child: Button(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.only(
                          top: 2.w, bottom: 2.w, left: 6.w, right: 6.w),
                      decoration: BoxDecoration(
                          border: Border.all(color: aFFBB937A, width: 0.5),
                          borderRadius: BorderRadius.all(2.rdus)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("展 开",
                              style:
                                  TextStyle(color: aFFBB937A, fontSize: 10.sp)),
                          Icon(Icons.keyboard_arrow_up,
                              size: 10.w, color: aFFBB937A)
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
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
                          "编辑名片介绍内容",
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
                          creatVisitingCard.update((val) {
                            val?.video = response!.key;
                          });
                        });
                      },
                      child: Stack(
                        children: [
                          SizedBox.expand(
                            child: Obx(
                              () => creatVisitingCard.value.video != null &&
                                      creatVisitingCard.value.video!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: creatVisitingCard
                                          .value.video!.videoImg,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) =>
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
                                            "请上传个人介绍视频",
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
                          child: getQuillToolbar(),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: 32.w,
                bottom: 100.w,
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

  Widget getInPutWidget(
    String? initText,
    String id, {
    Color textColor = aFF666666,
    String hitText = "请填写",
    Color hitTextColor = aFF666666,
    void Function(String? str)? onChanged,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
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
        controller: textEditingController,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: textInputAction,
        keyboardType: TextInputType.text,
        inputFormatters: <TextInputFormatter>[
          LengthLimitingTextInputFormatter(24) //限制长度
        ],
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
                ),
              )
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

  void showMultiSelect(BuildContext context) async {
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
    if (creatVisitingCard.value.hangye != null &&
        creatVisitingCard.value.hangye!.isNotEmpty) {
      List<String> hangyeSelectList =
          creatVisitingCard.value.hangye!.split("|");
      for (var animal in businessTypeModelList) {
        if (hangyeSelectList.any((element) {
          return animal.name.contains(element);
        })) {
          initialValue.add(animal);
        }
      }
    }

    // ignore: use_build_context_synchronously
    await showModalBottomSheet(
      isScrollControlled: true, // required for min/max child size
      context: context,
      builder: (ctx) {
        return MultiSelectBottomSheet(
          maxSelected: 3,
          selectedColor: aFFBB937A,
          items: items,
          title: Text("请选择 最多三个行业",
              style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          cancelText:
              Text("取消", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          confirmText:
              Text("确定", style: TextStyle(fontSize: 16.sp, color: aFF333333)),
          initialValue: initialValue,
          onSelectionChanged: (List<BusinessTypeModel> list) {},
          onConfirm: (values) {
            didSelectbusinessTypeModelList.clear();
            didSelectbusinessTypeModelList.addAll(values);
            if (values.isNotEmpty) {
              creatVisitingCard.update((val) {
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
          creatVisitingCard.update((val) {
            List selectdValues = picker.getSelectedValues();

            if (selectdValues.length == 1) {
              val?.province = selectdValues[0];
            }
            if (selectdValues.length == 2) {
              val?.province = selectdValues[0];
              val?.city = selectdValues[1];
            }
            if (selectdValues.length == 3) {
              val?.province = selectdValues[0];
              val?.city = selectdValues[1];
              val?.area = selectdValues[2];
            }
          });
        });
    picker.showModal(context);
  }

  getQuillToolbar() {
    return quillprefix.QuillToolbar.basic(
      controller: _controller!,
      showFontFamily: false,
      // showFontSize: false,
      showBoldButton: false,
      showItalicButton: false,
      showUnderLineButton: false,
      showStrikeThrough: false,
      showInlineCode: false,
      showColorButton: false,
      showBackgroundColorButton: false,
      showClearFormat: false,
      showLeftAlignment: false,
      showCenterAlignment: false,
      showRightAlignment: false,
      showJustifyAlignment: false,
      showHeaderStyle: false,
      showListNumbers: false,
      showListBullets: false,
      showListCheck: false,
      showCodeBlock: false,
      showQuote: false,
      showIndent: false,
      showLink: false,
      // showUndo: true,
      // showRedo: true,
      multiRowsDisplay: false,
      showSearchButton: false,
      embedButtons: FlutterQuillEmbeds.buttons(
        showVideoButton: false,
        showCameraButton: false,
        onImagePickCallback: _onImagePickCallback,
      ),
      // showAlignmentButtons: true,
      afterButtonPressed: _focusNode.requestFocus,
      locale: const Locale('zh', 'cn'),
    );
  }

  bool _onTripleClickSelection() {
    final controller = _controller!;

    _selectAllTimer?.cancel();
    _selectAllTimer = null;

    if (controller.selection.isCollapsed) {
      _selectionType = _SelectionType.none;
    }

    if (_selectionType == _SelectionType.none) {
      _selectionType = _SelectionType.word;
      _startTripleClickTimer();
      return false;
    }

    if (_selectionType == _SelectionType.word) {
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

      _selectionType = _SelectionType.none;

      _startTripleClickTimer();

      return true;
    }

    return false;
  }

  void _startTripleClickTimer() {
    _selectAllTimer = Timer(const Duration(milliseconds: 900), () {
      _selectionType = _SelectionType.none;
    });
  }

  Future<String> _onImagePickCallback(File file) async {
    PutResponse? response = await ImageUpload.instance.uploadFile(file);
    if (response != null) {
      return response.key!.imgURL;
    }
    // Copies the picked file from temporary cache to applications directory
    final appDocDir = await getApplicationDocumentsDirectory();
    final copiedFile =
        await file.copy('${appDocDir.path}/${pathprefix.basename(file.path)}');
    return copiedFile.path.toString();
  }

  Future<String> _onImagePaste(Uint8List imageBytes) async {
    // Saves the image to applications directory
    final appDocDir = await getApplicationDocumentsDirectory();
    final file = await File(
            '${appDocDir.path}/${pathprefix.basename('${DateTime.now().millisecondsSinceEpoch}.png')}')
        .writeAsBytes(imageBytes, flush: true);
    return file.path.toString();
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
