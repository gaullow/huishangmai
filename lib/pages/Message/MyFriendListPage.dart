import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'PhoneAddressBookPage.dart';

class MyFriendListPage extends StatefulWidget {
  const MyFriendListPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyFriendListPageState createState() {
    MyFriendListPageState state = MyFriendListPageState();
// state.isShowLoading = false;
    return state;
  }
}

class MyFriendListPageState extends BaseState<MyFriendListPage> {
  final RefreshController refreshController = RefreshController();
  late TextEditingController searchTextController = TextEditingController();

  List<CardVisitor> friendList = [];
  int current = 1;
  int pageSize = 20;
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();
  addFriendBlack(String friendId) async {
    var response = await NetWork.getWithTokenHttp(
        Api.friendBlack, {"friendId": friendId, "isBlack": true});
    if (response["code"] == 1) {
      showToast("拉入黑名单");
    }
  }

  deleteFriend(CardVisitor cardVisitor) async {
    var response = await NetWork.deleteWithTokenHttp(
        Api.friendDelete + "\\${cardVisitor.id}");
    if (response["code"] == 1) {
      showToast("删除好友成功");
      friendList.remove(cardVisitor);
    }
  }

  ///获取商友列表
  getFriendList([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      friendList.clear();
    }

    var response = await NetWork.getWithTokenHttp(Api.friendList, {
      "current": current,
      "pageSize": pageSize,
      "search": searchTextController.text
    });
    if (response["code"] == 1) {
      CardVisitorResponse res = CardVisitorResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        friendList.addAll(res.data);
        current++;
        refreshController.loadComplete();
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    }
    dismissLoading();
  }

  @override
  void initData() {
    getFriendList();
  }

