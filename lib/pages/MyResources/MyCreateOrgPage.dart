import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgWaitResponse.dart';
import 'package:hsm/model/CommenEnumTypes.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MyCreateOrgPage extends StatefulWidget {
  const MyCreateOrgPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyCreateOrgPageState createState() {
    MyCreateOrgPageState state = MyCreateOrgPageState();
// state.isShowLoading = false;
    return state;
  }
}

class MyCreateOrgPageState extends BaseState<MyCreateOrgPage> {
  final RefreshController refreshController = RefreshController();
  List<BusinessOrgWait> businessOrgWaitList = [];
  GetXMyResourcesController getXMyResourcesController = Get.find();
  int current = 1;
  int pageSize = 20;

  ///获取申请加入群列表
  getBusinessOrgMycreate([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      businessOrgWaitList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.businessOrgMycreate, {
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
        (callback) => getBusinessOrgMycreate(true));
    getBusinessOrgMycreate(true);
  }

  Widget initView(BuildContext context) {
    return SmartRefresher(
      controller: refreshController,
      header: WaterDropMaterialHeader(
        distance: 60.w,
      ),
      enablePullUp: true,
      onRefresh: () {
        getBusinessOrgMycreate(true);
      },
      onLoading: () {
        getBusinessOrgMycreate();
      },
      child: ListView.separated(
        itemCount: businessOrgWaitList.length,
        itemBuilder: (BuildContext context, int index) {
          BusinessOrgWait org = businessOrgWaitList[index];
          return getMyApplyItemBuilder(org, index);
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
                            Expanded(
                              child: Container(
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
                            ),
                            Button(
                              onPressed: () {
                                Get.defaultDialog(
                                    confirmTextColor: Colors.white,
                                    title: "解散社群提醒提示",
                                    middleText: "社群解散后将无法恢复请谨慎操作",
                                    textConfirm: "确定",
                                    textCancel: "取消",
                                    onConfirm: () {
                                      popWidget();
                                      Get.defaultDialog(
                                          confirmTextColor: Colors.white,
                                          title: "请再次确认是否解散该社群",
                                          middleText: "解散群之后将无法恢复请谨慎操作",
                                          textConfirm: "确定",
                                          textCancel: "取消",
                                          onConfirm: () async {
                                            popWidget();
                                            var response =
                                                await NetWork.postWithTokenHttp(
                                                    Api.businessOrgDrop,
                                                    {"orgId": org.id});
                                            if (response["code"] == 1) {
                                              showToast("社群解散成功");
                                              setState(() {
                                                businessOrgWaitList.remove(org);
                                              });
                                            }
                                          });
                                    });
                              },
                              borderRadius:
                                  BorderRadius.all(Radius.circular(2.w)),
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
                                width: 44.w,
                                height: 14.w,
                                child: Text(
                                  "解散社群",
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
}
