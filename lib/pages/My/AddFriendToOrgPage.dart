import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class AddFriendToOrgPage extends StatefulWidget {
  const AddFriendToOrgPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  AddFriendToOrgPageState createState() {
    AddFriendToOrgPageState state = AddFriendToOrgPageState();
// state.isShowLoading = false;
    return state;
  }
}

class AddFriendToOrgPageState extends BaseState<AddFriendToOrgPage> {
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
          "选择好友",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
          ),
        ),
        actions: [
          Button(
            onPressed: () {
              popWidget(
                  obj: friendList
                      .where((element) => element.didSelect.value)
                      .toList());
            },
            child: Container(
              margin: EdgeInsets.only(right: 12.w),
              child: Text(
                "确定",
                style: TextStyle(
                    color: aFFBB937A,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600),
              ),
            ),
          )
        ],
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
      onPressed: () async {
        cardVisitor.didSelect.value = !cardVisitor.didSelect.value;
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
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
                                margin: EdgeInsets.only(right: 10.w, top: 3.w),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin:
                                          EdgeInsets.only(left: 4.w, top: 2.w),
                                      child: Text(
                                        "/${cardVisitor.zhiwei}",
                                        style: TextStyle(
                                            color: aFF666666, fontSize: 11.sp),
                                      ),
                                    ),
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
                            ),
                            Container(
                              child: Obx(
                                () => Checkbox(
                                  value: cardVisitor.didSelect.value,
                                  onChanged: (value) {
                                    cardVisitor.didSelect.value = value!;
                                  },
                                ),
                              ),
                            )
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
