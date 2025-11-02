import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/ToolPlaceDetailResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import 'OpportunityToolPastInformationPage.dart';

class OpportunityToolSiteInformationDetailPage extends StatefulWidget {
  final String id;
  final bool showButton;
  final ToolPlaceDetail? detail;
  const OpportunityToolSiteInformationDetailPage(
      {Key? key, required this.id, this.showButton = true, this.detail})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolSiteInformationDetailPageState createState() {
    OpportunityToolSiteInformationDetailPageState state =
        OpportunityToolSiteInformationDetailPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolSiteInformationDetailPageState
    extends BaseState<OpportunityToolSiteInformationDetailPage> {
  late ToolPlaceDetail detail;
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();

  toolPlaceDetail() async {
    var response =
        await NetWork.getWithTokenHttp(Api.toolPlaceDetail + "\\${widget.id}");
    if (response["code"] == 1) {
      ToolPlaceDetailResponse res = ToolPlaceDetailResponse.fromMap(response);
      detail = res.data;
    }
    dismissLoading();
  }

  @override
  void initData() {
    if (widget.detail != null) {
      detail = widget.detail!;
      dismissLoading();
    } else {
      toolPlaceDetail();
    }
  }

  Widget initView(BuildContext context) {
    return Scaffold(
        backgroundColor: "#FFD9F0EA".toColor,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: widget.showButton
            ? Container(
                child: Button(
                  onPressed: () async {
                    pushWidget(OpportunityToolPastInformationPage(
                      userId: detail.userId,
                    ));
                  },
                  child: Container(
                      child: Image.asset(
                    "wangqixinxi.png".imgAssts,
                    width: 127.w,
                  )),
                ),
              )
            : null,
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: "#FFD9F0EA".toColor,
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
            "信息内容",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: Column(
          children: <Widget>[
            Container(
              margin: EdgeInsets.only(
                left: 12.w,
                right: 12.w,
              ),
              padding: EdgeInsets.only(
                  left: 13.w, top: 21.w, bottom: 30.w, right: 14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(10.w.rdus),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(
                      right: 10.w,
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          child: ClipOval(
                            child: UserAvatarWidget(
                              size: Size(52.w, 52.w),
                              avatar: detail.avatar.imgURL,
                              userId: detail.userId,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                      child: Container(
                    margin: EdgeInsets.only(top: 6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              margin: EdgeInsets.only(right: 4.w),
                              child: Text(detail.username,
                                  style: TextStyle(
                                      fontSize: 15.sp, color: aFF333333)),
                            ),
                            Container(
                              child: Text(detail.zhiwei,
                                  style: TextStyle(
                                      fontSize: 12.sp, color: aFF999999)),
                            ),
                            Container(
                              margin: EdgeInsets.only(right: 4.w, left: 4.w),
                              child: ImageIcon(
                                "renzheng.png".asstsImg,
                                size: 10.w,
                                color: detail.isMember
                                    ? "#FF36C9C2".toColor
                                    : Colors.grey,
                              ),
                            ),
                            Text(
                              detail.isMember ? "已认证" : "未认证",
                              style: TextStyle(
                                  fontSize: 11.sp,
                                  color: detail.isMember
                                      ? "#FF36C9C2".toColor
                                      : Colors.grey,
                                  fontWeight: FontWeight.w600),
                            ),
                            Expanded(child: SizedBox()),
                            Container(
                              child: Button(
                                onPressed: () async {
                                  final conversationID = "c2c_${detail.code}";
                                  final res = await _sdkInstance
                                      .getConversationManager()
                                      .getConversation(
                                          conversationID: conversationID);
                                  if (res.code == 0) {
                                    final conversation = V2TimConversation(
                                        type: 1,
                                        showName: detail.username,
                                        userID: detail.code,
                                        conversationID: conversationID);

                                    pushWidget(
                                      TIMUIKitChat(
                                        customStickerPanel:
                                            renderCustomStickerPanel,
                                        conversation: conversation,
                                        onTapAvatar: (String userID) {
                                          pushWidget(VisitingCardPage(
                                            code: userID,
                                          ));
                                        },
                                        config: chatConfig,
                                      ),
                                    );
                                  }
                                },
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(16)),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: [0.0, 1.0],
                                  colors: [
                                    "#FF37CCC5".toColor,
                                    "#FF2EAFAA".toColor
                                  ],
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: EdgeInsets.only(bottom: 2.w),
                                  width: 54.w,
                                  height: 22.w,
                                  child: Text(
                                    "咨 询",
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                        Container(
                          margin: EdgeInsets.only(
                            top: 11.w,
                          ),
                          child: Text(detail.companyName,
                              style:
                                  TextStyle(fontSize: 13.sp, color: aFF333333)),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.only(
                    left: 12.w, right: 12.w, top: 16.w, bottom: 16.w),
                padding: EdgeInsets.only(
                    left: 14.w, top: 20.w, bottom: 12.w, right: 14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(10.w.rdus),
                ),
                child: getContent(),
              ),
            )
          ],
        ));
  }

  getContent() {
    bool ishowImage = false;
    List<String> imagePaths = [];
    List contentList = [];
    try {
      var content = jsonDecode(detail.content);
      contentList.addAll(content);
    } catch (e) {}

    if (contentList.isNotEmpty) {
      final doc = quillprefix.Document.fromJson(contentList);

      return Container(
        color: Colors.white,
        constraints: BoxConstraints(maxHeight: 120.w),
        child: quillprefix.QuillEditor(
          controller: quillprefix.QuillController(
              document: doc,
              selection: const TextSelection.collapsed(offset: 0)),
          scrollController: ScrollController(),
          scrollPhysics: NeverScrollableScrollPhysics(),
          scrollable: true,
          autoFocus: false,
          readOnly: true,
          expands: false,
          enableInteractiveSelection: false,
          enableSelectionToolbar: false,
          padding: EdgeInsets.zero,
          focusNode: FocusNode(),
          embedBuilders: [
            ...FlutterQuillEmbeds.builders(),
          ],
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        child: Text(
          detail.content,
          style: TextStyle(color: aFF666666, fontSize: 14.sp),
        ),
      );
    }
  }
}
