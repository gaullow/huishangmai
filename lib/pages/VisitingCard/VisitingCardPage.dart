import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/common/SVGAAnimationPlayer/SVGAAnimationPlayerPage.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/discuss_photo_list.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:hsm/model/CommenEnumTypes.dart';
import 'package:hsm/model/CreatCardProductModel.dart';
import 'package:hsm/model/DynamicListResponse.dart';
import 'package:hsm/model/VisitingCardResponse.dart';
import 'package:hsm/pages/Opportunity/OpportunityCommentPage.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'dart:math' as math;

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'CardProductSettingPage.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import 'CardVisitoListPage.dart';

class VisitingCardPage extends StatefulWidget {
  final String? userId;
  final String? code;
  const VisitingCardPage({Key? key, this.userId, this.code}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  VisitingCardPageState createState() {
    VisitingCardPageState state = VisitingCardPageState();
// state.isShowLoading = false;
    return state;
  }
}

class VisitingCardPageState extends BaseState<VisitingCardPage> {
  VisitingCard? visitingCard;
  int current = 1;
  int pageSize = 10;

  int cardVisitorcurrent = 1;
  int cardVisitorpageSize = 20;

  var isOpen = false.obs;
  List<BusinessOrg> businessOrgList = [];
  int businessOrgListTotal = 0;
  final RefreshController refreshController = RefreshController();
  var currentIndex = 0.obs;
  RxList<DynamicListItem> dynamicListItemList = RxList<DynamicListItem>();
  late TextEditingController searchTextController = TextEditingController();
  List<CreatCardProductModel> creatCardProductList = [];

  List<CardVisitor> cardVisitorList = [];

  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();
  var cardVisitorNum = 0.obs;
  String complaintText = '';

  var quillEditorMaxScrollExtent = 400.0.obs;

  @override
  void initData() {
    getVisitingCardData();
  }

  getVisitingCardData([bool upDate = false]) async {
    var response = globalUserData?.isCard == false
        ? await NetWork.getWithTokenHttp(Api.businessCardPlatform)
        : await NetWork.getWithTokenHttp(
            widget.userId == null && widget.code == null
                ? Api.businessCardDetail
                : Api.viewCard,
            widget.userId == null && widget.code == null
                ? null
                : {
                    (widget.code == null ? "userId" : "code"):
                        (widget.userId ?? widget.code)
                  });
    if (response["code"] == 1) {
      VisitingCardResponse res = VisitingCardResponse.fromMap(response);
      visitingCard = res.data;
    }
    await getCardVisitor();
    await getBusinessOrgMyjoin();

    dismissLoading();
  }

  getBusinessOrgMyjoin([bool isNew = true]) async {
    if (isNew) {
      current = 1;
      businessOrgList.clear();
    }
    var response = await NetWork.getHttp(Api.businessOrgMyresource, {
      "current": current,
      "pageSize": pageSize,
      "userId": widget.userId == null ? visitingCard?.userId : widget.userId
    });

    if (response["code"] == 1) {
      BusinessOrgListResponse res = BusinessOrgListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        businessOrgList.addAll(res.data);
        current++;
        refreshController.loadComplete();
        businessOrgListTotal = res.total;
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
      if (!isShowLoading) {
        setState(() {});
      }
    }
  }

  ///到访人数
  getCardVisitor() async {
    var response = await NetWork.getHttp(Api.userMyvisito, {
      "current": cardVisitorcurrent,
      "pageSize": cardVisitorpageSize,
      "userId": widget.userId == null ? visitingCard?.userId : widget.userId
    });

    if (response["code"] == 1) {
      CardVisitorResponse res = CardVisitorResponse.fromMap(response);
      cardVisitorList.addAll(res.data);
      cardVisitorNum.value = res.total;
    }
  }

