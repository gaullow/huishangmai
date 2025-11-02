import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/common/SVGAAnimationPlayer/SVGAAnimationPlayerPage.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessOrgDatailResponse.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/BusinessOrgMemberResponse.dart';
import 'package:hsm/model/BusinessOrgVisitoResponse.dart';
import 'package:hsm/model/InformationListResponse.dart';
import 'dart:math' as math;
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/model/OrgSummaryDetailResponse.dart';
import 'package:hsm/pages/My/MemberManagementPage.dart';
import 'package:hsm/pages/MyPublish/SelectBusinessOrgLisPage.dart';
import 'package:hsm/pages/Opportunity/ConsultationDetailPage.dart';
import 'package:hsm/pages/Rtc/RtcRoom.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:badges/badges.dart' as badges;
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'OrgVisitoListPage.dart';

///社群详情
class OrgDetailPage extends StatefulWidget {
  final String? orgId;
  const OrgDetailPage({
    Key? key,
    this.orgId,
  }) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OrgDetailPageState createState() {
    OrgDetailPageState state = OrgDetailPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OrgDetailPageState extends BaseState<OrgDetailPage> {
  late BusinessOrgDatail businessOrgDatail;
  GetXHomePageController getXHomePageController = Get.find();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();

  late String orgId;

  int current = 1;
  int pageSize = 20;

  int visitorCurrent = 1;
  int visitorPageSize = 9;

  var isOpen = false.obs;
  List<BusinessOrg> businessOrgList = [];
  final RefreshController refreshController = RefreshController();
  var currentIndex = 0.obs;
  RxList<InformationItem> informationItemList = RxList<InformationItem>();
  final List<BusinessOrgMember> businessOrgMemberList = [];

  late TextEditingController searchTextController = TextEditingController();
  RxList<BusinessOrgVisito> businessOrgVisitoList = RxList<BusinessOrgVisito>();
  var businessOrgVisitNum = 0.obs;

  OrgSummaryDetail? orgSummaryDetail;

  var quillEditorMaxScrollExtent = 400.0.obs;

  @override
  void initData() {
    if (widget.orgId == null) {
      orgId = getXHomePageController.orgId!;
    } else {
      orgId = widget.orgId!;
    }

    getCommunityDetailData();
  }

  getOrgSummaryDetail() async {
    var response = await NetWork.getWithTokenHttp(
      Api.orgSummaryDetail + "/${businessOrgDatail.id}",
    );

    if (response["code"] == 1) {
      OrgSummaryDetailResponse res = OrgSummaryDetailResponse.fromMap(response);
      orgSummaryDetail = res.data;
    }
  }

  getCommunityDetailData([bool upDate = false]) async {
    var response =
        await NetWork.getWithTokenHttp("${Api.businessOrgDatail}/$orgId");
    if (response["code"] == 1) {
      BusinessOrgDatailResponse res =
          BusinessOrgDatailResponse.fromMap(response);
      businessOrgDatail = res.data;
    }
    response =
        await NetWork.getWithTokenHttp(Api.orgAllianceList, {"orgId": orgId});
    if (response["code"] == 1) {
      // BusinessOrgListResponse res = BusinessOrgListResponse.fromMap(response);
      // if (res.data.isNotEmpty) {
      //   businessOrgList.addAll(res.data);
      //   current++;
      //   refreshController.loadComplete();
      //   if (res.data.length < pageSize) {
      //     refreshController.loadNoData();
      //   }
      // } else {
      //   refreshController.loadNoData();
      // }
      // refreshController.refreshCompleted();
    }
    response = await NetWork.getWithTokenHttp(
        Api.businessOrgMember, {"orgId": orgId, "current": 1, "pageSize": 8});
    if (response["code"] == 1) {
      BusinessOrgMemberResponse res =
          BusinessOrgMemberResponse.fromMap(response);
      businessOrgMemberList.clear();
      businessOrgMemberList.addAll(res.data);
    }
    await getVisitorData();
    await getOrgSummaryDetail();
    dismissLoading();
  }

  getInformationData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      informationItemList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.mediaNewsList, {
      "current": current,
      "pageSize": pageSize,
      "orgId": businessOrgDatail.id
    });
    if (response["code"] == 1) {
      InformationListResponse res = InformationListResponse.fromMap(response);
      informationItemList.addAll(res.data);
    }
  }

