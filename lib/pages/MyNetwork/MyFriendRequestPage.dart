import 'dart:async';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/FriendWaitResponse.dart';
import 'package:hsm/model/GetXInitModel.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MyFriendRequestPage extends StatefulWidget {
  const MyFriendRequestPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyFriendRequestPageState createState() {
    MyFriendRequestPageState state = MyFriendRequestPageState();
// state.isShowLoading = false;
    return state;
  }
}

class MyFriendRequestPageState extends BaseState<MyFriendRequestPage> {
  final RefreshController refreshController = RefreshController();
  late TextEditingController textController = TextEditingController();
  GetXMyNetWorkController getXMyNetWorkController = Get.find();
  GetXInitController getXInitController = Get.find();
  List<FriendWait> friendWaitList = [];
  int current = 1;
  int pageSize = 20;

  ///获取申请加入群列表
  getBusinessOrgMyjoin([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      friendWaitList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.friendWait, {
      "current": current,
      "pageSize": pageSize,
      "search": getXMyNetWorkController.search.value
    });
    if (response["code"] == 1) {
      FriendWaitResponse res = FriendWaitResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        friendWaitList.addAll(res.data);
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

  setFriendAudit(FriendWait friendWait, bool status,
      [String remark = ""]) async {
    var response = await NetWork.postWithTokenHttp(Api.friendAudit, {
      "userId": friendWait.approveUserId,
      "status": status ? "audit" : "reject"
    });
    if (response["code"] == 1) {
      friendWaitList.remove(friendWait);
      setState(() {});
    }
  }

  @override
  void initData() {
    ever(getXMyNetWorkController.search,
        (callback) => getBusinessOrgMyjoin(true));
    getBusinessOrgMyjoin(true);
    Timer(const Duration(seconds: 2), () {
      getXInitController.approveFriendWait.value = 0;
    });
  }

  Widget initView(BuildContext context) {
    return SmartRefresher(
      controller: refreshController,
      header: WaterDropMaterialHeader(
        distance: 60.w,
      ),
      enablePullUp: true,
      onRefresh: () {
        getBusinessOrgMyjoin(true);
      },
      onLoading: () {
        getBusinessOrgMyjoin();
      },
      child: ListView.separated(
        itemCount: friendWaitList.length,
        separatorBuilder: (BuildContext context, int index) {
          return Container();
        },
        itemBuilder: (BuildContext context, int index) {
          FriendWait org = friendWaitList[index];
          return getApplyMeItemBuilder(org, index);
        },
      ),
    );
  }

  ///申请加我为好友
  getApplyMeItemBuilder(FriendWait friendWait, int index) {
    return Button(
      onPressed: () {
        pushWidget(VisitingCardPage(
          userId: friendWait.showId,
        ));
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
                  margin: EdgeInsets.only(top: 6.w),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: friendWait.showAvatar.imgURL,
                      fit: BoxFit.cover,
                      width: 44.w,
                      height: 44.w,
                      // placeholder: (context, url) => const Center(
                      //   child: CircularProgressIndicator(),
                      // ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(left: 8.w, top: 8.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              child: Text(
                                friendWait.showUsername,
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
                                  "/${friendWait.showZhiwei}",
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
                                      color: friendWait.showIsMember
                                          ? aFFBB937A
                                          : Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    friendWait.showIsMember ? "已认证" : "未认证",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: friendWait.showIsMember
                                            ? aFFBB937A
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600),
                                  )
                                ],
                              ),
                            ),
                            Button(
                              onPressed:
                                  friendWait.approveUserId == globalUserData?.id
                                      ? null
                                      : () {
                                          Get.defaultDialog(
                                            confirmTextColor: Colors.white,
                                            title: "添加好友",
                                            middleText:
                                                "您确定同意添加${friendWait.approveUsername}为好友么？",
                                            textConfirm: "确定",
                                            textCancel: "取消",
                                            onConfirm: () {
                                              popWidget();
                                              setFriendAudit(
                                                friendWait,
                                                true,
                                              );
                                            },
                                          );
                                        },
                              borderRadius:
                                  BorderRadius.all(Radius.circular(4.w)),
                              gradient: const LinearGradient(
                                //渐变位置
                                begin: Alignment.topRight, //右上
                                end: Alignment.bottomLeft, //左下
                                stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                                //渐变颜色[始点颜色, 结束颜色]
                                colors: [aFFCDB4A0, aFFBB937A],
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                padding: EdgeInsets.only(bottom: 2.w),
                                width: 38.w,
                                height: 14.w,
                                child: Text(
                                  friendWait.approveUserId == globalUserData?.id
                                      ? "审核中"
                                      : "同意",
                                  maxLines: 1,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.sp,
                                      fontWeight: FontWeight.w600),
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
                                  friendWait.showCompanyName,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFFADADAD,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                              Container(
                                child: Button(
                                  onPressed: () async {
                                    if (friendWait.approveUserId !=
                                        globalUserData?.id) {
                                      textController.text = "";
                                      Get.defaultDialog(
                                        title: "请填写拒绝原因",
                                        textConfirm: "确定",
                                        textCancel: "取消",
                                        onConfirm: () {
                                          popWidget();
                                          setFriendAudit(friendWait, false,
                                              textController.text);
                                        },
                                        content: TextField(
                                            // padding: EdgeInsets.all(4.w),
                                            // cursorHeight: 12.w,
                                            controller: textController,
                                            textInputAction:
                                                TextInputAction.search,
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
                                              fillColor:
                                                  aFFF7F6FB, // 设置输入框背景色为灰色
                                              filled: true,
                                              isCollapsed: true,
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide.none,
                                                borderRadius:
                                                    BorderRadius.all(3.rdus),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide.none,
                                                borderRadius:
                                                    BorderRadius.all(3.rdus),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide.none,
                                                borderRadius:
                                                    BorderRadius.all(3.rdus),
                                              ),
                                              contentPadding: EdgeInsets.only(
                                                  top: 10.w,
                                                  left: 16.w,
                                                  bottom: 10.w,
                                                  right: 16.w),
                                              hintText: "请填写拒绝原因",
                                              hintStyle: TextStyle(
                                                  color: aFF666666,
                                                  fontSize: 12.sp),
                                            ),
                                            onSubmitted: (text) {}),
                                      );
                                    } else {
                                      var response =
                                          await NetWork.putWithTokenHttp(
                                              Api.apifriendCancel, {
                                        "id": friendWait.approveId,
                                      });
                                      if (response["code"] == 1) {
                                        showToast("取消成功");
                                        friendWaitList.remove(friendWait);
                                        setState(() {});
                                      }
                                    }
                                  },
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4.w)),
                                  border:
                                      Border.all(color: aFFBB937A, width: 1.w),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.only(bottom: 2.w),
                                    width: 38.w,
                                    height: 14.w,
                                    child: Text(
                                      friendWait.approveUserId !=
                                              globalUserData?.id
                                          ? "拒绝"
                                          : "取消",
                                      maxLines: 1,
                                      style: TextStyle(
                                          color: aFFBB937A,
                                          fontSize: 9.sp,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        Container(
                          child: Row(children: [
                            Text(
                              friendWait.approveUserId == globalUserData?.id
                                  ? "我申请对方为好友"
                                  : "对方申请我为好友",
                              style:
                                  TextStyle(color: aFF666666, fontSize: 10.sp),
                            ),
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.only(left: 36.w),
                                child: Text(
                                  friendWait.updatedAt.utcYmdhm,
                                  style: TextStyle(
                                      color: aFF666666, fontSize: 10.sp),
                                ),
                              ),
                            ),
                          ]),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
            index == friendWaitList.length - 1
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
