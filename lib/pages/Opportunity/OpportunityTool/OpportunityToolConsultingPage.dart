import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/model/ToolConsultListResponse.dart';
import 'package:hsm/pages/Opportunity/OpportunityCommentPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityTool/OpportunityToolConsultingEnterPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class OpportunityToolConsultingPage extends StatefulWidget {
  const OpportunityToolConsultingPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolConsultingPageState createState() {
    OpportunityToolConsultingPageState state =
        OpportunityToolConsultingPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolConsultingPageState
    extends BaseState<OpportunityToolConsultingPage> {
  final RefreshController refreshController = RefreshController();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();

  int current = 1;
  int pageSize = 20;
  List<ToolConsultDetail> toolConsultList = [];
  var selectType = "全部".obs;
  late TextEditingController searchTextController = TextEditingController();

  getToolConsultList([bool isNew = false]) async {
    if (isNew) {
      current = 1;
      toolConsultList.clear();
    }
    int type = 0;
    if (selectType.value == "免费") {
      type = 2;
    } else if (selectType.value == "收费") {
      type = 1;
    }
    var response = await NetWork.getWithTokenHttp(Api.toolConsultList, {
      "current": current,
      "pageSize": pageSize,
      "search": searchTextController.text,
      "isFree": type
    });
    if (response["code"] == 1) {
      ToolConsultListResponse res = ToolConsultListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        toolConsultList.addAll(res.data);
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
    getToolConsultList(true);
  }

  Widget initView(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    final double bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: "#DAF0EA".toColor,
      body: SmartRefresher(
        controller: refreshController,
        header: WaterDropMaterialHeader(
          color: Colors.white,
          backgroundColor: "#FF36C9C2".toColor,
          distance: 60.w,
        ),
        enablePullDown: true,
        enablePullUp: false,
        onRefresh: () {
          getToolConsultList(true);
        },
        onLoading: () {
          getToolConsultList();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: "#DAF0EA".toColor,
              elevation: 0,
              expandedHeight: 250.0.w,
              centerTitle: true,
              pinned: true,
              floating: true,
              snap: false,
              primary: true,
              title: Text(
                "商务咨询首页",
                style: TextStyle(
                    fontSize: 18.w,
                    color: aFF333333,
                    fontWeight: FontWeight.w600),
              ),
              leading: Container(
                margin: EdgeInsets.only(
                  left: 8.w,
                ),
                child: Button(
                  onPressed: () => popWidget(),
                  child: Text(
                    "< 退出",
                    style: TextStyle(fontSize: 12.w, color: aFF333333),
                  ),
                ),
              ),
              actions: [
                Button(
                  onPressed: () {
                    pushWidget(OpportunityToolConsultingEnterPage());
                  },
                  child: Row(
                    children: [
                      Container(
                        child: Image.asset(
                          "ruzhu.png".imgAssts,
                          width: 16.w,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 5.w, right: 12.w),
                        child: Text(
                          "入驻",
                          style: TextStyle(fontSize: 12.w, color: aFF333333),
                        ),
                      )
                    ],
                  ),
                )
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1,
                      colors: [
                        "#FF36C9C2".toColor,
                        "#FFDAF0EA".toColor,
                      ],
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        margin: EdgeInsets.only(top: 44.w),
                        padding: EdgeInsets.only(
                            left: 16.w,
                            top: topPadding,
                            right: 16.w,
                            bottom: 16.w),
                        child: Image.asset(
                            "OpportunityToolConsultingTop.png".imgAssts),
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                  child: Container(
                    color: "#FFDAF0EA".toColor,
                    padding: EdgeInsets.only(
                        left: 12.w, top: 8.w, right: 12.w, bottom: 8.w),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.only(
                            left: 8.w,
                          ),
                          width: 100.w,
                          height: 28.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(5)),
                            border: Border.all(
                                color: const Color(0xFF33BFA3), width: 0.5),
                            // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton(
                                icon: Padding(
                                  padding: EdgeInsets.only(
                                    right: 8.w,
                                  ),
                                  child: Image.asset(
                                    "arrd.png".imgAssts,
                                    width: 8.w,
                                    height: 8.w,
                                    color: aFF333333,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: "全部",
                                    child: SizedBox(
                                      child: Text("全部",
                                          style: TextStyle(
                                              fontSize: 15.sp,
                                              color: aFF333333)),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: "免费",
                                    child: SizedBox(
                                      child: Text("免费",
                                          style: TextStyle(
                                              fontSize: 15.sp,
                                              color: aFF333333)),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: "收费",
                                    child: SizedBox(
                                      child: Text("收费",
                                          style: TextStyle(
                                              fontSize: 15.sp,
                                              color: aFF333333)),
                                    ),
                                  ),
                                ],
                                hint: Obx(
                                  () => Text(
                                    selectType.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    style: TextStyle(
                                        fontSize: 15.sp, color: aFF333333),
                                  ),
                                ),
                                onChanged: (value) {
                                  selectType.value = value!;
                                  getToolConsultList(true);
                                }),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            alignment: Alignment.center,
                            height: 28.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                  topLeft: 16.w.rdus,
                                  bottomLeft: 16.w.rdus,
                                  bottomRight: 16.w.rdus),
                            ),
                            margin: EdgeInsets.only(
                              left: 44.w,
                            ),
                            child: TextField(
                                controller: searchTextController,
                                textInputAction: TextInputAction.search,
                                keyboardType: TextInputType.text,
                                style: TextStyle(
                                  fontSize: 14.sp,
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
                                    hintText: "名字/行业/特长",
                                    hintStyle: TextStyle(
                                        color: aFF999999, fontSize: 14.sp),
                                    prefixIconConstraints:
                                        const BoxConstraints(maxHeight: 11),
                                    suffixIcon: Button(
                                      onPressed: () {
                                        getToolConsultList(true);
                                      },
                                      child: Container(
                                        margin: EdgeInsets.only(right: 8.w),
                                        child: Image.asset(
                                            "sousuo.png".imgAssts,
                                            width: 14.w,
                                            height: 14.w),
                                      ),
                                    ),
                                    suffixIconConstraints: BoxConstraints(
                                        maxWidth: 22.w, maxHeight: 14.w)),
                                onSubmitted: (text) {
                                  getToolConsultList(true);
                                }),
                          ),
                        )
                      ],
                    ),
                  ),
                  preferredSize: Size(double.infinity, 66.w)),
            ),
            getToolConsultListWidget(),
            SliverToBoxAdapter(
              child: SizedBox(
                height: bottomPadding,
              ),
            )
          ],
        ),
      ),
    );
  }

  getToolConsultListWidget() {
    return SliverPadding(
      padding: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((BuildContext context, int index) {
          ToolConsultDetail item = toolConsultList[index];

          return Container(
            margin: EdgeInsets.only(top: 6.w, bottom: 6.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            padding: EdgeInsets.only(
                left: 16.w, bottom: 12.w, top: 22.w, right: 10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(
                        right: 15.w,
                      ),
                      child: Column(
                        children: <Widget>[
                          Container(
                            child: ClipOval(
                              child: UserAvatarWidget(
                                size: Size(52.w, 52.w),
                                avatar: item.avatar.imgURL,
                                userId: item.userId,
                              ),
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(
                              top: 15.w,
                            ),
                            child: Text(
                              item.fee == 0 ? "免费" : "￥ ${item.fee}",
                              maxLines: 1,
                              style: TextStyle(
                                color: "#FF30B6B1".toColor,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Row(
                                children: [
                                  Container(
                                    margin: EdgeInsets.only(right: 4.w),
                                    child: Text(item.username,
                                        style: TextStyle(
                                            fontSize: 16.sp, color: aFF333333)),
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(left: 2.w),
                                    child: ImageIcon(
                                      "renzheng.png".asstsImg,
                                      size: 12.w,
                                      color: item.isMember
                                          ? "#FF36C9C2".toColor
                                          : Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    item.isMember ? "已认证" : "未认证",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: item.isMember
                                            ? "#FF36C9C2".toColor
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              Container(
                                child: Button(
                                  onPressed: () async {
                                    final conversationID = "c2c_${item.code}";
                                    final res = await _sdkInstance
                                        .getConversationManager()
                                        .getConversation(
                                            conversationID: conversationID);
                                    if (res.code == 0) {
                                      final conversation = V2TimConversation(
                                          type: 1,
                                          showName: item.username,
                                          userID: item.code,
                                          conversationID: conversationID);

                                      pushWidget(
                                        TIMUIKitChat(
                                          customStickerPanel:
                                              renderCustomStickerPanel,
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
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(16)),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: [0.0, 1.0],
                                    colors: [
                                      "#FF37CCC5".toColor,
                                      "#FF2EAFAA".toColor
                                    ],
                                  ),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.only(bottom: 2.w),
                                    width: 54.w,
                                    height: 22.w,
                                    child: Text(
                                      "咨 询",
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 2.w),
                            child: Text(item.companyName,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(
                                    fontSize: 13.sp, color: aFF333333)),
                          ),
                          Container(
                            margin: EdgeInsets.only(top: 2.w),
                            child: Text(
                              item.hangye,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style:
                                  TextStyle(fontSize: 13.sp, color: aFF999999),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(6.w),
                                decoration: BoxDecoration(
                                  color: "#FFF7F7F7".toColor,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(3)),
                                ),
                                child: Text(
                                  item.speciality1,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 4.w),
                                padding: EdgeInsets.all(6.w),
                                decoration: BoxDecoration(
                                  color: "#FFF7F7F7".toColor,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(3)),
                                ),
                                child: Text(
                                  item.speciality2,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  margin: EdgeInsets.only(top: 21.w, left: 12.w),
                  child: Row(
                    children: [
                      Container(
                        width: 80.w,
                        child: Button(
                          onPressed: () async {
                            if (!item.isLike) {
                              var response = await NetWork.postWithTokenHttp(
                                  Api.toolConsultLike, {"consultId": item.id});
                              if (response["code"] == 1) {
                                item.isLike = true;
                                item.likes++;
                                setState(() {});
                              }
                            }
                          },
                          child: Row(
                            children: [
                              Image.asset(
                                "ConsultingZan.png".imgAssts,
                                width: 15.w,
                                color: item.isLike ? null : Colors.grey,
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 5.w),
                                child: Text(
                                  item.likes.toString(),
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      if (globa_isShow)
                        Container(
                          width: 80.w,
                          child: Button(
                            onPressed: () {
                              pushWidget(OpportunityCommentPage(
                                mediaId: item.id,
                                mediaType: 'consult',
                              ));
                            },
                            child: Row(
                              children: [
                                Image.asset(
                                  "pinglun-tianchong.png".imgAssts,
                                  width: 15.w,
                                  color: Colors.black,
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: 5.w),
                                  child: Text(
                                    item.comment.toString(),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: aFF333333,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      Container(
                        width: 80.w,
                        child: Button(
                          child: Row(
                            children: [
                              Image.asset(
                                "Consultingtousu.png".imgAssts,
                                width: 15.w,
                                color: Colors.black,
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 5.w),
                                child: Text(
                                  item.likes.toString(),
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      Container(
                        child: Button(
                          onPressed: () {
                            var params = json.encode({
                              "code": globalUserData!.code,
                              "pagetype": "card",
                              "id": item.userId
                            }).encodeBase64;
                            Get.bottomSheet(ShareView(
                              title: item.username,
                              content: item.companyName,
                              image: item.avatar.imgURL,
                              url:
                                  "https://m.huishangmai.cn/share.html?$params",
                            ));
                          },
                          child: Row(
                            children: [
                              Image.asset(
                                "Consultingfenxiang.png".imgAssts,
                                width: 15.w,
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 5.w),
                                child: Text(
                                  item.likes.toString(),
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: aFF333333,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        }, childCount: toolConsultList.length),
      ),
    );
  }
}
