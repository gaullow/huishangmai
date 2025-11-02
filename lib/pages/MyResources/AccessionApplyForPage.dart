import 'dart:async';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgWaitResponse.dart';
import 'package:hsm/model/CommenEnumTypes.dart';
import 'package:hsm/model/GetXInitModel.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

///加入申请页面
class AccessionApplyForPage extends StatefulWidget {
  const AccessionApplyForPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  AccessionApplyForPageState createState() {
    AccessionApplyForPageState state = AccessionApplyForPageState();
// state.isShowLoading = false;
    return state;
  }
}

class AccessionApplyForPageState extends BaseState<AccessionApplyForPage> {
  final RefreshController refreshController = RefreshController();
  List<BusinessOrgWait> businessOrgWaitList = [];
  int current = 1;
  int pageSize = 20;
  GetXMyResourcesController getXMyResourcesController = Get.find();
  GetXInitController getXInitController = Get.find();
  late TextEditingController textController = TextEditingController();

  ///获取申请加入群列表
  getBusinessOrgWaitData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      businessOrgWaitList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.businessOrgWait, {
      "current": current,
      "pageSize": pageSize,
      "search": getXMyResourcesController.search.value
    });
    if (response["code"] == 1) {
      BusinessOrgWaitResponse res = BusinessOrgWaitResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        businessOrgWaitList.addAll(res.data);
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
        (callback) => getBusinessOrgWaitData(true));
    getBusinessOrgWaitData(true);
    Timer(const Duration(seconds: 2), () {
      getXInitController.approveOrgWait.value = 0;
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
        getBusinessOrgWaitData(true);
      },
      onLoading: () {
        getBusinessOrgWaitData();
      },
      child: ListView.separated(
        itemCount: businessOrgWaitList.length,
        itemBuilder: (BuildContext context, int index) {
          BusinessOrgWait org = businessOrgWaitList[index];
          if (org.approveUserId == globalUserData?.id) {
            return getMyApplyItemBuilder(org, index);
          }

          return getApplyMeItemBuilder(org, index);
        },
        separatorBuilder: (BuildContext context, int index) {
          return Container();
        },
      ),
    );
  }

  ///我申请加入的群
  getMyApplyItemBuilder(BusinessOrgWait org, int index) {
    return Button(
      onPressed: () {
        pushWidget(OrgDetailPage(
          orgId: org.id,
        ));
      },
      child: Container(
        padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Container(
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
                                  org.approveStatus.value,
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
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(1)),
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
                                  onPressed: () async {
                                    var response =
                                        await NetWork.deleteWithTokenHttp(
                                            Api.approveOrgDelete +
                                                org.approveId);
                                    if (response["code"] == 1) {
                                      showToast("取消成功");
                                      businessOrgWaitList.remove(org);
                                      setState(() {});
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
                                      "取消",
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
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600),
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
            index == businessOrgWaitList.length - 1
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

  ///申请加入我管理群的人
  getApplyMeItemBuilder(BusinessOrgWait org, int index) {
    return Button(
      onPressed: () {
        pushWidget(VisitingCardPage(
          userId: org.approveUserId,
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
                  color: Colors.white,
                  child: Column(
                    children: <Widget>[
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: org.approveAvatar.imgURL,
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
                                org.approveUsername,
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
                                  "/" + org.approveZhiwei,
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
                              onPressed: () async {
                                var response = await NetWork.postWithTokenHttp(
                                    Api.businessOrgAudit, {
                                  "orgId": org.id,
                                  "userId": org.approveUserId,
                                  "status": "audit",
                                });
                                if (response["code"] == 1) {
                                  showToast("已经同意");
                                  businessOrgWaitList.remove(org);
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
                          margin: EdgeInsets.only(top: 8.w, bottom: 10.w),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  org.approveCompanyName,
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
                                    textController.text = "";
                                    Get.defaultDialog(
                                      title: "请填写拒绝原因",
                                      textConfirm: "确定",
                                      textCancel: "取消",
                                      onConfirm: () async {
                                        popWidget();
                                        var response =
                                            await NetWork.postWithTokenHttp(
                                                Api.businessOrgAudit, {
                                          "orgId": org.id,
                                          "userId": org.approveUserId,
                                          "status": "reject",
                                          "remark": textController.text,
                                        });
                                        if (response["code"] == 1) {
                                          showToast("已经拒绝");
                                          businessOrgWaitList.remove(org);
                                          setState(() {});
                                        }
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
                        Container(
                          child: Row(children: [
                            Text(
                              "申请加入",
                              style:
                                  TextStyle(color: aFF666666, fontSize: 10.sp),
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
            index == businessOrgWaitList.length - 1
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