  getDynamicData([bool upDate = true]) async {
    if (upDate) {
      current = 1;
    }
    var response = globalUserData?.isCard == false
        ? await NetWork.getWithTokenHttp(
            widget.userId == null
                ? Api.publishDynamicList
                : Api.mediaDynamicList,
            widget.userId == null
                ? {"payStatus": "pay_paid已支付"}
                : {
                    "current": current,
                    "pageSize": pageSize,
                    "userId": visitingCard?.userId
                  })
        : await NetWork.getWithTokenHttp(Api.mediaDynamicList, {
            "current": current,
            "pageSize": pageSize,
            "userId": visitingCard?.userId
          });
    if (response["code"] == 1) {
      DynamicListResponse res = DynamicListResponse.fromMap(response);
      if (upDate) {
        dynamicListItemList.clear();
      }
      dynamicListItemList.addAll(res.data);
    }
  }

  _onComplaint(String id) async {
    Get.defaultDialog(
      title: "请填写投诉内容",
      textConfirm: "确定",
      textCancel: "取消",
      onConfirm: () async {
        if (complaintText.length > 0) {
          var response = await NetWork.postWithTokenHttp(
              Api.complaintDynamic, {"mediaId": id, "content": complaintText});

          if (response["code"] == 1) {
            showToast("投诉成功");
          }
          popWidget();
        }
      },
      content: TextField(
          // padding: EdgeInsets.all(4.w),
          // cursorHeight: 12.w,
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
            hintText: "请填写投诉内容",
            hintStyle: TextStyle(color: aFF666666, fontSize: 12.sp),
          ),
          onChanged: (text) {
            complaintText = text;
          }),
    );
  }

