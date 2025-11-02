import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CreatVisitingCard.dart';

import 'package:hsm/model/SelectMubanResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'SelectMubanPage.dart';

class CreatVisitingCardPage extends StatefulWidget {
  const CreatVisitingCardPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatVisitingCardPageState createState() {
    CreatVisitingCardPageState state = CreatVisitingCardPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatVisitingCardPageState extends BaseState<CreatVisitingCardPage> {
  @override
  bool get wantKeepAlive => true;
  var creatVisitingCard = CreatVisitingCard().obs;
  late List chinaAreaList;
  List<BusinessTypeModel> didSelectbusinessTypeModelList = [];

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
  }

  sendCreatOrg() async {
    if (creatVisitingCard.value.muban == null ||
        creatVisitingCard.value.muban!.isEmpty) {
      showToast("请添加名片背景图");
      return;
    }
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

    var response = await NetWork.postWithTokenHttp(
        Api.businessCardCreate, creatVisitingCard.value.toMap());
    if (response["code"] == 1) {
      //使用TIMUIKitCore.getInstance()进行修改个人资料
      final CoreServicesImpl coreInstance = TIMUIKitCore.getInstance();
      //用户资料设置信息
      V2TimUserFullInfo userFullInfo = V2TimUserFullInfo(
        nickName: creatVisitingCard.value.username, // 用户昵称
        faceUrl: creatVisitingCard.value.avatar, //用户头像 url
      );
      V2TimCallback setSelfInfoRes =
          await coreInstance.setSelfInfo(userFullInfo: userFullInfo); //用户资料设置信息
      if (setSelfInfoRes.code == 0) {
        // 修改成功
      }
      if (globalUserData!.shareId.isNotEmpty) {
        Get.defaultDialog(
            confirmTextColor: Colors.white,
            title: "提示",
            middleText: "是否查看邀请者名片",
            textConfirm: "确定",
            textCancel: "取消",
            onCancel: () {
              popWidget();
              popWidget();
            },
            onConfirm: () {
              popWidget();
              pushReplacement(VisitingCardPage(
                userId: globalUserData!.shareId,
              ));
            });
      }
      popWidget();
    }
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
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(left: 12.w, top: 9.w),
                      child: Text(
                        "每个绑定微信的手机号仅能创建一张名片\n会商脉作为平台工具不会公开任何人的名片及信息\n用户可自行设置手机号和微信号的隐私保护\n会商脉是一款协助用户搭建公域社群和私域社群拓展商脉的工具",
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
                            isPublicBtn: true,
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
                            isPublicBtn: true,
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
                      isPublicBtn: true,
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
                      isPublicBtn: true,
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
                isPublicBtn: true,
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
                  isPublicBtn: true,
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
                    onChanged: (str) {
                      creatVisitingCard.value.companyName = str;
                    },
                  )),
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
                  isPublicBtn: true,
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
                  isPublicBtn: true,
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
                  onChanged: (str) {
                    creatVisitingCard.value.address = str;
                  },
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: 32.w,
              ),
              child: Button(
                isPublicBtn: true,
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
                    "创建完成",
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
                "可在编辑名片里设置编辑其他内容",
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

  Widget getInPutWidget(
    String? initText, {
    Color textColor = aFF666666,
    String hitText = "请填写",
    Color hitTextColor = aFF666666,
    void Function(String? str)? onChanged,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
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
          maxSelected: 3,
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
}
