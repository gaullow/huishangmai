// ignore_for_file: unused_element

import 'dart:async';

import 'package:flutter_swiper_null_safety/flutter_swiper_null_safety.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/CommenEnumTypes.dart';
import 'package:hsm/model/GetXInitModel.dart';
import 'package:hsm/model/LunboReResponse.dart';
import 'package:hsm/pages/CreatOrgVisitingCard/CreatOrgVisitingCardPage.dart';
import 'package:hsm/pages/MyNetwork/MyNetworkPage.dart';
import 'package:hsm/pages/MyPublish/MyPublishPage.dart';
import 'package:hsm/pages/MyResources/MyResourcesPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:badges/badges.dart' as badges;

///社群页面
class OrgListPage extends StatefulWidget {
  const OrgListPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OrgListPageState createState() {
    OrgListPageState state = OrgListPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class OrgListPageState extends BaseState<OrgListPage> {
  final RefreshController refreshController = RefreshController();
  @override
  bool get wantKeepAlive => true;
  List<ChinaArea> chinaAreaList = [ChinaArea(name: "全国", code: "00")];
  late Rx<ChinaArea> didSelectProvince = chinaAreaList.first.obs;
  Rx<ChinaArea>? didSelectCity;
  Rx<ChinaArea>? didSelectArea;
  List<LunBo> lunBolist = [];
  List<BusinessOrg> businessOrgList = [];
  int current = 1;
  int pageSize = 20;
  late TextEditingController searchTextController = TextEditingController();
  ScrollController scrollController = ScrollController();

  GetXHomePageController getXHomePageController = Get.find();
  GetXInitController getXInitController = Get.put(GetXInitController());

  int lastCurrentIndex = 0;
  late Worker updtaWorker;
  Timer? searchTimer;
  @override
  void initData() async {
    String chinaAreaString = await DefaultAssetBundle.of(context)
        .loadString("china_area.json".jsonAssts);
    List<ChinaArea> data = chinaAreaFromMap(chinaAreaString);
    chinaAreaList.addAll(data);

    await getCommunityData(true);
    await getInitApproveWait();
    dismissLoading();

    updtaWorker = ever(getXHomePageController.currentIndex, (callback) {
      if (lastCurrentIndex == callback &&
          lastCurrentIndex == 0 &&
          !refreshController.isRefresh) {
        refreshController.requestRefresh();
      }
      lastCurrentIndex = callback;
      print("lastCurrentIndex: " + lastCurrentIndex.toString());
      print(callback);
    });
  }

  //获取轮播图
  getBannerData() async {
    var response = await NetWork.getHttp(Api.bannerLunbo);
    if (response["code"] == 1) {
      LunboReResponse res = LunboReResponse.fromMap(response);
      lunBolist = res.data;
    }
  }

  ///获取社群列表
  getCommunityData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      businessOrgList.clear();
      await getBannerData();
    }

    var response = await NetWork.getHttp(Api.businessOrgList, {
      "current": current,
      "pageSize": pageSize,
      "userId": globalUserData == null ? '' : globalUserData!.id,
      "orgName": searchTextController.text,
      // "province": didSelectProvince.value.name,
      // "city": didSelectCity?.value.name ?? "",
      // "area": didSelectArea?.value.name ?? ""
    });
    if (response["code"] == 1) {
      BusinessOrgListResponse res = BusinessOrgListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        businessOrgList.addAll(res.data);
        current++;
        refreshController.loadComplete();
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    } else {
      refreshController.loadComplete();
      refreshController.refreshCompleted();
    }
    setState(() {});
  }