  getCardProduct() async {
    creatCardProductList.clear();
    var response = await NetWork.getWithTokenHttp(
        Api.cardProductList, {"cardId": visitingCard?.id});
    if (response["code"] == 1) {
      CreatCardProductResponse res = CreatCardProductResponse.fromMap(response);
      creatCardProductList.addAll(res.data);
    }
    setState(() {});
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
          "名片",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
        leading: widget.userId != null || widget.code != null
            ? Builder(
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
              )
            : null,
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            getUserWidget(),
            getHeadWidget(),
            getMyAssets(),
            getVisitWidget(),
            getButtonList(),
            getExtendWidget(),
            getCommodityGridView(),
          ],
        ),
      ),
    );
  }

  getUserWidget() {
    return SliverPadding(
      padding: EdgeInsets.only(
        left: 15.w,
        right: 15.w,
      ),
      sliver: SliverToBoxAdapter(
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 346 / 151,
              child: Container(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.w),
                  child: CachedNetworkImage(
                    imageUrl:
                        visitingCard == null || visitingCard!.muban.isEmpty
                            ? "${imageURL}image/rc-upload-1680251447480-26"
                            : visitingCard!.muban.imgURL,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
              ),
            ),
            if (visitingCard!.isMuban == true)
              Positioned(
                top: 16.w,
                left: 16.w,
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl:
                        visitingCard == null || visitingCard!.avatar.isEmpty
                            ? "${imageURL}image/VisitingCardUserIcon.png"
                            : visitingCard!.avatar.imgURL,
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
              ),
            if (visitingCard!.isMuban == true)
              Positioned(
                top: 57.w,
                left: 108.w,
                child: SizedBox(
                  width: 66.w,
                  child: getNameWidget(
                    visitingCard == null || visitingCard!.username.isEmpty
                        ? "陈伟"
                        : visitingCard!.username,
                  ),
                ),
              ),
            if (visitingCard!.isMuban == true)
              Positioned(
                top: 61.w,
                left: 201.w,
                child: Text(
                  visitingCard == null || visitingCard!.zhiwei.isEmpty
                      ? "客户经理"
                      : visitingCard!.zhiwei,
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
                      fontSize: 11.sp,
                      color: visitingCard == null || visitingCard!.color.isEmpty
                          ? Colors.white
                          : visitingCard!.color.toColor,
                      fontWeight: FontWeight.w600),
                ),
              ),
            if (visitingCard!.isMuban == true)
              Positioned(
                bottom: 26.w,
                left: 0.w,
                right: 0.w,
                child: Text(
                  visitingCard == null || visitingCard!.companyName.isEmpty
                      ? "杭州会商脉网络技术有限公司"
                      : visitingCard!.companyName,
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
                      color: visitingCard == null || visitingCard!.color.isEmpty
                          ? Colors.white
                          : visitingCard!.color.toColor,
                      fontWeight: FontWeight.w600),
                ),
              )
          ],
        ),
      ),
    );
  }

  getNameWidget(String name) {
    List<Widget> textWidgetList = [];
    var listname = name.split("");
    for (var element in listname) {
      textWidgetList.add(Text(element,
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
              color: visitingCard == null || visitingCard!.color.isEmpty
                  ? Colors.white
                  : visitingCard!.color.toColor,
              fontWeight: FontWeight.w600)));
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: textWidgetList,
    );
  }

  getHeadWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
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
                        if (visitingCard == null) {
                          showToast("请创建名片");
                          return;
                        }
                        if (visitingCard?.userId == globalUserData?.id) {
                          showToast("这是自己的名片");
                          return;
                        }
                        final conversationID = "c2c_${visitingCard!.code}";
                        final res = await _sdkInstance
                            .getConversationManager()
                            .getConversation(conversationID: conversationID);
                        if (res.code == 0) {
                          final conversation = V2TimConversation(
                              type: 1,
                              faceUrl: visitingCard?.avatar.imgURL,
                              showName: visitingCard?.username,
                              userID: visitingCard!.code,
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
                      if (visitingCard == null) {
                        showToast("请创建名片");
                        return;
                      }

                      Clipboard.setData(
                          ClipboardData(text: visitingCard!.phone));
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
                      if (visitingCard == null) {
                        showToast("请创建名片");
                        return;
                      }
                      if (visitingCard!.wxcode.isEmpty) {
                        showToast("没有找到微信号");
                      } else {
                        Clipboard.setData(
                            ClipboardData(text: visitingCard!.wxcode));
                        showToast("复制完成");
                      }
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
                    onPressed: () {
                      if (visitingCard == null) {
                        showToast("请创建名片");
                        return;
                      }
                      // pushWidget(const CreatOrgVisitingCardPage());
                      Clipboard.setData(ClipboardData(
                          text: visitingCard!.province +
                              visitingCard!.city +
                              visitingCard!.area +
                              visitingCard!.address));
                      showToast("复制完成");
                    },
                    icon: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Image.asset(
                          "fzdz.png".imgAssts,
                          width: 40.w,
                          height: 40.w,
                        ),
                        Text(
                          "复制地址",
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
                      "pagetype": "card",
                      "id": visitingCard!.userId
                    }).encodeBase64;
                    Get.bottomSheet(ShareView(
                      title: visitingCard!.username,
                      content: visitingCard!.companyName,
                      image: visitingCard!.avatar.imgURL,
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
                            "分享名片",
                            style: TextStyle(
                                fontSize: 16.sp,
                                color: aFF333333,
                                fontWeight: FontWeight.w600),
                          ),
                          Text(
                            "让更多人了解你",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      )),
                ),
                Button(
                  onPressed: () async {
                    var response = await NetWork.postWithTokenHttp(
                        Api.friendApprove, {"friendId": visitingCard?.userId});
                    if (response["code"] == 1) {
                      showToast("已申请请等待对方审核");
                    }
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
                          "交换名片",
                          style: TextStyle(
                              fontSize: 16.sp,
                              color: aFF333333,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "点击申请好友",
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
                          visitingCard!.isLike ? Api.cardUnlike : Api.cardLike,
                          {"cardId": visitingCard?.id});
                      if (response["code"] == 1) {
                        visitingCard!.isLike = !visitingCard!.isLike;
                        if (visitingCard!.isLike) {
                          visitingCard!.likes++;
                        } else {
                          visitingCard!.likes--;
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
                              showBadge: visitingCard!.likes > 0,
                              badgeContent: Text(
                                visitingCard!.likes.toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 8.w),
                              ),
                              child: ImageIcon(
                                "zan.png".asstsImg,
                                size: 20.w,
                                color: visitingCard!.isLike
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
                                (visitingCard!.memberVerify
                                        ? "renzheng.png"
                                        : "renzhenggrey.png")
                                    .imgAssts,
                                width: 20.w,
                                height: 20.w),
                          ),
                          Text(
                            visitingCard!.memberVerify ? "已认证" : "未认证",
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
                          visitingCard!.isCollect
                              ? Api.userUncollect
                              : Api.userCollect,
                          {"collectId": visitingCard?.userId});
                      if (response["code"] == 1) {
                        visitingCard!.isCollect = !visitingCard!.isCollect;
                        if (visitingCard!.isCollect) {
                          visitingCard!.collect++;
                        } else {
                          visitingCard!.collect--;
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
                              showBadge: visitingCard!.collect > 0,
                              badgeContent: Text(
                                visitingCard!.collect.toString(),
                                style: TextStyle(
                                    color: Colors.white, fontSize: 8.w),
                              ),
                              child: ImageIcon(
                                "star.png".asstsImg,
                                size: 20.w,
                                color: visitingCard!.isCollect
                                    ? aFFBB937A
                                    : Colors.grey,
                              ),
                            ),
                          ),
                          Text(
                            visitingCard!.isCollect ? "已收藏" : "收藏",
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
                      "我的资源",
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
    return businessOrgList.isEmpty
        ? SliverToBoxAdapter()
        : SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  if (index >= businessOrgList.length) {
                    return Button(
                      onPressed: () {
                        getBusinessOrgMyjoin(false);
                      },
                      child: Container(
                        margin: EdgeInsets.only(top: 12.w),
                        child: Text("点击加载更多",
                            style: TextStyle(
                                color: aFFBB937A,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600)),
                      ),
                    );
                  }
                  BusinessOrg org = businessOrgList[index];
                  return Button(
                    onPressed: () {
                      pushWidget(OrgDetailPage(
                        orgId: org.id,
                      ));
                    },
                    child: Container(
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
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
                                          child: Container(
                                            alignment: Alignment.center,
                                            padding:
                                                EdgeInsets.only(bottom: 2.w),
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
                                      margin: EdgeInsets.only(
                                          top: 8.w, bottom: 9.w),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin: EdgeInsets.only(right: 2.w),
                                            alignment: Alignment.center,
                                            width: 26.w,
                                            decoration: BoxDecoration(
                                              color: org.orgKind ==
                                                      OrgKindType.official
                                                  ? aFFBB937A
                                                  : Colors.white,
                                              borderRadius:
                                                  const BorderRadius.all(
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
                childCount: businessOrgList.length < 4
                    ? businessOrgList.length
                    : (isOpen.value
                        ? (businessOrgList.length == businessOrgListTotal
                            ? businessOrgListTotal
                            : businessOrgList.length + 1)
                        : 3),
              ),
            ),
          );
  }

  getVisitWidget() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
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
                    if (widget.userId == null && widget.code == null) {
                      pushWidget(CardVisitoListPage(
                          userId: widget.userId == null
                              ? visitingCard?.userId
                              : widget.userId));
                    } else {
                      showToast("只允许名片主查看访客信息");
                    }
                  },
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: 4.w),
                        child: Obx(
                          () => Text(
                            "${cardVisitorNum.value}人",
                            style: TextStyle(
                                color: aFFB19689,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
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
          Obx(() => cardVisitorNum.value > 0
              ? Container(
                  padding: EdgeInsets.only(
                      left: 12.w, right: 12.w, top: 8.w, bottom: 8.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: getCardVisitoWidgetList(),
                  ),
                )
              : SizedBox(
                  height: 65.w,
                )),
        ],
      ),
    );
  }

  getCardVisitoWidgetList() {
    List<Widget> cardVisitorWidgetList = [];
    for (var element in cardVisitorList) {
      cardVisitorWidgetList.add(
        Container(
          margin: EdgeInsets.only(right: 4.w),
          child: Column(
            children: <Widget>[
              ClipOval(
                child: UserAvatarWidget(
                  size: Size(36.w, 36.w),
                  avatar: element.avatar.imgURL,
                  userId: element.id,
                  isJumping: (widget.userId == null && widget.code == null) ||
                      (widget.code == globalUserData?.code) ||
                      (widget.userId == globalUserData?.id),
                  tostText: "只允许名片主查看访客信息",
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 2.w),
                child: Text(
                  element.username,
                  maxLines: 1,
                  style: TextStyle(fontSize: 10.sp, color: aFF333333),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return cardVisitorWidgetList;
  }

  getButtonList() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: MySliverDelegate(
        minHeight: 35.w,
        maxHeight: 35.w,
        child: Container(
          decoration: BoxDecoration(
            // color: aFFE5E5E5,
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
                      decoration: BoxDecoration(
                        color:
                            currentIndex.value == 0 ? aFFBB937A : Colors.white,
                        border: Border(
                          right: BorderSide(width: 1.w, color: aFFB19689),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "我的介绍",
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
                      getCardProduct();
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
                        "产品服务",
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
                      getDynamicData();
                      currentIndex.value = 2;
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(width: 1.w, color: aFFB19689),
                        ),
                        color:
                            currentIndex.value == 2 ? aFFBB937A : Colors.white,
                      ),
                      child: Text(
                        "我的动态",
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
                          "商业元宇宙",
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
      if (visitingCard?.content == null || visitingCard!.content.isEmpty) {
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
      if (visitingCard?.content != null && visitingCard!.content.isNotEmpty) {
        List? documentList = jsonDecode(visitingCard!.content);
        doc = quillprefix.Document.fromJson(
            documentList ?? [visitingCard!.content]);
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
                if (visitingCard!.video.isNotEmpty)
                  Stack(
                    children: [
                      /// 图片在Stack最底层
                      CachedNetworkImage(
                        imageUrl: visitingCard!.video.videoImg,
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
                              playPath: visitingCard!.video.videoURL,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                if (doc != null)
                  Container(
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
                        //重新构建
                        // setState(() {
                        //   _progress ='${(progress*100).toInt()}%';
                        // });
                        print(
                            "BottomEdge: ${notification.metrics.extentAfter == 0}");
                        return false; //return true; //放开此行注释后，进度条将失效
                      },
                      child: quillprefix.QuillEditor(
                        controller: quillprefix.QuillController(
                            document: doc,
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
              ],
            ),
          ),
        )),
      );
    }
    if (currentIndex.value == 1) {
      return SliverPersistentHeader(
        pinned: true,
        delegate: MySliverDelegate(
          minHeight: 88.w,
          maxHeight: 88.w,
          child: Container(
            margin: EdgeInsets.only(top: 4.w),
            color: Colors.white,
            padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.w),
            child: Column(
              children: <Widget>[
                Container(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${visitingCard == null || visitingCard!.username.isEmpty ? "陈 伟" : visitingCard!.username}的商城",
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: aFF333333,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      visitingCard?.userId == globalUserData!.id
                          ? Button(
                              onPressed: () {
                                pushWidget(CardProductSettingPage(
                                  cardId: visitingCard!.id,
                                ));
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.settings_outlined,
                                    size: 16.w,
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(left: 4),
                                    child: Text(
                                      "设置",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: aFF333333,
                                      ),
                                    ),
                                  )
                                ],
                              ))
                          : Container(),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(top: 8.w),
                  child: TextField(
                      controller: searchTextController,
                      textInputAction: TextInputAction.search,
                      keyboardType: TextInputType.text,
                      style: TextStyle(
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
                              top: 10.w, left: 8.w, bottom: 10.w),
                          hintText: "输入商品关键词搜索",
                          hintStyle:
                              TextStyle(color: aFF666666, fontSize: 12.sp),
                          prefixIconConstraints:
                              BoxConstraints(maxWidth: 44.w, maxHeight: 32.w),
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
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          suffixIconConstraints:
                              BoxConstraints(maxWidth: 44.w, maxHeight: 32.w)),
                      onSubmitted: (text) {}),
                ),
                Container(
                  height: 0.5.w,
                  color: aFFF1F1F1,
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (currentIndex.value == 2) {
      if (dynamicListItemList.isEmpty) {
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
        padding: EdgeInsets.only(bottom: 20.w),
        sliver: SliverList(
          delegate:
              SliverChildBuilderDelegate((BuildContext context, int index) {
            DynamicListItem item = dynamicListItemList[index];
            List<String> photos = item.photos.split(",");

            return Container(
              constraints: dynamicListItemList.length == 1
                  ? BoxConstraints(minHeight: 400.w)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    // width: 52.w,
                    margin: EdgeInsets.only(left: 10.w, top: 14.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          child: Text.rich(TextSpan(
                              text:
                                  item.createdAt.day.toString().padLeft(2, "0"),
                              style:
                                  TextStyle(fontSize: 24.sp, color: aFF333333),
                              children: [
                                TextSpan(
                                  text: item.createdAt.month.toString() + "月",
                                  style: TextStyle(
                                      fontSize: 12.sp, color: aFF333333),
                                ),
                              ])),
                        ),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.only(left: 14.w),
                            width: double.infinity,
                            child: Text(
                              item.content,
                              strutStyle:
                                  const StrutStyle(forceStrutHeight: true),
                              style:
                                  TextStyle(fontSize: 14.sp, color: aFF333333),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  photos.isEmpty
                      ? const SizedBox()
                      : (photos.length == 1
                          ? Container(
                              margin: EdgeInsets.only(
                                  left: 80.w, right: 20.w, top: 14.w),
                              constraints: BoxConstraints(
                                  maxWidth: 320.w, maxHeight: 180.w),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  animationPush(DiscussPhotoList(photos, 0,
                                      id: index.toString()));
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(3.w),
                                  child: Hero(
                                    tag: photos.first + index.toString(),
                                    child: CachedNetworkImage(
                                      fit: BoxFit.cover,
                                      width: 320.w,
                                      height: 180.w,
                                      imageUrl: photos.first.imgURL,
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              margin: EdgeInsets.only(
                                  left: 76.w, right: 20.w, top: 14.w),
                              child: Wrap(
                                spacing: 2.w,
                                runSpacing: 2.w,
                                children: getImageWidgetList(photos, index),
                              ),
                            )),
                  Container(
                    margin: EdgeInsets.only(left: 80.w, right: 20.w, top: 14.w),
                    decoration: BoxDecoration(
                        color: aFFF7F7F7,
                        borderRadius: BorderRadius.all(3.w.rdus)),
                    child: Row(
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.w),
                          child: Button(
                            onPressed: () async {
                              if (!item.isLike) {
                                var response = await NetWork.postWithTokenHttp(
                                    Api.mediaLikeDynamic, {"mediaId": item.id});
                                if (response["code"] == 1) {
                                  item.isLike = true;
                                  item.likes++;
                                  setState(() {});
                                  putWidget(SVGAAnimationPlayerPage(
                                    svgaFilePath: "assets/svga/点心.svga",
                                  ));
                                }
                              } else {
                                var response = await NetWork.postWithTokenHttp(
                                    Api.mediaUnlikeDynamic,
                                    {"mediaId": item.id});
                                if (response["code"] == 1) {
                                  item.isLike = false;
                                  item.likes--;
                                  setState(() {});
                                }
                              }
                            },
                            child: ImageIcon(
                              "like.png".asstsImg,
                              size: 21.w,
                              color: item.isLike ? aFFF52929 : Colors.grey,
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          child: Text(
                            "${item.likes}",
                            style: TextStyle(color: aFF333333, fontSize: 12.sp),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 34.w),
                          child: Button(
                            onPressed: item.isViewed == true
                                ? null
                                : () async {
                                    var response =
                                        await NetWork.postWithTokenHttp(
                                            Api.viewMediaDynamic,
                                            {"mediaId": item.id});
                                    if (response["code"] == 1) {
                                      putWidget(SVGAAnimationPlayerPage(
                                        svgaFilePath: "assets/svga/红包.svga",
                                        sondeFilePath: "sond/shouqian.mp3",
                                      ));
                                      item.isViewed = true;
                                      item.view = item.view + 1;
                                      setState(() {});
                                    }
                                  },
                            child: Image.asset(
                                item.isViewed
                                    ? "hongbaojieshu.png".imgAssts
                                    : "hongbao.png".imgAssts,
                                width: 31.w,
                                height: 31.w),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          child: Text(
                            "${item.pubQuantity - item.view}",
                            style: TextStyle(color: aFF333333, fontSize: 12.sp),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.only(right: 24.w),
                            alignment: Alignment.centerRight,
                            // child: visitingCard?.userId == globalUserData?.id
                            //     ? Button(
                            //       onPressed: (){

                            //       },
                            //         child: Text(
                            //           "删除",
                            //           style: TextStyle(
                            //               fontSize: 12.w, color: aFF43A4AB),
                            //         ),
                            //       )
                            //     : SizedBox(),
                          ),
                        ),
                        SizedBox(
                          height: 24.w,
                          child: PopupMenuButton(
                            iconSize: 14.w,
                            itemBuilder: (BuildContext context) {
                              return [
                                if (globa_isShow)
                                  PopupMenuItem(
                                    child: Text("评论"),
                                    value: 1,
                                  ),
                                PopupMenuItem(
                                    child: Text(item.isCollect ? "已收藏" : "收藏"),
                                    value: 2),
                                PopupMenuItem(
                                  child: Text("投诉"),
                                  value: 3,
                                ),
                              ];
                            },
                            icon: Icon(
                              Icons.more_horiz,
                              color: Colors.grey,
                            ),
                            onSelected: (int object) async {
                              if (object == 1) {
                                pushWidget(OpportunityCommentPage(
                                  mediaId: item.id,
                                  mediaType: 'dynamic',
                                ));
                              } else if (object == 2) {
                                if (item.isCollect) {
                                  showToast("已收藏");
                                } else {
                                  var response =
                                      await NetWork.postWithTokenHttp(
                                          Api.mediaCollectDynamic,
                                          {"mediaId": item.id});
                                  if (response["code"] == 1) {
                                    showToast("收藏成功");
                                  }
                                }
                              } else if (object == 3) {
                                _onComplaint(item.id);
                              }
                              print(object);
                            },
                            onCanceled: () {
                              print("canceled");
                            },
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          }, childCount: dynamicListItemList.length),
        ),
      );
    }
    if (currentIndex.value == 3) {
      return SliverToBoxAdapter(
        child: Container(
          alignment: Alignment.center,
          child: Image.asset(
            "yyz.jpg".imgAssts,
            fit: BoxFit.fitWidth,
          ),
        ),
      );
    }
  }

  getImageWidgetList(List<String> photos, int index) {
    List<Widget> widgetList = [];
    for (int i = 0; i < photos.length; i++) {
      String element = photos[i];
      widgetList.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            animationPush(DiscussPhotoList(photos, i, id: index.toString()));
          },
          child: Hero(
            tag: element + index.toString(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3.w),
              child: CachedNetworkImage(
                imageUrl: element.imgURL,
                fit: BoxFit.fitWidth,
                width: 90.w,
                height: 90.w,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
        ),
      );
    }

    return widgetList;
  }

  getCommodityGridView() {
    if (currentIndex.value == 1) {
      if (creatCardProductList.isEmpty) {
        return SliverToBoxAdapter(
          child: Container(
            height: 400.w,
            alignment: Alignment.center,
            child: Text(
              "尚未添加服务",
              style: TextStyle(
                color: aFFBB937A,
              ),
            ),
          ),
        );
      }
      return SliverPadding(
        padding:
            EdgeInsets.only(left: 12.w, right: 12.w, top: 8.w, bottom: 24.w),
        sliver: SliverGrid.builder(
            itemCount: creatCardProductList.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8.w,
              crossAxisSpacing: 8.w,
              childAspectRatio: 1 / 1.58,
            ),
            itemBuilder: itemBuilder),
      );
    }
    return SliverToBoxAdapter();
  }

  Widget? itemBuilder(BuildContext context, int index) {
    CreatCardProductModel model = creatCardProductList[index];
    return Container(
      color: aFF8F8F8F,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            child: AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: model.image!.imgURL,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4.w),
            child: Text(
              model.name!,
              maxLines: 1,
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            height: 30.w,
            child: Text(
              model.style!,
              maxLines: 2,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12.sp,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4.w),
            child: Text(
              "现价: " + model.retailPrice!.toStringAsFixed(2),
              style: TextStyle(
                  color: Colors.red,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4.w),
            child: Text(
              "原价: " + model.originalPrice!.toStringAsFixed(2),
              style: TextStyle(
                color: Colors.grey,
                fontSize: 9.sp,
                decoration: TextDecoration.lineThrough,
                decorationColor: Colors.grey,
              ),
            ),
          )
        ],
      ),
    );
  }
}
