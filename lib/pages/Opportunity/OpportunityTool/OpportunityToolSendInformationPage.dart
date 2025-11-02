import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_picker/picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/SendInformationModel.dart';
import 'package:hsm/model/ToolPlaceAcreageResponse.dart';
import 'package:hsm/model/ToolPlaceDetailResponse.dart';
import 'package:hsm/model/ToolPlaceTypeResponse.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/pages/Opportunity/OpportunityTool/OpportunityToolPastInformationPage.dart';

import 'OpportunityToolSiteInformationDetailPage.dart';

class OpportunityToolSendInformationPage extends StatefulWidget {
  final List<ToolPlaceAcreage> toolPlaceAcreageList;
  final List<ToolPlaceType> toolPlaceTypeList;
  const OpportunityToolSendInformationPage(
      {Key? key,
      required this.toolPlaceAcreageList,
      required this.toolPlaceTypeList})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolSendInformationPageState createState() {
    OpportunityToolSendInformationPageState state =
        OpportunityToolSendInformationPageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolSendInformationPageState
    extends BaseState<OpportunityToolSendInformationPage> {
  List<BusinessTypeModel> didSelectbusinessTypeModelList = [];
  var sendInformationModel = SendInformationModel().obs;
  quillprefix.QuillController? _controller;
  final FocusNode _focusNode = FocusNode();
  Timer? _selectAllTimer;
  SelectionType _selectionType = SelectionType.none;

  late List chinaAreaList;
  @override
  void dispose() {
    _selectAllTimer?.cancel();
    super.dispose();
  }

  toolPlaceCreate() async {
    if (sendInformationModel.value.acreage!.isEmpty) {
      showToast("请选择场地面积");
      return;
    }
    if (sendInformationModel.value.placeType!.isEmpty) {
      showToast("请选择场地性质");
      return;
    }
    if (sendInformationModel.value.province!.isEmpty &&
        sendInformationModel.value.city!.isEmpty) {
      showToast("请选择场地区域");
      return;
    }
    if (sendInformationModel.value.section!.isEmpty) {
      showToast("请选择发布板块");
      return;
    }
    if (sendInformationModel.value.title!.isEmpty) {
      showToast("请填写标题");
      return;
    }
    sendInformationModel.value.content =
        jsonEncode(_controller?.document.toDelta().toJson());
    if (sendInformationModel.value.content!.isEmpty) {
      showToast("请填写述信息");
      return;
    }
    var response = await NetWork.postWithTokenHttp(
        Api.toolPlaceCreate, sendInformationModel.value.toMap());
    if (response["code"] == 1) {
      showToast("发布成功");
      popWidget();
    }
  }

  @override
  void initData() async {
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
  }

  Widget initView(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: "#FF36C9C2".toColor,
        primarySwatch: createMaterialColor("#FF36C9C2".toColor),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: "#FF36C9C2".toColor,
          selectionColor: "#FF36C9C2".toColor,
          selectionHandleColor: "#FF36C9C2".toColor,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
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
          elevation: 0.4,
          title: Text(
            "发布信息",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: NestedScrollView(
          headerSliverBuilder: headerSliverBuilder,
          body: getBody(),
        ),
      ),
    );
  }

  showPicker(BuildContext context) async {
    Picker picker = Picker(
        adapter: PickerDataAdapter<String>(pickerData: chinaAreaList),
        changeToFirst: false,
        textAlign: TextAlign.left,
        textStyle: const TextStyle(color: aFF333333),
        selectedTextStyle: TextStyle(
          color: "#FF36C9C2".toColor,
        ),
        columnPadding: const EdgeInsets.all(8.0),
        cancelTextStyle: TextStyle(
            color: "#FF36C9C2".toColor,
            fontWeight: FontWeight.w400,
            fontSize: 16.sp),
        confirmTextStyle: TextStyle(
            color: "#FF36C9C2".toColor,
            fontWeight: FontWeight.w400,
            fontSize: 16.sp),
        onConfirm: (Picker picker, List value) {
          List selectdValues = picker.getSelectedValues();
          // String province = city = area = "";
          if (selectdValues.length == 1) {
            sendInformationModel.value.province = selectdValues[0];
          }
          if (selectdValues.length == 2) {
            sendInformationModel.value.province = selectdValues[0];
            sendInformationModel.value.city =
                selectdValues[1] == "无" ? "" : selectdValues[1];
          }
          if (selectdValues.length == 3) {
            sendInformationModel.value.province = selectdValues[0];
            sendInformationModel.value.city =
                selectdValues[1] == "无" ? "" : selectdValues[1];
            sendInformationModel.value.area =
                selectdValues[2] == "无" ? "" : selectdValues[2];
          }
          setState(() {});
        });

    picker.showModal(context);
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = aFF666666,
      String hitText = "请填写",
      Color hitTextColor = aFF666666,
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
          // cursorColor: "#FF36C9C2".toColor,
          // selectionColor:"#FF36C9C2".toColor,
          textAlign: textAlign,
          textInputAction: TextInputAction.next,
          keyboardType: keyboardType,
          controller: TextEditingController(text: initText),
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
        ));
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