  getVisitorData() async {
    var response = await NetWork.getWithTokenHttp(Api.businessOrgVisitor, {
      "current": visitorCurrent,
      "pageSize": visitorPageSize,
      "orgId": orgId
    });
    if (response["code"] == 1) {
      BusinessOrgVisitoResponse res =
          BusinessOrgVisitoResponse.fromMap(response);
      businessOrgVisitoList.addAll(res.data);
      businessOrgVisitNum.value = res.total;
    }
    dismissLoading();
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        title: Text(
          "社群",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
        leading: widget.orgId == null
            ? null
            : Builder(
                builder: (BuildContext context) {
                  return IconButton(
                    icon: Image.asset("back.png".imgAssts,
                        width: 9.w, height: 15.w),
                    onPressed: () {
                      popWidget();
                    },
                    tooltip:
                        MaterialLocalizations.of(context).openAppDrawerTooltip,
                  );
                },
              ),
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            getHeadWidget(),
            getMyAssets(),
            getVisitWidget(),
            getButtonList(),
            getExtendWidget(),
          ],
        ),
      ),
    );
  }

  getHeadWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(left: 12.w, right: 12.w),
            child: Stack(
              alignment: AlignmentDirectional.center,
              children: [
                AspectRatio(
                  aspectRatio: 350 / 200,
                  child: Container(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.w),
                      child: CachedNetworkImage(
                        imageUrl: businessOrgDatail.muban.imgURL,
                        width: 350.w,
                        height: 200.w,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                  ),
                ),
                if (businessOrgDatail.isMuban)
                  Positioned(
                    top: 22.w,
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: businessOrgDatail.logo.imgURL,
                        width: 65.w,
                        height: 65.w,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                  ),
                if (businessOrgDatail.isMuban)
                  Positioned(
                    top: 105.w,
                    child: Text(
                      businessOrgDatail.orgName,
                      style: TextStyle(
                          shadows: const <Shadow>[
                            Shadow(
                              offset: Offset(1.0, 1.0),
                              blurRadius: 8.0,
                              color: a33884C24,
                            ),
                            Shadow(
                              offset: Offset(1.0, 1.0),
                              blurRadius: 8.0,
                              color: a33884C24,
                            ),
                          ],
                          fontSize: 18.sp,
                          color: businessOrgDatail.color.toColor,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                if (businessOrgDatail.isMuban)
                  Positioned(
                    bottom: 29.w,
                    child: Text(
                      businessOrgDatail.keyword,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          shadows: const <Shadow>[
                            Shadow(
                              offset: Offset(1.0, 1.0),
                              blurRadius: 8.0,
                              color: a33884C24,
                            ),
                            Shadow(
                              offset: Offset(1.0, 1.0),
                              blurRadius: 8.0,
                              color: a33884C24,
                            ),
                          ],
                          fontSize: 16.sp,
                          color: businessOrgDatail.color.toColor,
                          fontWeight: FontWeight.w500),
                    ),
                  )
              ],
            ),
          ),
          Container(
            child: SizedBox(
              width: double.infinity,
              child: ButtonBar(
                alignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (globa_isShow)
                    IconButton(
                      iconSize: 60.w,
                      onPressed: () async {
                        if (businessOrgDatail.code == globalUserData?.code) {
                          showToast("这是您自己的社群");
                          return;
                        }
                        final conversationID = "c2c_${businessOrgDatail.code}";
                        final res = await _sdkInstance
                            .getConversationManager()
                            .getConversation(conversationID: conversationID);
                        if (res.code == 0) {
                          final conversation = V2TimConversation(
                              type: 1,
                              showName: businessOrgDatail.orgName,
                              userID: businessOrgDatail.code,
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
                              config: chatConfig,
                            ),
                          );
                        }
                      },
                      icon: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Image.asset(
                            "hdjl.png".imgAssts,
                            width: 40.w,
                            height: 40.w,
                          ),
                          Text(
                            "互动交流",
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
                      Clipboard.setData(
                          ClipboardData(text: businessOrgDatail.tel));
                      showToast("复制完成");

                      // pushWidget(const EditOrgPage());
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          "fzhm.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "复制号码",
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
                      // pushWidget(const MyPublishPage());
                      // pushWidget(const EditOrgVisitingCardPage());
                      Clipboard.setData(
                          ClipboardData(text: businessOrgDatail.wechat));
                      showToast("复制完成");
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          "fzwx.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "复制微信",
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
                    onPressed: () async {
                      var response = await NetWork.postWithTokenHttp(
                          Api.businessOrgApprove, {
                        "orgId": businessOrgDatail.id,
                      });
                      if (response["code"] == 1) {
                        Get.defaultDialog(
                            confirmTextColor: Colors.white,
                            title: "申请提示",
                            middleText: "申请成功请等待审核",
                            textConfirm: "确定",
                            onConfirm: () {
                              popWidget();
                            });
                      }
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Image.asset(
                          "jaruzuzi.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "申请加入",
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
          ),
          Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Button(
                  onPressed: () {
                    var params = json.encode({
                      "code": globalUserData!.code,
                      "pagetype": "org",
                      "id": orgId
                    }).encodeBase64;
                    Get.bottomSheet(ShareView(
                      title: businessOrgDatail.orgName,
                      content: "邀请你加入我们的社群!",
                      image: businessOrgDatail.logo.imgURL,
                      url: "https://m.huishangmai.cn/share.html?$params",
                    ));
                  },
                  child: Container(
                      padding: EdgeInsets.only(
                        left: 15.w,
                      ),
                      width: 167.w,
                      height: 67.w,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("fenxiang.png".imgAssts),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Text(
                            "分享社群",
                            style: TextStyle(
                                fontSize: 16.sp,
                                color: aFF333333,
                                fontWeight: FontWeight.w600),
                          ),
                          Text(
                            "邀请更多人加入",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      )),
                ),
                Button(
                  onPressed: () {
                    // if (businessOrgDatail.member < 100) {
                    //   showToast("对方社群未满100人无法发起申请结盟");
                    //   return;
                    // }
                    pushWidget(SelectBusinessOrgLisPage(
                      maxSelect: 1,
                    )).then((value) async {
                      if (value != null && value.isNotEmpty) {
                        // if (value.first.member < 100) {
                        //   showToast("你的社群未满100人无法发起申请结盟");
                        //   return;
                        // }
                        var response = await NetWork.postWithTokenHttp(
                            Api.orgAllianceApprove, {
                          "orglId": value.first.id,
                          "orgrId": businessOrgDatail.id,
                        });
                        if (response["code"] == 1) {
                          showToast("结盟申请已发送，等待对方群主审核");
                        }
                      }
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.only(
                      left: 15.w,
                    ),
                    width: 167.w,
                    height: 67.w,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("jiahaoyou.png".imgAssts),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Text(
                          "申请结盟",
                          style: TextStyle(
                              fontSize: 16.sp,
                              color: aFF333333,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "结盟后共享资源",
                          style: TextStyle(
                            color: aFF7E4C2D,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // child: ,
                )
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(
              top: 13.w,
            ),
            height: 5.w,
            color: aFFF7F6FB,
            width: double.infinity,
          ),
          SizedBox(
            height: 44.w,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Button(
                    onPressed: () async {
                      var response = await NetWork.postWithTokenHttp(
                          businessOrgDatail.isLike
                              ? Api.businessOrgLUnlike
                              : Api.businessOrgLike,
                          {"orgId": businessOrgDatail.id});
                      if (response["code"] == 1) {
                        businessOrgDatail.isLike = !businessOrgDatail.isLike;
                        if (businessOrgDatail.isLike) {
                          businessOrgDatail.likes++;
                        } else {
                          businessOrgDatail.likes--;
                        }
                        setState(() {});
                      }
                    },
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        // mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            margin: EdgeInsets.only(
                              right: 14.w,
                            ),
                            child: badges.Badge(
                              position: badges.BadgePosition.topEnd(
                                  top: -8.w, end: -8.w),
                              showBadge: businessOrgDatail.likes > 0,
                              badgeContent: Text(
                                businessOrgDatail.likes.toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 8.w),
                              ),
                              child: ImageIcon(
                                "zan.png".asstsImg,
                                size: 20.w,
                                color: businessOrgDatail.isLike
                                    ? aFFBB937A
                                    : aFF333333,
                              ),
                            ),
                          ),
                          Text(
                            "影响力",
                            style: TextStyle(
                                fontSize: 12.sp,
                                color: aFF333333,
                                fontWeight: FontWeight.w600),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 0.5.w,
                  height: 13.w,
                  color: aFFADADAD,
                ),
                Expanded(
                  child: Button(
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            margin: EdgeInsets.only(
                              right: 14.w,
                            ),
                            child: Image.asset(
                                (businessOrgDatail.orgKind.number == 1
                                        ? "renzheng.png"
                                        : "renzhenggrey.png")
                                    .imgAssts,
                                width: 20.w,
                                height: 20.w),
                          ),
                          Text(
                            businessOrgDatail.orgKind.value,
                            style: TextStyle(
                                fontSize: 12.sp,
                                color: aFF333333,
                                fontWeight: FontWeight.w600),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 0.5.w,
                  height: 13.w,
                  color: aFFADADAD,
                ),
                Expanded(
                  child: Button(
                    onPressed: () async {
                      var response = await NetWork.postWithTokenHttp(
                          businessOrgDatail.isFollow
                              ? Api.businessOrgUnfollow
                              : Api.businessOrgFollow,
                          {"orgId": businessOrgDatail.id});
                      if (response["code"] == 1) {
                        businessOrgDatail.isFollow =
                            !businessOrgDatail.isFollow;
                        if (businessOrgDatail.isFollow) {
                          businessOrgDatail.follow++;
                        } else {
                          businessOrgDatail.follow--;
                        }
                        setState(() {});
                      }
                    },
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            margin: EdgeInsets.only(
                              right: 14.w,
                            ),
                            child: badges.Badge(
                              position: badges.BadgePosition.topEnd(
                                  top: -8.w, end: -8.w),
                              showBadge: businessOrgDatail.follow > 0,
                              badgeContent: Text(
                                businessOrgDatail.follow.toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 8.w),
                              ),
                              child: ImageIcon(
                                "star.png".asstsImg,
                                size: 20.w,
                                color: businessOrgDatail.isFollow
                                    ? aFFBB937A
                                    : Colors.grey,
                              ),
                            ),
                          ),
                          Text(
                            "已收藏",
                            style: TextStyle(
                                fontSize: 12.sp,
                                color: aFF333333,
                                fontWeight: FontWeight.w600),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(
              top: 2.w,
            ),
            height: 5.w,
            color: aFFF7F6FB,
            width: double.infinity,
          ),
          Container(
            margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 14.w),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: 2.w,
                    ),
                    child: Text(
                      "结盟资源",
                      style: TextStyle(
                          color: aFF333333,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                businessOrgList.length < 4
                    ? const SizedBox()
                    : Button(
                        onPressed: () {
                          isOpen.value = !isOpen.value;
                        },
                        child: Obx(
                          () => Row(
                            children: [
                              Container(
                                margin: EdgeInsets.only(right: 4.w),
                                child: Text(
                                  isOpen.value ? "收起" : "展开",
                                  style: TextStyle(
                                      color: aFFB19689,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              isOpen.value
                                  ? Transform.rotate(
                                      //旋转90度
                                      angle: math.pi,
                                      child: Image.asset("open.png".imgAssts,
                                          width: 10.w, height: 10.w),
                                    )
                                  : Image.asset("open.png".imgAssts,
                                      width: 10.w, height: 10.w),
                            ],
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  getMyAssets() {
    return SliverPadding(
      padding: businessOrgList.isEmpty
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.w),
      sliver: businessOrgList.isEmpty
          ? SliverToBoxAdapter(
              child: Container(),
            )
          : SliverList(
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  BusinessOrg org = businessOrgList[index];
                  return Container(
                    padding:
                        EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
                    decoration: BoxDecoration(
                        color: aFFF7F7F7,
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
                              margin: EdgeInsets.only(left: 4.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                        border: Border.all(
                                            color: aFFBB937A, width: 0.5),
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(3)),
                                        // gradient: const LinearGradient(
                                        //   //渐变位置
                                        //   begin: Alignment.topRight, //右上
                                        //   end: Alignment.bottomLeft, //左下
                                        //   stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                                        //   //渐变颜色[始点颜色, 结束颜色]
                                        //   colors: [aFFCDB4A0, aFFBB937A],
                                        // ),
                                        child: Container(
                                          alignment: Alignment.center,
                                          padding: EdgeInsets.only(bottom: 2.w),
                                          width: 38.w,
                                          height: 14.w,
                                          child: Text(
                                            "已加入",
                                            maxLines: 1,
                                            style: TextStyle(
                                                color: aFFBB937A,
                                                fontSize: 9.sp,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.only(bottom: 2.w),
                                    margin:
                                        EdgeInsets.only(top: 8.w, bottom: 10.w),
                                    child: Text(
                                      org.keyword,
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: aFFADADAD,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        alignment: Alignment.center,
                                        width: 26.w,
                                        height: 12.w,
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(1)),
                                          border: Border.all(
                                              color: aFFBB937A, width: 0.5),
                                        ),
                                        child: Text(
                                          org.orgKind.value,
                                          maxLines: 1,
                                          style: TextStyle(
                                            color: aFFBB937A,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(
                                          left: 14.w,
                                        ),
                                        child: Text.rich(
                                          TextSpan(
                                            text: "入会费：",
                                            style: TextStyle(
                                                fontSize: 11.sp,
                                                color: aFF666666,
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
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(left: 14.w),
                                        child: Text(
                                          "成员数：${org.member}人",
                                          style: TextStyle(
                                              fontSize: 11.sp,
                                              color: aFF666666,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      )
                                    ],
                                  )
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
                  );
                },
                childCount: businessOrgList.length < 4
                    ? businessOrgList.length
                    : (isOpen.value ? businessOrgList.length : 3),
              ),
            ),
    );
  }

  ///到访
  getVisitWidget() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(
                left: 12.w, right: 12.w, top: 14.w, bottom: 4.w),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: 2.w,
                    ),
                    child: Text(
                      "到访人数",
                      style: TextStyle(
                          color: aFF333333,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                Button(
                  onPressed: () {
                    if (businessOrgDatail.level >= 8) {
                      pushWidget(
                          OrgVisitoListPage(orgId: businessOrgDatail.id));
                    } else {
                      showToast("只允许群主和管理员查看访客信息");
                    }
                  },
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: 4.w),
                        child: Obx(() => Text(
                              "${businessOrgVisitNum.value}人",
                              style: TextStyle(
                                  color: aFFB19689,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600),
                            )),
                      ),
                      Transform.rotate(
                        //旋转90度
                        angle: math.pi / -2,
                        child: Image.asset("open.png".imgAssts,
                            width: 10.w, height: 10.w),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          Obx(() => businessOrgVisitNum.value > 0
              ? Container(
                  padding: EdgeInsets.only(
                      left: 12.w, right: 12.w, top: 8.w, bottom: 8.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: getBusinessOrgVisitoWidgetList(),
                  ),
                )
              : SizedBox(
                  height: 68.w,
                )),
        ],
      ),
    );
  }

  getBusinessOrgVisitoWidgetList() {
    List<Widget> businessOrgVisit0WidgetList = [];
    for (var element in businessOrgVisitoList) {
      businessOrgVisit0WidgetList.add(
        Container(
          margin: EdgeInsets.only(right: 3.w),
          child: Column(
            children: <Widget>[
              ClipOval(
                child: UserAvatarWidget(
                  size: Size(36.w, 36.w),
                  avatar: element.avatar.imgURL,
                  userId: element.id,
                  isJumping: businessOrgDatail.level >= 8,
                  tostText: "只允许群主和管理员查看访客信息",
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 2.w),
                child: Text(
                  element.username,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(fontSize: 10.sp, color: aFF333333),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return businessOrgVisit0WidgetList;
  }

  getButtonList() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: MySliverDelegate(
        minHeight: 35.w,
        maxHeight: 35.w,
        child: Container(
          decoration: BoxDecoration(
            // color: aFFBB937A,
            border: Border.all(color: aFFBB937A, width: 1.w),
            // borderRadius: BorderRadius.all(2.rdus),
          ),
          child: Obx(
            () => Row(
              children: [
                Expanded(
                  child: Button(
                    debouncedOn: false,
                    onPressed: () {
                      currentIndex.value = 0;
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            currentIndex.value == 0 ? aFFBB937A : Colors.white,
                        border: Border(
                          right: BorderSide(width: 1.w, color: aFFB19689),
                        ),
                      ),
                      child: Text(
                        "社群介绍",
                        style: TextStyle(
                            fontSize: 13.sp,
                            color: currentIndex.value == 0
                                ? Colors.white
                                : aFFBB937A),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Button(
                    debouncedOn: false,
                    onPressed: () {
                      currentIndex.value = 1;
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            currentIndex.value == 1 ? aFFBB937A : Colors.white,
                        border: Border(
                          right: BorderSide(width: 1.w, color: aFFB19689),
                        ),
                      ),
                      child: Text(
                        "社群成员",
                        style: TextStyle(
                            fontSize: 13.sp,
                            color: currentIndex.value == 1
                                ? Colors.white
                                : aFFBB937A),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Button(
                    debouncedOn: false,
                    onPressed: () {
                      getInformationData(true);
                      currentIndex.value = 2;
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            currentIndex.value == 2 ? aFFBB937A : Colors.white,
                        border: Border(
                          right: BorderSide(width: 1.w, color: aFFB19689),
                        ),
                      ),
                      child: Text(
                        "社群资讯",
                        style: TextStyle(
                            fontSize: 13.sp,
                            color: currentIndex.value == 2
                                ? Colors.white
                                : aFFBB937A),
                      ),
                    ),
                  ),
                ),
                if (globa_isShow)
                  Expanded(
                    child: Button(
                      debouncedOn: false,
                      onPressed: () {
                        currentIndex.value = 3;
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: currentIndex.value == 3
                              ? aFFBB937A
                              : Colors.white,
                        ),
                        child: Text(
                          "社群直播",
                          style: TextStyle(
                              fontSize: 13.sp,
                              color: currentIndex.value == 3
                                  ? Colors.white
                                  : aFFBB937A),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  getExtendWidget() {
    if (currentIndex.value == 0) {
      if ((orgSummaryDetail?.content == null ||
              orgSummaryDetail!.content!.isEmpty) &&
          (orgSummaryDetail?.video == null ||
              orgSummaryDetail!.video!.isEmpty)) {
        return SliverToBoxAdapter(
          child: Container(
            height: 400.w,
            alignment: Alignment.center,
            child: Text(
              "尚未编辑内容介绍",
              style: TextStyle(
                color: aFFBB937A,
              ),
            ),
          ),
        );
      }
      quillprefix.Document? doc;

      if (orgSummaryDetail?.content != null &&
          orgSummaryDetail!.content!.isNotEmpty) {
        List? documentList = jsonDecode(orgSummaryDetail!.content!);
        doc = quillprefix.Document.fromJson(
            documentList ?? [orgSummaryDetail!.content]);
      }
      return SliverPadding(
        padding: EdgeInsets.all(12.w),
        sliver: SliverToBoxAdapter(
          child: Container(
            constraints: BoxConstraints(minHeight: 400.w),
            child: ClipRRect(
              // height: 200.w,
              child: Column(
                children: <Widget>[
                  if (orgSummaryDetail?.video != null &&
                      orgSummaryDetail!.video!.isNotEmpty)
                    Stack(
                      children: [
                        /// 图片在Stack最底层
                        CachedNetworkImage(
                          imageUrl: orgSummaryDetail!.video!.videoImg,
                          fit: BoxFit.fill,
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                          width: double.infinity,
                          height: 273.w,
                        ),
                        BackdropFilter(
                          /// 过滤器
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),

                          /// 必须设置一个空容器
                          child: Container(),
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3.w),
                          child: Container(
                            // decoration: ,
                            height: 273.w,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3.w),
                              child: VideoPlayerWidget(
                                playPath: orgSummaryDetail!.video!.videoURL,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  if (doc != null)
                    Obx(
                      () => Container(
                        constraints: BoxConstraints(
                            minHeight: quillEditorMaxScrollExtent.value.w),
                        color: Colors.white,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (ScrollNotification notification) {
                            if (notification.metrics.maxScrollExtent >
                                quillEditorMaxScrollExtent.value) {
                              quillEditorMaxScrollExtent.value =
                                  notification.metrics.maxScrollExtent;
                            }
                            return false; //return true; //放开此行注释后，进度条将失效
                          },
                          child: quillprefix.QuillEditor(
                            controller: quillprefix.QuillController(
                                document: doc!,
                                selection:
                                    const TextSelection.collapsed(offset: 0)),
                            scrollController: ScrollController(),
                            scrollable: false,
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
                        ),
                      ),
                    )
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (currentIndex.value == 1) {
      return SliverToBoxAdapter(
        child: Container(
          constraints: BoxConstraints(minHeight: 400.w),
          alignment: Alignment.topCenter,
          padding: EdgeInsets.only(top: 4.w, left: 12.w, right: 12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(top: 8.w),
                      alignment: Alignment.center,
                      // height: 28.w,
                      color: Colors.white,
                      padding: EdgeInsets.only(right: 8.w),
                      child: TextField(
                          onTap: () {},
                          // padding: EdgeInsets.all(4.w),
                          // cursorHeight: 12.w,
                          controller: searchTextController,
                          textInputAction: TextInputAction.search,
                          keyboardType: TextInputType.text,
                          enabled: false,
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
                                borderRadius: BorderRadius.all(28.rdus),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.all(28.rdus),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.all(28.rdus),
                              ),
                              contentPadding: EdgeInsets.only(
                                  top: 10.w,
                                  left: 16.w,
                                  bottom: 10.w,
                                  right: 16.w),
                              hintText: "请输入搜索词",
                              hintStyle:
                                  TextStyle(color: aFF666666, fontSize: 12.sp),
                              prefixIconConstraints: BoxConstraints(
                                  maxWidth: 30.w, maxHeight: 14.w),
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
                                )),
                              ),
                              suffixIconConstraints: BoxConstraints(
                                  maxWidth: 60.w, maxHeight: 32.w)),
                          onSubmitted: (text) {}),
                    ),
                  ),
                  businessOrgDatail.userId == globalUserData!.id
                      ? Button(
                          debouncedOn: false,
                          onPressed: () {
                            pushWidget(MemberManagementPage(
                              orgId: businessOrgDatail.id,
                              orgName: businessOrgDatail.orgName,
                            ));
                          },
                          child: Container(
                            margin: EdgeInsets.only(
                              left: 12.w,
                            ),
                            padding: EdgeInsets.only(
                                left: 12.w, top: 4.w, right: 12.w, bottom: 4.w),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: aFFB19689, width: 1.w),
                            ),
                            child: Text(
                              "成员管理",
                              style:
                                  TextStyle(fontSize: 13.sp, color: aFFBB937A),
                            ),
                          ),
                        )
                      : SizedBox()
                ],
              ),
              Container(
                margin: EdgeInsets.only(top: 10.w),
                child: Wrap(
                  // direction: Axis.vertical,
                  spacing: 12.w,
                  runSpacing: 10.w,
                  children: getBusinessOrgMemberWidgetList(),
                ),
              ),
              Container(
                alignment: Alignment.center,
                width: double.infinity,
                margin: EdgeInsets.only(top: 31.w, bottom: 12.w),
                child: businessOrgMemberList.length > 10
                    ? Text(
                        "查看更多群成员  >",
                        maxLines: 1,
                        style: TextStyle(fontSize: 10.sp, color: aFF686A75),
                      )
                    : SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    if (currentIndex.value == 2) {
      if (informationItemList.isEmpty) {
        return SliverToBoxAdapter(
          child: Container(
            height: 400.w,
            alignment: Alignment.center,
            child: Text(
              "尚未编辑内容介绍",
              style: TextStyle(
                color: aFFBB937A,
              ),
            ),
          ),
        );
      }
      return SliverPadding(
        padding: EdgeInsets.only(
          left: 12.w,
          right: 12.w,
        ),
        sliver: SliverList(
          delegate:
              SliverChildBuilderDelegate((BuildContext context, int index) {
            InformationItem item = informationItemList[index];
            // List<String> photos = item.photos.split(",");

            return Button(
              onPressed: () {
                pushWidget(ConsultationDetailPage(
                  consultationID: item.id,
                ));
              },
              child: Container(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      // width: 52.w,
                      margin: EdgeInsets.only(top: 14.w),
                      child: Container(
                        width: double.infinity,
                        child: Text(
                          item.title,
                          strutStyle: const StrutStyle(forceStrutHeight: true),
                          style: TextStyle(fontSize: 14.sp, color: aFF333333),
                        ),
                      ),
                    ),
                    getImageWidget(item),
                    Container(
                      margin: EdgeInsets.only(left: 6.w, top: 16.w, right: 4.w),
                      child: getInformationButtonItems(item),
                    ),
                  ],
                ),
              ),
            );
          }, childCount: informationItemList.length),
        ),
      );
    }
    if (currentIndex.value == 3) {
      return SliverToBoxAdapter(
        child: Container(
          alignment: Alignment.center,
          height: 600.w,
          // child: const Text(
          //   "敬请期待",
          //   style: TextStyle(color: aFFE5E5E5),
          // ),
          child: RtcRoom(
            channelId: businessOrgDatail.userId,
          ),
        ),
      );
    }
  }

  getInformationButtonItems(InformationItem informationItem) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(top: 2.w, bottom: 6.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                  child: Text(
                informationItem.createdAt.ymdhm,
                style: TextStyle(color: aFF999999, fontSize: 10.sp),
              )),
              SizedBox(
                width: 80.w,
                child: Row(
                  children: [
                    Image.asset("seeNum.png".imgAssts, width: 19.w),
                    Container(
                      margin: EdgeInsets.only(left: 8.w),
                      child: Text(
                        informationItem.view.toString(),
                        style: TextStyle(color: aFF999999, fontSize: 10.sp),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                width: 80.w,
                child: Row(
                  children: [
                    Container(
                      child: Button(
                        onPressed: () async {
                          if (informationItem.isLike) {
                            var response = await NetWork.postWithTokenHttp(
                                Api.mediaUnlikeNews,
                                {"mediaId": informationItem.id});
                            if (response["code"] == 1) {
                              informationItem.isLike = false;
                              informationItem.likes--;
                              setState(() {});
                            }
                          } else {
                            var response = await NetWork.postWithTokenHttp(
                                Api.mediaLikeNews,
                                {"mediaId": informationItem.id});
                            if (response["code"] == 1) {
                              informationItem.isLike = true;
                              informationItem.likes++;
                              setState(() {});
                              putWidget(SVGAAnimationPlayerPage(
                                svgaFilePath: "assets/svga/点心.svga",
                              ));
                            }
                          }
                        },
                        child: Image.asset(
                          "like.png".imgAssts,
                          width: 17.w,
                          color: informationItem.isLike ? null : Colors.grey,
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 8.w),
                      child: Text(
                        informationItem.likes.toString(),
                        style: TextStyle(color: aFF999999, fontSize: 10.sp),
                      ),
                    )
                  ],
                ),
              ),
              // Text(
              //   informationItem.updatedAt.utcHm,
              //   style: TextStyle(color: aFF999999, fontSize: 10.sp),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  getBusinessOrgMemberWidgetList() {
    List<Widget> memberWidgetList = [];
    int length =
        businessOrgMemberList.length < 11 ? businessOrgMemberList.length : 10;
    for (var i = 0; i < length; i++) {
      BusinessOrgMember member = businessOrgMemberList[i];
      memberWidgetList.add(Column(
        children: <Widget>[
          UserAvatarWidget(
            avatar: member.avatar.imgURL,
            userId: member.userId,
            size: Size(60.w, 60.w),
            isJumping: businessOrgDatail.isAllow,
            tostText: "只允许群成员或结盟群成员访问",
          ),
          Container(
            margin: EdgeInsets.only(top: 4.w),
            child: Text(
              member.username,
              maxLines: 1,
              style: TextStyle(fontSize: 12.sp, color: aFF333333),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 2.w),
            child: Text(
              member.zhiwu.isEmpty
                  ? member.level == 9
                      ? "群主"
                      : member.level == 8
                          ? "管理员"
                          : "会员"
                  : member.zhiwu,
              maxLines: 1,
              style: TextStyle(fontSize: 10.sp, color: aFF333333),
            ),
          ),
        ],
      ));
    }
    return memberWidgetList;
  }
}

getTeamMember() {
  List<Widget> teamMembers = [
    Container(
      child: Row(
        children: [
          Button(
            child: Row(
              children: [],
            ),
          )
        ],
      ),
    )
  ];
}

getImageWidget(InformationItem informationItem) {
  if (informationItem.video.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3.w),
      child: SizedBox(
        height: 273.w,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3.w),
          child: VideoPlayerWidget(
            playPath: informationItem.video.videoURL,
          ),
        ),
      ),
    );
  }
  if (informationItem.photos.isEmpty) {
    final doc =
        quillprefix.Document.fromJson(jsonDecode(informationItem.content));

    return Container(
      // constraints: BoxConstraints(maxHeight: 273.w),
      color: Colors.white,
      child: quillprefix.QuillEditor(
        controller: quillprefix.QuillController(
            document: doc, selection: const TextSelection.collapsed(offset: 0)),
        scrollController: ScrollController(),
        scrollable: false,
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
    List<String> photos = informationItem.photos.split(",");
    List<Widget> rowList = [];
    double imageWidth = 320.w;
    double imageHeight = 180.w;

    if (photos.length == 2) {
      imageWidth = 159.w;
      imageHeight = 89.w;
    } else if (photos.length == 3) {
      imageWidth = 105.w;
      imageHeight = 60.w;
    }
    for (var element in photos) {
      rowList.add(
        Expanded(
          child: Container(
            width: imageWidth,
            height: imageHeight,
            margin: EdgeInsets.all(4.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3.w),
              child: CachedNetworkImage(
                imageUrl: element.imgURL,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      // constraints: BoxConstraints(maxHeight: 273.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: rowList,
      ),
    );
  }
}
