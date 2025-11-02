import 'dart:async';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgInviteResponse.dart';
import 'package:hsm/model/CommenEnumTypes.dart';
import 'package:hsm/model/GetXInitModel.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 邀请入群
class InviteOrgPage extends StatefulWidget {
  const InviteOrgPage({Key? key}) : super(key: key);
  @override
  InviteOrgPageState createState() {
    InviteOrgPageState state = InviteOrgPageState();
    return state;
  }
}

class InviteOrgPageState extends BaseState<InviteOrgPage> {
  final RefreshController refreshController = RefreshController();
  List<InviteOrgWait> InviteOrgWaitList = [];
  int current = 1;
  int pageSize = 20;
  GetXMyResourcesController getXMyResourcesController = Get.find();
  GetXInitController getXInitController = Get.find();
  late TextEditingController textController = TextEditingController();

  ///获取邀请列表
  getInviteOrgWaitData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      InviteOrgWaitList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.orgInviteWait, {
      "current": current,
      "pageSize": pageSize,
      "search": getXMyResourcesController.search.value
    });
    if (response["code"] == 1) {
      InviteOrgWaitResponse res = InviteOrgWaitResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        InviteOrgWaitList.addAll(res.data);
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
    ever(getXMyResourcesController.search,
        (callback) => getInviteOrgWaitData(true));
    getInviteOrgWaitData(true);
    Timer(const Duration(seconds: 2), () {
      getXInitController.approveInviteOrgWait.value = 0;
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
        getInviteOrgWaitData(true);
      },
      onLoading: () {
        getInviteOrgWaitData();
      },
      child: ListView.separated(
        itemCount: InviteOrgWaitList.length,
        itemBuilder: (BuildContext context, int index) {
          InviteOrgWait org = InviteOrgWaitList[index];
          if (org.approveUserId == globalUserData?.id) {
            return myInviteJoinBuilder(org, index);
          }

          return inviteMeJoinBuilder(org, index);
        },
        separatorBuilder: (BuildContext context, int index) {
          return Container();
        },
      ),
    );
  }

  ///邀请我加入的群
  inviteMeJoinBuilder(InviteOrgWait org, int index) {
    return Container(
      padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Button(
                onPressed: () {
                  pushWidget(OrgDetailPage(
                    orgId: org.id,
                  ));
                },
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: <Widget>[
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: org.logo.imgURL,
                          fit: BoxFit.cover,
                          width: 50.w,
                          height: 50.w,
                          // placeholder: (context, url) => const Center(
                          //   child: CircularProgressIndicator(),
                          // ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 4.w),
                        child: Text(
                          org.city,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                              color: aFF333333,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: 12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Container(
                            child: Text(
                              org.orgName,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                  color: aFF333333,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          Button(
                            onPressed: () async {
                              var response = await NetWork.postWithTokenHttp(
                                  Api.orgInviteAudit, {
                                "orgId": org.id,
                                "status": "audit",
                              });
                              if (response["code"] == 1) {
                                showToast("已经同意");
                                InviteOrgWaitList.remove(org);
                                setState(() {});
                              }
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
                                "同意",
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
                        margin: EdgeInsets.only(top: 8.w, bottom: 9.w),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 2.w),
                              alignment: Alignment.center,
                              width: 26.w,
                              decoration: BoxDecoration(
                                color: org.orgKind == OrgKindType.official
                                    ? aFFBB937A
                                    : Colors.white,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(1)),
                                border:
                                    Border.all(color: aFFBB937A, width: 0.5),
                              ),
                              child: Text(
                                org.orgKind.value,
                                maxLines: 1,
                                style: TextStyle(
                                  color: org.orgKind == OrgKindType.official
                                      ? Colors.white
                                      : aFFBB937A,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                org.keyword,
                                maxLines: 1,
                                style: TextStyle(
                                  color: aFFADADAD,
                                  fontSize: 12.sp,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            Container(
                              child: Button(
                                onPressed: () {
                                  textController.text = "";
                                  Get.defaultDialog(
                                    title: "请填写拒绝原因",
                                    textConfirm: "确定",
                                    textCancel: "取消",
                                    onConfirm: () async {
                                      popWidget();
                                      var response =
                                          await NetWork.postWithTokenHttp(
                                              Api.orgInviteAudit, {
                                        "orgId": org.id,
                                        "status": "reject",
                                        "remark": textController.text,
                                      });
                                      if (response["code"] == 1) {
                                        showToast("已经拒绝");
                                        InviteOrgWaitList.remove(org);
                                        setState(() {});
                                      }
                                    },
                                    content: TextField(
                                        controller: textController,
                                        textInputAction: TextInputAction.search,
                                        keyboardType: TextInputType.text,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                        ),
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        decoration: InputDecoration(
                                          fillColor: aFFF7F6FB, // 设置输入框背景色为灰色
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
                                    "拒绝",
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: "入会费：",
                              style: TextStyle(
                                  fontSize: 11.sp, fontWeight: FontWeight.w600),
                              children: [
                                TextSpan(
                                    text: org.fee == 0
                                        ? "免 费"
                                        : "${org.fee.toStringAsFixed(0)}元 起",
                                    style: const TextStyle(color: aFFBB937A))
                              ],
                            ),
                          ),
                          Text(
                            "成员数：${org.member}人",
                            style: TextStyle(
                                fontSize: 11.sp,
                                color: aFF666666,
                                fontWeight: FontWeight.w600),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
          index == InviteOrgWaitList.length - 1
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
    );
  }

  ///我邀请的
  myInviteJoinBuilder(InviteOrgWait org, int index) {
    return Container(
      padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
      // decoration: BoxDecoration(
      //     color: Colors.white,
      //     borderRadius: BorderRadius.vertical(
      //         top: index == 0 ? 13.rdus : Radius.zero,
      //         bottom: index == InviteOrgWaitList.length - 1
      //             ? 13.rdus
      //             : Radius.zero)),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Button(
                onPressed: () {
                  pushWidget(VisitingCardPage(
                    userId: org.approveUserId,
                  ));
                },
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: <Widget>[
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: org.inviteAvatar.imgURL,
                          fit: BoxFit.cover,
                          width: 50.w,
                          height: 50.w,
                          // placeholder: (context, url) => const Center(
                          //   child: CircularProgressIndicator(),
                          // ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 4.w),
                        child: Text(
                          org.city,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                              color: aFF333333,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: 12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            child: Text(
                              org.inviteUsername,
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
                                "/" + org.inviteZhiwei,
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
                                  child: Image.asset("renzheng.png".imgAssts,
                                      color: org.isMember
                                          ? aFFBB937A
                                          : Colors.grey,
                                      width: 12.w,
                                      height: 12.w),
                                ),
                                Text(
                                  org.isMember ? "已认证" : "未认证",
                                  style: TextStyle(
                                      fontSize: 11.sp,
                                      color: org.isMember
                                          ? aFFBB937A
                                          : Colors.grey,
                                      fontWeight: FontWeight.w600),
                                )
                              ],
                            ),
                          ),
                          Button(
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
                                org.inviteStatus.value,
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
                        margin: EdgeInsets.only(top: 8.w, bottom: 10.w),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                org.inviteCompanyName,
                                maxLines: 1,
                                style: TextStyle(
                                  color: aFFADADAD,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                            Container(
                              child: Button(
                                onPressed: () {
                                  _onDelete(org);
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
                                    "删除",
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
                            "邀请加入",
                            style: TextStyle(color: aFF666666, fontSize: 10.sp),
                          ),
                          Expanded(
                            child: Container(
                              margin: EdgeInsets.only(left: 6.w),
                              child: Text(
                                org.orgName,
                                overflow: TextOverflow.ellipsis,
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
          index == InviteOrgWaitList.length - 1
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
    );
  }

  Future<void> _deleteItem(InviteOrgWait item) async {
    var response =
        await NetWork.deleteWithTokenHttp("${Api.orgInviteDelete}/${item.id}");
    if (response["code"] == 1) {
      showToast("删除成功");
      InviteOrgWaitList.remove(item);
      setState(() {});
    }
  }

  Future<void> _onDelete(InviteOrgWait item) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定删除邀请吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () {
                Navigator.of(context).pop(true);
                _deleteItem(item);
              },
            ),
          ],
        );
      },
    );
  }
}