  Widget initView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0.5.w,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                popWidget();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        title: Text(
          "通讯录",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: SmartRefresher(
        controller: refreshController,
        header: WaterDropMaterialHeader(
          distance: 60.w,
        ),
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: () {
          getFriendList(true);
        },
        onLoading: () {
          getFriendList();
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.only(top: 8.w, bottom: 9.w),
                alignment: Alignment.center,
                // height: 28.w,
                color: Colors.white,
                padding: EdgeInsets.only(left: 12.w, right: 12.w),
                child: TextField(
                    // padding: EdgeInsets.all(4.w),
                    // cursorHeight: 12.w,
                    controller: searchTextController,
                    textInputAction: TextInputAction.search,
                    keyboardType: TextInputType.text,
                    style: TextStyle(
                      // color: ThemeCfg.textBlack,
                      // textBaseline: TextBaseline.alphabetic,
                      fontSize: 12.sp,
                    ),
                    autocorrect: false,
                    enableSuggestions: false,
                    // inputFormatters: <TextInputFormatter>[
                    //   LengthLimitingTextInputFormatter(1200) //限制长度
                    // ],
                    decoration: InputDecoration(
                        fillColor: aFFF7F6FB, // 设置输入框背景色为灰色
                        filled: true,
                        isCollapsed: true,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.all(3.rdus),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.all(3.rdus),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.all(3.rdus),
                        ),
                        contentPadding: EdgeInsets.only(
                            top: 10.w, left: 16.w, bottom: 10.w, right: 16.w),
                        hintText: "请输入搜索词",
                        hintStyle: TextStyle(color: aFF666666, fontSize: 12.sp),
                        prefixIconConstraints:
                            BoxConstraints(maxWidth: 30.w, maxHeight: 14.w),
                        prefixIcon: Container(
                          margin: EdgeInsets.only(left: 8.w, right: 4.w),
                          child: Image.asset("search.png".imgAssts,
                              width: 14.w, height: 14.w),
                        ),
                        suffixIcon: Container(
                          margin: EdgeInsets.only(right: 14.w),
                          child: Button(
                            child: Text(
                              "搜索",
                              style: TextStyle(
                                  color: aFFBC947B,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        suffixIconConstraints:
                            BoxConstraints(maxWidth: 60.w, maxHeight: 32.w)),
                    onSubmitted: (text) {
                      getFriendList(true);
                    }),
              ),
            ),
            if (globa_isShow)  SliverToBoxAdapter(
              child: Button(
                onPressed: () {
                  pushWidget(PhoneAddressBookPage());
                },
                child: Container(
                  padding: EdgeInsets.only(bottom: 10.w),
                  decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: aFFBFBFBF, width: 0.5.w))),
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 12.w),
                        child: Image.asset("tianjiatongxunlu.png".imgAssts,
                            width: 50.w, height: 50.w),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 10.w),
                        child: Text(
                          "添加通讯录好友",
                          style: TextStyle(
                              color: aFF333333,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            getFriendListWidget()
          ],
        ),
      ),
    );
  }

  getFriendListWidget() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) {
          CardVisitor friend = friendList[index];
          return getApplyMeItemBuilder(friend, index);
        },
        childCount: friendList.length,
      ),
    );
  }

  ///申请加入我管理群的人
  getApplyMeItemBuilder(CardVisitor cardVisitor, int index) {
    return Button(
      onLongPressed: () {
        Get.bottomSheet(
            Container(
              child: Wrap(
                children: <Widget>[
                  ListTile(
                    // leading: const Icon(Icons.panorama),
                    title: Text(
                      '拉黑',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    onTap: () async {
                      popWidget();
                      addFriendBlack(cardVisitor.id);
                    },
                  ),
                  ListTile(
                    // leading: const Icon(Icons.camera_alt),
                    title: Text(
                      '投诉',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    onTap: () async {
                      popWidget();
                    },
                  ),
                  ListTile(
                    // leading: const Icon(Icons.delete),
                    title: Text(
                      '删除好友',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    onTap: () async {
                      popWidget();
                      deleteFriend(cardVisitor);
                    },
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.white);
      },
      onPressed: () async {
        final conversationID = "c2c_${cardVisitor.code}";
        final res = await _sdkInstance
            .getConversationManager()
            .getConversation(conversationID: conversationID);
        if (res.code == 0) {
          final conversation = V2TimConversation(
              type: 1,
              faceUrl: cardVisitor.avatar.imgURL,
              showName: cardVisitor.username,
              userID: cardVisitor.code,
              conversationID: conversationID);

          pushWidget(
            TIMUIKitChat(
                customStickerPanel: renderCustomStickerPanel,
                conversation: conversation,
                onTapAvatar: (String userID) {
                  pushWidget(VisitingCardPage(
                    code: userID,
                  ));
                },
                config: chatConfig),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
        // decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.vertical(
        //         top: index == 0 ? 13.rdus : Radius.zero,
        //         bottom: index == businessOrgWaitList.length - 1
        //             ? 13.rdus
        //             : Radius.zero)),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Container(
                  color: Colors.white,
                  child: ClipOval(
                    child: UserAvatarWidget(
                      avatar: cardVisitor.avatar,
                      userId: cardVisitor.id,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      left: 12.w,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              child: Text(
                                cardVisitor.username,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.only(left: 4.w, top: 2.w),
                                child: Text(
                                  "/${cardVisitor.zhiwei}",
                                  style: TextStyle(
                                      color: aFF666666, fontSize: 11.sp),
                                ),
                              ),
                            ),
                            Container(
                              margin: EdgeInsets.only(
                                right: 10.w,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    margin: EdgeInsets.only(
                                      right: 4.w,
                                    ),
                                    child: ImageIcon(
                                      "renzheng.png".asstsImg,
                                      size: 12.w,
                                      color: cardVisitor.isMember
                                          ? aFFBB937A
                                          : Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    cardVisitor.isMember ? "已认证" : "未认证",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: cardVisitor.isMember
                                            ? aFFBB937A
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.only(bottom: 2.w),
                          margin: EdgeInsets.only(top: 4.w, bottom: 10.w),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  cardVisitor.companyName,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFFADADAD,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
            index == friendList.length - 1
                ? Container(
                    margin: EdgeInsets.only(top: 16.w),
                  )
                : Container(
                    margin: EdgeInsets.only(top: 16.w),
                    color: aFFF7F7F7,
                    height: 1.w,
                    width: double.infinity,
                  )
          ],
        ),
      ),
    );
  }
}
