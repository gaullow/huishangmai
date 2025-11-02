import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/pages/Message/SearchUserPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'MyFriendListPage.dart';
import 'package:badges/badges.dart' as badges;

class MsssagePage extends StatefulWidget {
  const MsssagePage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MsssagePageState createState() {
    MsssagePageState state = MsssagePageState();
    state.isShowLoading = false;
    return state;
  }
}

class MsssagePageState extends BaseState<MsssagePage> {
  GetXImMsgController getXImMsgController = Get.find();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();

  @override
  void initData() async {
    //获取会话列表
    // V2TimValueCallback<V2TimConversationResult> getConversationListRes =
    //     await TencentImSDKPlugin.v2TIMManager
    //         .getConversationManager()
    //         .getConversationList(
    //             count: 100, //分页拉取的个数，一次分页拉取不宜太多，会影响拉取的速度，建议每次拉取 100 个会话
    //             nextSeq: "0" //分页拉取的游标，第一次默认取传 0，后续分页拉传上一次分页拉取成功回调里的 nextSeq
    //             );
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0.5,
        leadingWidth: 72.w,
        leading: Button(
          onPressed: () {
            pushWidget(MyFriendListPage());
          },
          padding: EdgeInsets.only(left: 8.w),
          child: Row(
            children: [
              Image.asset(
                "msgShangyou.png".imgAssts,
                width: 27.w,
                height: 27.w,
              ),
              Container(
                margin: EdgeInsets.only(left: 4.w),
                child: Text(
                  "商友",
                  style: TextStyle(color: aFF333333, fontSize: 15.sp),
                ),
              )
            ],
          ),
        ),
        actions: [
          Container(
            child: Button(
              onPressed: () {
                pushWidget(TIMUIKitSearch(
                  onTapConversation: onTapConversation,
                  onEnterSearchInConversation: onEnterSearchInConversation,
                ));
              },
              child: Image.asset(
                "xiaoxisousuo.png".imgAssts,
                width: 17.w,
                height: 17.w,
              ),
            ),
          ),
          Button(
            onPressed: () {
              pushWidget(SearchUserPage());
            },
            child: Container(
              margin: EdgeInsets.only(left: 32.w, right: 30.w),
              child: Button(
                child: Image.asset(
                  "xiaoxijia.png".imgAssts,
                  width: 17.w,
                  height: 17.w,
                ),
              ),
            ),
          )
        ],
        title: Text(
          "消息",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: Container(
          child: Column(
        children: <Widget>[
          Expanded(
            child: TIMUIKitConversation(
              isShowOnlineStatus: true,
              itembuilder: itembuilder,
              avatarTap: avatarTap,
              heardS: [
                Container(
                  decoration: BoxDecoration(
                    border:
                        Border(bottom: BorderSide(color: hexToColor("DBDBDB"))),
                  ),
                  padding: EdgeInsets.only(
                      left: 15.w, right: 15.w, top: 15.w, bottom: 15.w),
                  child: Obx(
                    () => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        getXImMsgController.systemMsgNew.value = false;
                        final conversationID = "c2c_system";
                        final res = await _sdkInstance
                            .getConversationManager()
                            .getConversation(conversationID: conversationID);
                        if (res.code == 0) {
                          final conversation = V2TimConversation(
                              type: 1,
                              showName: "系统消息",
                              userID: "system",
                              conversationID: conversationID);

                          pushWidget(
                            TIMUIKitChat(
                              textFieldBuilder: (context) => Container(),
                              customStickerPanel: renderCustomStickerPanel,
                              conversation: conversation,
                              onTapAvatar: (String userID) {
                                if (userID == "system" &&
                                    userID == "org" &&
                                    userID == "shop" &&
                                    userID == "custom") {}
                                pushWidget(
                                  VisitingCardPage(
                                    code: userID,
                                  ),
                                );
                              },
                              config: chatConfig,
                            ),
                          );
                        }
                      },
                      child: Row(
                        children: <Widget>[
                          Container(
                            margin: EdgeInsets.only(right: 10.w),
                            child: badges.Badge(
                              showBadge: getXImMsgController.systemMsgNew.value,
                              position: badges.BadgePosition.topEnd(
                                  top: -4.w, end: -4.w),
                              child: ClipRRect(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(5.w),
                                ),
                                child: Image.asset(
                                  "系统消息.png".imgAssts,
                                  width: 45.w,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  child: Text(
                                    "系统消息",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        color: aFF333333,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(top: 8.w),
                                  child: Text(
                                    getXImMsgController.systemMsg.value.length >
                                            0
                                        ? getXImMsgController.systemMsg.value
                                        : "组织、社群、广告等审核的系统通知",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 12.sp, color: aFFA6A6A6),
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border:
                        Border(bottom: BorderSide(color: hexToColor("DBDBDB"))),
                  ),
                  padding: EdgeInsets.only(
                      left: 15.w, right: 15.w, top: 15.w, bottom: 15.w),
                  child: Obx(
                    () => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        getXImMsgController.orgMsgNew.value = false;
                        final conversationID = "c2c_org";
                        final res = await _sdkInstance
                            .getConversationManager()
                            .getConversation(conversationID: conversationID);
                        if (res.code == 0) {
                          final conversation = V2TimConversation(
                              type: 1,
                              showName: "社群通知",
                              userID: "org",
                              conversationID: conversationID);

                          pushWidget(
                            TIMUIKitChat(
                              textFieldBuilder: (context) => Container(),
                              customStickerPanel: renderCustomStickerPanel,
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
                      child: Row(
                        children: <Widget>[
                          Container(
                            margin: EdgeInsets.only(right: 10.w),
                            child: badges.Badge(
                              showBadge: getXImMsgController.orgMsgNew.value,
                              position: badges.BadgePosition.topEnd(
                                  top: -4.w, end: -4.w),
                              child: ClipRRect(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(5.w),
                                ),
                                child: Image.asset(
                                  "社群通知.png".imgAssts,
                                  width: 45.w,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  child: Text(
                                    "社群通知",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        color: aFF333333,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(top: 8.w),
                                  child: Text(
                                    getXImMsgController.orgMsg.value.length > 0
                                        ? getXImMsgController.orgMsg.value
                                        : "只能接收和查看自己所在社群发布的通知",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 12.sp, color: aFFA6A6A6),
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                if (globa_isShow)
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: hexToColor("DBDBDB"))),
                    ),
                    padding: EdgeInsets.only(
                        left: 15.w, right: 15.w, top: 15.w, bottom: 15.w),
                    child: Obx(
                      () => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () async {
                          showToast("商城正在开发中");
                          return;
                          // getXImMsgController.productMsgNew.value = false;
                          // final conversationID = "c2c_shop";
                          // final res = await _sdkInstance
                          //     .getConversationManager()
                          //     .getConversation(conversationID: conversationID);
                          // if (res.code == 0) {
                          //   final conversation = V2TimConversation(
                          //       type: 1,
                          //       showName: "好物推荐",
                          //       userID: "shop",
                          //       conversationID: conversationID);

                          //   pushWidget(
                          //     TIMUIKitChat(
                          //       textFieldBuilder: (context) => Container(),
                          //       customStickerPanel: renderCustomStickerPanel,
                          //       conversation: conversation,
                          //       onTapAvatar: (String userID) {
                          //         pushWidget(VisitingCardPage(
                          //           code: userID,
                          //         ));
                          //       },
                          //       config: chatConfig,
                          //     ),
                          //   );
                          // }
                        },
                        child: Row(
                          children: <Widget>[
                            Container(
                              margin: EdgeInsets.only(right: 10.w),
                              child: badges.Badge(
                                showBadge:
                                    getXImMsgController.productMsgNew.value,
                                position: badges.BadgePosition.topEnd(
                                    top: -4.w, end: -4.w),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(5.w),
                                  ),
                                  child: Image.asset(
                                    "好物推荐.png".imgAssts,
                                    width: 45.w,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    child: Text(
                                      "好物推荐",
                                      style: TextStyle(
                                          fontSize: 16.sp,
                                          color: aFF333333,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(top: 8.w),
                                    child: Text(
                                      getXImMsgController
                                                  .productMsg.value.length >
                                              0
                                          ? getXImMsgController.productMsg.value
                                          : "优质低价有品质保障的产品信息",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 12.sp, color: aFFA6A6A6),
                                    ),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              emptyBuilder: () {
                return Container(
                  padding: const EdgeInsets.only(top: 100),
                  child: Center(
                    child: Text("暂无会话"),
                  ),
                );
              },
              onTapItem: (value) {
                pushWidget(
                  TIMUIKitChat(
                    customStickerPanel: renderCustomStickerPanel,
                    conversation: value,
                    onTapAvatar: (String userID) {
                      print(userID);
                      pushWidget(VisitingCardPage(
                        code: userID,
                      ));
                    }, // Callback for the clicking of the message sender profile photo. This callback can be used with `TIMUIKitProfile`.
                    config: chatConfig,
                  ),
                );
              },
            ),
          )
        ],
      )),
    );
  }

  onTapConversation(V2TimConversation? selectedConv,
      [V2TimMessage? toMessage]) {
    pushWidget(
      TIMUIKitChat(
          customStickerPanel: renderCustomStickerPanel,
          conversation: selectedConv!,
          onTapAvatar: (String userID) {
            pushWidget(VisitingCardPage(
              code: userID,
            ));
          },
          initFindingMsg: toMessage,
          config: chatConfig),
    );
  }

  Widget? itembuilder(V2TimConversation conversationItem,
      [V2TimUserStatus? onlineStatus]) {
    if (conversationItem.userID == "system") {
      // getXImMsgController.systemMsg.value =
      //     conversationItem.lastMessage!.textElem!.text!;
      // getXImMsgController.systemMsgNew.value =
      //     !conversationItem.lastMessage!.isRead!;
      return SizedBox();
    }
    if (conversationItem.userID == "org") {
      // getXImMsgController.orgMsg.value =
      //     conversationItem.lastMessage!.textElem!.text!;
      // getXImMsgController.orgMsgNew.value =
      //     !conversationItem.lastMessage!.isRead!;
      return SizedBox();
    }
    if (conversationItem.userID == "shop") {
      // getXImMsgController.productMsg.value =
      //     conversationItem.lastMessage!.textElem!.text!;
      // getXImMsgController.productMsgNew.value =
      //     !conversationItem.lastMessage!.isRead!;
      return SizedBox();
    }
    if (conversationItem.userID == "administrator") {
      return SizedBox();
    }
    if (conversationItem.userID == "administer") {
      return SizedBox();
    }
    return null;
  }

  onEnterSearchInConversation(
      V2TimConversation conversation, String initKeyword) {
    pushWidget(TIMUIKitSearchMsgDetail(
      isAutoFocus: false,
      currentConversation: conversation,
      onTapConversation: onTapConversation,
      keyword: initKeyword,
    ));
  }

  void avatarTap(V2TimConversation conversationItem) {
    pushWidget(VisitingCardPage(
      code: conversationItem.userID,
    ));
  }
}
