import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/CreatConsultationModel.dart';
import 'package:hsm/pages/MyPublish/SelectBusinessOrgLisPage.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import 'ConsultationListWidget.dart';

class DisplayPermission {
  final bool state;
  final String displayNmame;
  DisplayPermission({
    required this.state,
    required this.displayNmame,
  });
}

///发布资讯
class CreatConsultationPage extends StatefulWidget {
  const CreatConsultationPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatConsultationPageState createState() {
    CreatConsultationPageState state = CreatConsultationPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatConsultationPageState extends BaseState<CreatConsultationPage> {
  var currentIndex = 0.obs;
  var creatConsultationModel = CreatConsultationModel().obs;

  RxList<BusinessOrg> didSelectBusinessOrgList = RxList<BusinessOrg>();

  var selectImagePath = ["", "", ""].obs;

  final FocusNode _focusNode = FocusNode();
  quillprefix.QuillController? _controller;
  Timer? _selectAllTimer;
  SelectionType _selectionType = SelectionType.none;
  var agreement = false.obs;
  var convention = false.obs;

  List<DisplayPermission> displayPermissionList = [];

  @override
  void deactivate() {
    // TODO: implement deactivate
    _selectAllTimer?.cancel();
    super.deactivate();
  }

  @override
  void initData() {
    displayPermissionList
        .add(DisplayPermission(state: true, displayNmame: "所有人可见"));
    displayPermissionList
        .add(DisplayPermission(state: false, displayNmame: "仅成员可见"));
    final doc = quillprefix.Document();

    _controller = quillprefix.QuillController(
        document: doc, selection: const TextSelection.collapsed(offset: 0));

    List<String>? phosts = creatConsultationModel.value.photos?.split(",");
    if (phosts != null) {
      for (int i = 0; i < phosts.length; i) {
        selectImagePath[i] = phosts[i];
      }
    }
  }

  sendConsultationData() async {
    if (creatConsultationModel.value.title == null) {
      showToast("请添加资讯标题");
      return;
    }

    if (creatConsultationModel.value.video == null &&
        creatConsultationModel.value.adCoverType! == 0) {
      showToast("请添加资讯视频封面");
      return;
    }

    if (selectImagePath.first.isEmpty &&
        creatConsultationModel.value.adCoverType! == 1) {
      showToast("请添加资讯封面图片");
      return;
    }

    if (creatConsultationModel.value.adCoverType! == 2 &&
        (selectImagePath.first.isEmpty || selectImagePath[1].isEmpty)) {
      showToast("请添加完整的资讯封面图片");
      return;
    }

    if (creatConsultationModel.value.adCoverType! == 3 &&
        (selectImagePath.first.isEmpty ||
            selectImagePath[1].isEmpty ||
            selectImagePath[2].isEmpty)) {
      showToast("请添加完整的资讯封面图片");
      return;
    }
    if (_controller?.document.length == 0) {
      showToast("请添加完整的资讯内容");
      return;
    }

    if (didSelectBusinessOrgList.isEmpty) {
      showToast("请选择要发布的社群");
      return;
    }

    creatConsultationModel.value.orgIds = didSelectBusinessOrgList
        .map((element) => element.id)
        .toList()
        .join(",");

    creatConsultationModel.value.content =
        jsonEncode(_controller?.document.toDelta().toJson());
    if (creatConsultationModel.value.adCoverType != 0) {
      selectImagePath.removeWhere((element) => element.isEmpty);
      creatConsultationModel.value.photos = selectImagePath.join(",");
    }
    var response = await NetWork.postWithTokenHttp(
        Api.publishNewsCreate, creatConsultationModel.value.toMap());
    if (response["code"] == 1) {
      creatConsultationModel.value = CreatConsultationModel();
      selectImagePath.value = ["", "", ""];
      _controller?.clear();
      showToast("发布成功");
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
                            "发布资讯",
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
                          "已发资讯",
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
                        getEditConsultationWidget(),
                        getConsultationEditTextFieldWidget(),
                      ],
                    )
                  : ConsultationListWidget(), //已发资讯
            ),
          ],
        ),
      ),
    );
  }

  List<DropdownMenuItem<DisplayPermission>> getDropdownMenuItemList() {
    List<DropdownMenuItem<DisplayPermission>> dropdownMenuItemList = [];
    for (var element in displayPermissionList) {
      dropdownMenuItemList.add(
        DropdownMenuItem(
          value: element,
          child: Text(element.displayNmame, style: TextStyle(fontSize: 13.sp)),
        ),
      );
    }
    return dropdownMenuItemList;
  }

  getEditConsultationWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            height: 34.w,
            color: aFFDBDBDB,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  "社群创建者及管理员可在PC端登录编辑发布资讯",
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
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            color: aFFEEEEEE,
            child: Text.rich(TextSpan(
              style: TextStyle(
                fontSize: 10.sp,
                color: aFF7D563E,
              ),
              children: const [
                TextSpan(text: "仅社群创建者及管理员可发布资讯，发布的资讯所有人可见\n普通用户"),
                TextSpan(
                  text: "1条/天",
                  style: TextStyle(
                    color: aFFFF6600,
                  ),
                ),
                TextSpan(text: "，认证会员"),
                TextSpan(
                  text: "2条/天\n",
                  style: TextStyle(
                    color: aFFFF6600,
                  ),
                ),
                TextSpan(text: "已发的资讯可在社群里查看记录"),
              ],
            )),
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w, bottom: 20.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    "选择社群",
                    style: TextStyle(fontSize: 15.sp, color: aFF333333),
                  ),
                ),
                Button(
                  onPressed: () {
                    pushWidget(SelectBusinessOrgLisPage(
                            maxSelect: 1,
                            didSelectBusinessOrgList: didSelectBusinessOrgList))
                        .then((value) {
                      if (value != null) {
                        // ignore: invalid_use_of_protected_member
                        didSelectBusinessOrgList.value.clear();
                        didSelectBusinessOrgList.addAll(value);
                      }
                    });
                  },
                  child: Container(
                    child: Row(
                      children: [
                        Obx(
                          () => Text(
                              didSelectBusinessOrgList.isEmpty
                                  ? "请选择"
                                  : didSelectBusinessOrgList.first.orgName,
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  color: didSelectBusinessOrgList.isEmpty
                                      ? aFF999999
                                      : aFF333333)),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13.w,
                          color: aFF999999,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: aFFF7F6FB,
            height: 1.w,
            width: double.infinity,
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w, bottom: 20.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 8.w,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    "选择权限",
                    style: TextStyle(fontSize: 15.sp, color: aFF333333),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  height: 24.w,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<DisplayPermission>(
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
                        height: 16.w,
                        child: Obx(
                          () => Text(
                            creatConsultationModel.value.displayPermissionNmae!,
                            maxLines: 1,
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.clip,
                            style: TextStyle(fontSize: 13.sp),
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        creatConsultationModel.update((val) {
                          val?.isPublic = value?.state;
                          val?.displayPermissionNmae = value?.displayNmame;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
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

  getConsultationEditTextFieldWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          getItemWidget(
              title: "资讯标题",
              edgeRight: 8.w,
              subtitle: Container(
                margin: EdgeInsets.only(bottom: 8.w),
                child: getInPutWidget(
                  creatConsultationModel.value.title == null
                      ? "请填写资讯标题"
                      : creatConsultationModel.value.title!,
                  maxLength: 100,
                  edgeLeft: 4,
                  textAlign: TextAlign.start,
                  keyboardType: TextInputType.text,
                  onChanged: (str) {
                    creatConsultationModel.value.title = str;
                  },
                ),
              ),
              rightWidget: Container()),
          getItemWidget(
            title: "资讯展示封面",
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
                            groupValue:
                                creatConsultationModel.value.adCoverType,
                            onChanged: (v) {
                              creatConsultationModel.update((val) {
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
                                text: "(不超30秒，不允许商业类资讯)",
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
                                  groupValue:
                                      creatConsultationModel.value.adCoverType,
                                  onChanged: (v) {
                                    creatConsultationModel.update((val) {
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
                                  groupValue:
                                      creatConsultationModel.value.adCoverType,
                                  onChanged: (v) {
                                    creatConsultationModel.update((val) {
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
                                groupValue:
                                    creatConsultationModel.value.adCoverType,
                                onChanged: (v) {
                                  creatConsultationModel.update((val) {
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
                      if (creatConsultationModel.value.adCoverType! == 0) {
                        Map? videoPaths = await getVideo(Permission.photos, 1,
                            maximumRecordingDuration: 30);
                        if (videoPaths != null && videoPaths.isNotEmpty) {
                          PutResponse? response = await ImageUpload.instance
                              .uploadFile(File(videoPaths["videoFilePath"]));
                          if (response != null) {
                            creatConsultationModel.update((val) {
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
                          (creatConsultationModel.value.adCoverType! > 0 &&
                                      selectImagePath[0].isEmpty) ||
                                  (creatConsultationModel.value.adCoverType ==
                                          0 &&
                                      creatConsultationModel.value.video ==
                                          null)
                              ? Container()
                              : CachedNetworkImage(
                                  imageUrl: creatConsultationModel
                                              .value.adCoverType ==
                                          0
                                      ? creatConsultationModel
                                          .value.video!.videoImg
                                      : selectImagePath[0].imgURL,
                                  fit: BoxFit.fill,
                                  width: 80.w,
                                  height: 80.w,
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                          (creatConsultationModel.value.adCoverType! > 0 &&
                                      selectImagePath[0].isEmpty) ||
                                  (creatConsultationModel.value.adCoverType ==
                                          0 &&
                                      creatConsultationModel.value.video ==
                                          null)
                              ? Container()
                              : Positioned(
                                  top: -10.w,
                                  right: -10.w,
                                  child: IconButton(
                                      onPressed: () {
                                        if (creatConsultationModel
                                                .value.adCoverType ==
                                            1) {
                                          creatConsultationModel.update((val) {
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
                  creatConsultationModel.value.adCoverType! > 1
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
                  creatConsultationModel.value.adCoverType! > 2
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
            child: Button(
              onPressed: () {
                sendConsultationData();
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
                    "同意《会商脉资讯投放协议》",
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
                    "同意《互联网资讯发布公约》",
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