  /// 待处理事件
  getInitApproveWait() async {
    var response = await NetWork.getWithTokenHttp(Api.initApproveWait);
    if (response["code"] == 1) {
      InitData res = InitData.fromMap(response["data"]);
      getXInitController.approveOrgWait.value = res.approveOrgWait!;
      getXInitController.approveInviteOrgWait.value = res.approveInviteOrgWait!;
      getXInitController.approveAllianceWait.value = res.approveAllianceWait!;
      getXInitController.approveFriendWait.value = res.approveFriendWait!;
    }
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: aFFF7F6FB,
      appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          title: GestureDetector(
            onDoubleTap: () {
              scrollController.jumpTo(0);
            },
            child: Text(
              "社群互联发展的工具",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600),
            ),
          )),
      body: SafeArea(
        child: Container(
          child: SmartRefresher(
            controller: refreshController,
            header: WaterDropMaterialHeader(
              distance: 60.w,
            ),
            enablePullUp: true,
            onRefresh: () {
              getCommunityData(true);
            },
            onLoading: () {
              getCommunityData();
            },
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                getSwiperWidget(),
                getButtons(),
                getSearchWidget(),
                getCommunityList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ///滚动banner
  Widget getSwiperWidget() {
    return SliverToBoxAdapter(
      child: SizedBox(
        // margin: EdgeInsets.only(left: 12.w, right: 12.w),
        height: 156.w,
        width: double.infinity,
        child: Swiper(
          // viewportFraction: 0.9,
          itemBuilder: (BuildContext context, int index) {
            LunBo lunBo = lunBolist[index];
            return Container(
              margin: EdgeInsets.only(left: 6.w, right: 6.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.w),
                child: CachedNetworkImage(
                  imageUrl: lunBo.image.imgURL,
                  fit: BoxFit.cover,
                  // placeholder: (context, url) => const Center(
                  //   child: CircularProgressIndicator(),
                  // ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            );
          },
          itemCount: lunBolist.length,
          autoplay: lunBolist.length != 1,

          pagination: lunBolist.length == 1 ? null : const SwiperPagination(),
          // control: const SwiperControl(),
        ),
      ),
    );
  }

  ///功能按钮
  Widget getButtons() {
    return SliverToBoxAdapter(
      child: SizedBox(
        // margin: EdgeInsets.only(left: 12.w, right: 12.w),
        // height: 156.w,
        width: double.infinity,
        child: ButtonBar(
          alignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(
              () => badges.Badge(
                position: badges.BadgePosition.topEnd(top: 4.w, end: 16.w),
                showBadge: getXInitController.approveOrgWait.value > 0 ||
                    getXInitController.approveInviteOrgWait.value > 0 ||
                    getXInitController.approveAllianceWait.value > 0,
                badgeContent: Text(
                  "",
                  style: TextStyle(color: Colors.white, fontSize: 8.w),
                ),
                child: IconButton(
                  iconSize: 60.w,
                  onPressed: () {
                    if (globalUserData?.id == null) {
                      showToast("请登录");
                      return;
                    }
                    if (globalUserData?.isCard != true) {
                      showToast("请到首页免费创建名片后方能查看");
                      return;
                    }
                    pushWidget(MyResourcesPage());
                  },
                  icon: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Image.asset(
                        "zy.png".imgAssts,
                        width: 40.w,
                        height: 40.w,
                      ),
                      Text(
                        "我的资源",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 12.sp,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
            Obx(
              () => badges.Badge(
                position: badges.BadgePosition.topEnd(top: 4.w, end: 16.w),
                showBadge: getXInitController.approveFriendWait.value > 0,
                badgeContent: Text(
                  "",
                  // "+" + getXInitController.approveFriendWait.value.toString(),
                  style: TextStyle(color: Colors.white, fontSize: 8.w),
                ),
                child: IconButton(
                  iconSize: 60.w,
                  onPressed: () {
                    if (globalUserData?.id == null) {
                      showToast("请登录");
                      return;
                    }
                    if (globalUserData?.isCard != true) {
                      showToast("请到首页免费创建名片后方能查看");
                      return;
                    }
                    pushWidget(MyNetworkPage());
                  },
                  icon: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Image.asset(
                        "sm.png".imgAssts,
                        width: 40.w,
                        height: 40.w,
                      ),
                      Text(
                        "我的商脉",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 12.sp,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              iconSize: 60.w,
              onPressed: () {
                if (globalUserData?.id == null) {
                  showToast("请登录");
                  return;
                }
                if (globalUserData?.isCard != true) {
                  showToast("请到首页免费创建名片后方能查看");
                  return;
                }
                pushWidget(const MyPublishPage());
                // pushWidget(const EditOrgVisitingCardPage());
              },
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Image.asset(
                    "fb.png".imgAssts,
                    width: 40.w,
                    height: 40.w,
                  ),
                  Text(
                    "我的发布",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12.sp,
                    ),
                  )
                ],
              ),
            ),
            IconButton(
              iconSize: 60.w,
              onPressed: () {
                if (globalUserData?.id == null) {
                  showToast("请登录");
                  return;
                }
                pushWidget(const CreatOrgVisitingCardPage());
              },
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Image.asset(
                    "cj.png".imgAssts,
                    width: 40.w,
                    height: 40.w,
                  ),
                  Text(
                    "免费创建",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12.sp,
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

  Widget getSearchWidget() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: MySliverDelegate(
        minHeight: 40.w,
        maxHeight: 40.w,
        child: Container(
          width: double.infinity,
          color: aFFF7F6FB,
          padding: EdgeInsets.only(left: 16.w, right: 16.w),
          child: Row(
            children: <Widget>[
              //省
              // Container(
              //   padding: EdgeInsets.only(
              //     left: 8.w,
              //   ),
              //   width: 57.w,
              //   height: 28.w,
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     borderRadius: const BorderRadius.all(Radius.circular(3)),
              //     border: Border.all(
              //         color: const Color(0xFFEBEBEB), width: 0.5),
              //     // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
              //   ),
              //   child: DropdownButtonHideUnderline(
              //     child: DropdownButton(
              //         icon: Padding(
              //           padding: EdgeInsets.only(
              //             right: 8.w,
              //           ),
              //           child: Image.asset(
              //             "selecticon.png".imgAssts,
              //             width: 4.w,
              //             height: 8.w,
              //           ),
              //         ),
              //         items: chinaAreaList
              //             .map(
              //               (item) => DropdownMenuItem(
              //                 value: item,
              //                 child: SizedBox(
              //                   width: 34.w,
              //                   child: Text(item.name,
              //                       style: TextStyle(fontSize: 11.sp)),
              //                 ),
              //               ),
              //             )
              //             .toList(),
              //         hint: SizedBox(
              //           width: 34.w,
              //           child: Text(
              //             didSelectProvince.value.name,
              //             maxLines: 1,
              //             overflow: TextOverflow.clip,
              //             style: TextStyle(fontSize: 11.sp),
              //           ),
              //         ),
              //         onChanged: (value) {
              //           didSelectProvince.value = value!;
              //           if (value.children != null &&
              //               value.children!.isNotEmpty) {
              //             didSelectCity = value.children!.first.obs;
              //           } else {
              //             didSelectCity = null;
              //           }
              //         }),
              //   ),
              // ),
              // //市
              // didSelectProvince.value.children == null ||
              //         didSelectProvince.value.children!.isEmpty
              //     ? Container()
              //     : Container(
              //         margin: EdgeInsets.only(
              //           left: 8.w,
              //         ),
              //         padding: EdgeInsets.only(
              //           left: 8.w,
              //         ),
              //         width: 57.w,
              //         height: 28.w,
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius:
              //               const BorderRadius.all(Radius.circular(3)),
              //           border: Border.all(
              //               color: const Color(0xFFEBEBEB), width: 0.5),
              //           // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
              //         ),
              //         child: DropdownButtonHideUnderline(
              //           child: DropdownButton(
              //               icon: Padding(
              //                 padding: EdgeInsets.only(
              //                   right: 8.w,
              //                 ),
              //                 child: Image.asset(
              //                   "selecticon.png".imgAssts,
              //                   width: 4.w,
              //                   height: 8.w,
              //                 ),
              //               ),
              //               items: didSelectProvince.value.children!
              //                   .map(
              //                     (item) => DropdownMenuItem(
              //                       value: item,
              //                       child: SizedBox(
              //                         width: 34.w,
              //                         child: Text(item.name,
              //                             style:
              //                                 TextStyle(fontSize: 11.sp)),
              //                       ),
              //                     ),
              //                   )
              //                   .toList(),
              //               hint: SizedBox(
              //                 width: 34.w,
              //                 child: Text(
              //                   didSelectCity!.value.name,
              //                   maxLines: 1,
              //                   overflow: TextOverflow.clip,
              //                   style: TextStyle(fontSize: 11.sp),
              //                 ),
              //               ),
              //               onChanged: (value) {
              //                 didSelectCity!.value = value!;
              //                 if (value.children != null &&
              //                     value.children!.isNotEmpty) {
              //                   didSelectArea = value.children!.first.obs;
              //                 } else {
              //                   didSelectArea = null;
              //                 }
              //               }),
              //         ),
              //       ),
              // didSelectCity?.value.children == null ||
              //         didSelectCity!.value.children!.isEmpty
              //     ? Container()
              //     : Container(
              //         margin: EdgeInsets.only(
              //           left: 8.w,
              //         ),
              //         padding: EdgeInsets.only(
              //           left: 8.w,
              //         ),
              //         width: 57.w,
              //         height: 28.w,
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius:
              //               const BorderRadius.all(Radius.circular(3)),
              //           border: Border.all(
              //               color: const Color(0xFFEBEBEB), width: 0.5),
              //           // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
              //         ),
              //         child: DropdownButtonHideUnderline(
              //           child: DropdownButton(
              //               icon: Padding(
              //                 padding: EdgeInsets.only(
              //                   right: 8.w,
              //                 ),
              //                 child: Image.asset(
              //                   "selecticon.png".imgAssts,
              //                   width: 4.w,
              //                   height: 8.w,
              //                 ),
              //               ),
              //               items: didSelectCity!.value.children!
              //                   .map(
              //                     (item) => DropdownMenuItem(
              //                       value: item,
              //                       child: SizedBox(
              //                         width: 34.w,
              //                         child: Text(item.name,
              //                             style:
              //                                 TextStyle(fontSize: 11.sp)),
              //                       ),
              //                     ),
              //                   )
              //                   .toList(),
              //               hint: SizedBox(
              //                 width: 34.w,
              //                 child: Text(
              //                   didSelectArea!.value.name,
              //                   maxLines: 1,
              //                   overflow: TextOverflow.clip,
              //                   style: TextStyle(fontSize: 11.sp),
              //                 ),
              //               ),
              //               onChanged: (value) {
              //                 didSelectArea!.value = value!;
              //               }),
              //         ),
              //       ),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  height: 28.w,
                  color: Colors.white,
                  // margin: EdgeInsets.only(
                  //   left: 8.w,
                  // ),
                  child: TextField(
                      controller: searchTextController,
                      textInputAction: TextInputAction.search,
                      keyboardType: TextInputType.text,
                      style: TextStyle(
                        fontSize: 12.sp,
                      ),
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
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
                          hintText: "请输入搜索词",
                          hintStyle:
                              TextStyle(color: aFF666666, fontSize: 12.sp),
                          prefixIconConstraints:
                              const BoxConstraints(maxHeight: 11),
                          suffixIcon: Button(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              getCommunityData(true);
                            },
                            child: Container(
                              margin: EdgeInsets.only(right: 8.w),
                              child: Image.asset("search.png".imgAssts,
                                  width: 14.w, height: 14.w),
                            ),
                          ),
                          suffixIconConstraints:
                              BoxConstraints(maxWidth: 22.w, maxHeight: 14.w)),
                      onChanged: (text) {
                        searchTimer?.cancel();
                        searchTimer = Timer(Duration(milliseconds: 500), () {
                          getCommunityData(true);
                        });
                        // and later, before the timer goes off...
                      },
                      onSubmitted: (text) {
                        getCommunityData(true);
                      }),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget getCommunityList() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            BusinessOrg org = businessOrgList[index];
            return Button(
              onPressed: () {
                if (globalUserData == null) {
                  showToast('请选登录');
                  return;
                }
                if (org.score < 0) {
                  if (!globalUserData!.isCard) {
                    showToast('请先创建名片后方可查看社群');
                    return;
                  } else {
                    showToast('该社群正在对接建设中');
                    return;
                  }
                }

                getXHomePageController.isShowOrgDetail.value = true;
                getXHomePageController.orgId = org.id;
                getXHomePageController.pageController.jumpToPage(5);

                getXHomePageController.currentIndex.value = 1;
                // pushWidget(CommunityDetailPage());
              },
              child: Container(
                padding: EdgeInsets.only(top: 15.w, left: 10.w, right: 14.5.w),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                        top: index == 0 ? 13.rdus : Radius.zero,
                        bottom: index == businessOrgList.length - 1
                            ? 13.rdus
                            : Radius.zero)),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      org.orgName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: aFF333333,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Obx(
                                    () => Button(
                                      onPressed: () async {
                                        if (!org.isFollow.value) {
                                          var response =
                                              await NetWork.postWithTokenHttp(
                                                  Api.businessOrgFollow, {
                                            "orgId": org.id,
                                          });
                                          org.isFollow.value =
                                              response["code"] == 1;
                                        } else {}
                                      },
                                      color: org.isFollow.value
                                          ? Colors.white
                                          : aFFBB937A,
                                      border: Border.all(
                                          color: aFFBB937A, width: 0.5),
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(3)),
                                      gradient: org.isFollow.value
                                          ? null
                                          : const LinearGradient(
                                              //渐变位置
                                              begin: Alignment.topRight, //右上
                                              end: Alignment.bottomLeft, //左下
                                              stops: [
                                                0.0,
                                                1.0
                                              ], //[渐变起始点, 渐变结束点]
                                              //渐变颜色[始点颜色, 结束颜色]
                                              colors: [aFFCDB4A0, aFFBB937A],
                                            ),
                                      child: Container(
                                        alignment: Alignment.center,
                                        padding: EdgeInsets.only(bottom: 2.w),
                                        width: 38.w,
                                        height: 14.w,
                                        child: Text(
                                          org.isFollow.value ? "已关注" : "关  注",
                                          maxLines: 1,
                                          style: TextStyle(
                                              color: org.isFollow.value
                                                  ? aFFBB937A
                                                  : Colors.white,
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ),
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
                                        color:
                                            org.orgKind == OrgKindType.official
                                                ? aFFBB937A
                                                : Colors.white,
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(1)),
                                        border: Border.all(
                                            color: aFFBB937A, width: 0.5),
                                      ),
                                      child: Text(
                                        org.orgKind.value,
                                        maxLines: 1,
                                        style: TextStyle(
                                          color: org.orgKind ==
                                                  OrgKindType.official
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                            style: const TextStyle(
                                                color: aFFBB937A))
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
                        ))
                      ],
                    ),
                    index == businessOrgList.length - 1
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
          },
          childCount: businessOrgList.length,
        ),
      ),
    );
  }
}