  List<Widget> headerSliverBuilder(
      BuildContext context, bool innerBoxIsScrolled) {
    return [
      SliverToBoxAdapter(
        child: Column(
          children: <Widget>[
            getItemWidget(
              title: "发布版块",
              bottom: 8.w,
              rightWidget: Container(
                padding: EdgeInsets.only(
                  right: 4.w,
                ),
                height: 24.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                      alignment: AlignmentDirectional.centerEnd,
                      icon: Padding(
                        padding: EdgeInsets.only(
                          right: 8.w,
                        ),
                        child: Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 8.w,
                          color: aFF333333,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: "场地求租求购",
                          child: SizedBox(
                            child: Text("场地求租求购",
                                style: TextStyle(
                                    fontSize: 13.sp, color: aFF666666)),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "场地出租出售",
                          child: SizedBox(
                            child: Text("场地出租出售",
                                style: TextStyle(
                                    fontSize: 13.sp, color: aFF666666)),
                          ),
                        ),
                      ],
                      hint: Obx(
                        () => Text(
                          sendInformationModel.value.section!,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(fontSize: 13.sp, color: aFF666666),
                        ),
                      ),
                      onChanged: (value) {
                        sendInformationModel.update((val) {
                          val?.section = value;
                        });
                      }),
                ),
              ),
            ),
            getItemWidget(
              title: "场地性质",
              bottom: 8.w,
              rightWidget: Container(
                padding: EdgeInsets.only(
                  right: 4.w,
                ),
                height: 24.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                      alignment: AlignmentDirectional.centerEnd,
                      icon: Padding(
                        padding: EdgeInsets.only(
                          right: 8.w,
                        ),
                        child: Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 8.w,
                          color: aFF666666,
                        ),
                      ),
                      items: widget.toolPlaceTypeList
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: SizedBox(
                                child: Text(e.name,
                                    style: TextStyle(
                                        fontSize: 13.sp, color: aFF666666)),
                              ),
                            ),
                          )
                          .toList(),
                      hint: Obx(
                        () => Text(
                          sendInformationModel.value.placeTypeName!,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(fontSize: 13.sp, color: aFF666666),
                        ),
                      ),
                      onChanged: (value) {
                        sendInformationModel.update((val) {
                          val?.placeType = value?.code;
                          val?.placeTypeName = value?.name;
                        });
                      }),
                ),
              ),
            ),
            getItemWidget(
              title: "场地面积",
              bottom: 8.w,
              rightWidget: Container(
                padding: EdgeInsets.only(
                  right: 4.w,
                ),
                height: 24.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                      alignment: AlignmentDirectional.centerEnd,
                      icon: Padding(
                        padding: EdgeInsets.only(
                          right: 8.w,
                        ),
                        child: Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 8.w,
                          color: aFF333333,
                        ),
                      ),
                      items: widget.toolPlaceAcreageList
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: SizedBox(
                                child: Text(e.name,
                                    style: TextStyle(
                                        fontSize: 13.sp, color: aFF666666)),
                              ),
                            ),
                          )
                          .toList(),
                      hint: Obx(
                        () => Container(
                          child: Text(
                            sendInformationModel.value.acreageName!,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: TextStyle(fontSize: 13.sp, color: aFF666666),
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        sendInformationModel.update((val) {
                          val?.acreage = value?.code;
                          val?.acreageName = value?.name;
                        });
                      }),
                ),
              ),
            ),
            getItemWidget(
              title: "场地区域",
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
                            sendInformationModel.value.province! +
                                sendInformationModel.value.city! +
                                sendInformationModel.value.area!,
                            style:
                                TextStyle(fontSize: 13.sp, color: aFF666666)),
                        Image.asset(
                          "arrd.png".imgAssts,
                          width: 8.w,
                          height: 8.w,
                          color: aFF333333,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            getItemWidget(
                title: "广告标题",
                subtitle: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 26.w),
                  child: getInPutWidget(
                    sendInformationModel.value.title,
                    hitText: "填写:具体位置、面积、金额说明附加费用等关注点，方便用户关键词搜索，标题限40字以内。",
                    maxLength: 40,
                    edgeLeft: 4,
                    textAlign: TextAlign.start,
                    keyboardType: TextInputType.text,
                    onChanged: (str) {
                      sendInformationModel.value.title = str;
                    },
                  ),
                ),
                rightWidget: Container()),
          ],
        ),
      ),
    ];
  }

  Widget getBody() {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 20.w, bottom: 8.w, left: 15.w),
              child: Text(
                "请输入场地详细信息和图文介绍",
                style: TextStyle(fontSize: 15.w, color: aFF333333),
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 15.w, right: 15.w, top: 20.w),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: aFFF1F1F1, width: 0.5),
                  borderRadius: BorderRadius.all(15.rdus)),
              child: Column(
                children: <Widget>[
                  quillprefix.QuillEditor(
                    minHeight: 750.w,
                    scrollable: false,
                    maxContentWidth: double.infinity,
                    controller: _controller!,
                    scrollController: ScrollController(),
                    focusNode: _focusNode,
                    autoFocus: false,
                    readOnly: false,
                    placeholder:
                        '办理执照说明、租金要求、付款方式、转让费、装修情况、水电费用、周边环境、交通情况、是否一手房东、证件手续是否齐全、有无其他纠纷、看房时间、联系方式等',
                    enableSelectionToolbar: true,
                    expands: false,
                    padding: EdgeInsets.all(12.w),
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
                    child:
                        getQuillToolbar(_controller!, _focusNode.requestFocus),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 24.w, right: 24.w, top: 37.w),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: 15.w),
                      child: Button(
                          onPressed: () {
                            ToolPlaceDetail detail = ToolPlaceDetail(
                              id: "",
                              userId: "",
                              section: "",
                              placeType: "",
                              acreage: "",
                              province: "",
                              city: "",
                              area: "",
                              title: sendInformationModel.value.title ?? "",
                              content: jsonEncode(
                                  _controller?.document.toDelta().toJson()),
                              view: 0,
                              likes: 0,
                              collect: 0,
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                              username: globalUserData!.username,
                              avatar: globalUserData!.avatar,
                              isMember: globalUserData!.isMember,
                              code: globalUserData!.code,
                              companyName: "",
                              zhiwei: "",
                              isCollect: false,
                              isLike: false,
                              isView: false,
                            );
                            pushWidget(OpportunityToolSiteInformationDetailPage(
                              id: globalUserData!.id,
                              detail: detail,
                              showButton: false,
                            ));
                          },
                          padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
                          border: Border.all(
                              color: "#FF36C9C2".toColor, width: 0.5.w),
                          child: Text(
                            "预 览",
                            style: TextStyle(
                                color: "#FF36C9C2".toColor, fontSize: 15.sp),
                          )),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 5.w, right: 5.w),
                      child: Button(
                          onPressed: () {
                            toolPlaceCreate();
                          },
                          padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: [0.0, 1.0],
                            colors: ["#FF37CCC5".toColor, "#FF2EAFAA".toColor],
                          ),
                          child: Text(
                            "发 布",
                            style:
                                TextStyle(color: Colors.white, fontSize: 15.sp),
                          )),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 15.w),
                      child: Button(
                        onPressed: () {
                          pushWidget(OpportunityToolPastInformationPage(
                            userId: globalUserData!.id,
                          ));
                        },
                        padding: EdgeInsets.only(top: 10.w, bottom: 10.w),
                        border: Border.all(
                            color: "#FF36C9C2".toColor, width: 0.5.w),
                        child: Text(
                          "往期信息",
                          style: TextStyle(
                              color: "#FF36C9C2".toColor, fontSize: 15.sp),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(8.w.rdus),
                border: Border.all(color: "#FF36C9C2".toColor, width: 0.5.w),
              ),
              margin: EdgeInsets.only(
                  left: 26.w, right: 26.w, top: 35.w, bottom: 114.w),
              padding: EdgeInsets.only(
                  left: 14.w, right: 14.w, top: 25.w, bottom: 48.w),
              child: Column(
                children: <Widget>[
                  Text(
                    "免责声明",
                    style: TextStyle(
                        color: aFF333333,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600),
                  ),
                  Container(
                    child: Text(
                      "1、会商脉仅是一款类似微信的社交工具，致力于提升用户商业认知、避坑、促进学习交流与发展效率，不会对用户之间的任何交易纠纷与结果负责，对未实名认证用户发生交易时更要提高警惕与防范。\n\n2、塑造诚信的营商环境是每个中国商务人的责任，对欺诈用户坚持零容忍，除了封号拉黑外，也会考虑成立欺诈版块对全社会进行公告。",
                      style: TextStyle(
                        color: aFF666666,
                        fontSize: 10.sp,
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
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
