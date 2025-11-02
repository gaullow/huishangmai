import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/SVGAAnimationPlayer/SVGAAnimationPlayerPage.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/discuss_photo_list.dart';
import 'package:hsm/model/DynamicListResponse.dart';
import 'package:hsm/pages/Opportunity/OpportunityCommentPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class OpportunityDynamicPage extends StatefulWidget {
  const OpportunityDynamicPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityDynamicPageState createState() {
    OpportunityDynamicPageState state = OpportunityDynamicPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityDynamicPageState extends BaseState<OpportunityDynamicPage> {
  int current = 1;
  int pageSize = 20;
  List<DynamicListItem> dynamicListItemList = [];
  final RefreshController refreshController = RefreshController();
  String complaintText = '';
  RectTween? _rectTween;

  ///获取社群列表
  getMediaNewsListData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      dynamicListItemList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.mediaDynamicList, {"current": current, "pageSize": pageSize});
    if (response["code"] == 1) {
      DynamicListResponse res = DynamicListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        dynamicListItemList.addAll(res.data);

        refreshController.loadComplete();
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        } else {
          current++;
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
    getMediaNewsListData();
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

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
        body: SmartRefresher(
      controller: refreshController,
      header: WaterDropMaterialHeader(
        distance: 60.w,
      ),
      enablePullUp: true,
      onRefresh: () {
        getMediaNewsListData(true);
      },
      onLoading: () {
        getMediaNewsListData();
      },
      child: ListView.separated(
          // padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 12.w),
          itemBuilder: itemBuilder,
          separatorBuilder: separatorBuilder,
          itemCount: dynamicListItemList.length),
    ));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    DynamicListItem item = dynamicListItemList[index];
    List<String> photos = item.photos.split(",");

    return Container(
        padding: EdgeInsets.only(top: 14.w, bottom: 14.w),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: aFFF7F7F7, width: 1.w))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              margin: EdgeInsets.only(left: 15.w, right: 10.w),
              child: ClipOval(
                child: UserAvatarWidget(
                  avatar: item.avatar,
                  userId: item.userId,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.only(top: 2.w),
                    child: Row(
                      children: <Widget>[
                        Text(
                          item.username,
                          strutStyle: const StrutStyle(forceStrutHeight: true),
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: aFF333333,
                              fontWeight: FontWeight.w600),
                        ),
                        Container(
                          margin: EdgeInsets.only(
                            left: 4.w,
                            right: 6.w,
                          ),
                          child: Text(
                            "/" + item.zhiwei,
                            strutStyle:
                                const StrutStyle(forceStrutHeight: true),
                            style: TextStyle(
                                fontSize: 11.sp, color: "#adadad".toColor),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              margin: EdgeInsets.only(
                                right: 2.w,
                              ),
                              child: ImageIcon(
                                "renzheng.png".asstsImg,
                                size: 10.w,
                                color: item.isMember
                                    ? aFFBB937A
                                    : "#adadad".toColor,
                              ),
                            ),
                            Text(
                              item.isMember ? "已认证" : "未认证",
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: item.isMember ? aFFBB937A : Colors.grey,
                              ),
                            )
                          ],
                        ),
                        Expanded(
                          child: Container(
                              margin: EdgeInsets.only(right: 18.w),
                              child: Text(
                                item.updatedAt.utcYmdhm,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color:
                                      item.isMember ? aFFBB937A : Colors.grey,
                                ),
                              )),
                        )
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                      top: 4.w,
                      right: 6.w,
                    ),
                    child: Text(
                      item.companyName,
                      strutStyle: const StrutStyle(forceStrutHeight: true),
                      style:
                          TextStyle(fontSize: 11.sp, color: "#adadad".toColor),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 8.w),
                    child: Text(
                      item.content,
                      strutStyle: const StrutStyle(forceStrutHeight: true),
                      style: TextStyle(fontSize: 14.sp, color: aFF333333),
                    ),
                  ),
                  photos.isEmpty
                      ? const SizedBox()
                      : (photos.length == 1
                          ? Container(
                              margin: EdgeInsets.only(right: 20.w, top: 14.w),
                              // width: double.infinity,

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
                                      imageUrl: photos.first.imgURL,
                                      fit: BoxFit.fitWidth,
                                      width: 320.w,
                                      height: 180.w,
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              margin: EdgeInsets.only(right: 20.w, top: 14.w),
                              child: Wrap(
                                spacing: 2.w,
                                runSpacing: 2.w,
                                children: getImageWidgetList(photos, index),
                              ),
                            )),
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(right: 20.w, top: 14.w),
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
                        if (globa_isShow)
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
                        if (globa_isShow)
                          Container(
                            margin: EdgeInsets.only(left: 4.w),
                            child: Text(
                              "${item.pubQuantity - item.view}",
                              style:
                                  TextStyle(color: aFF333333, fontSize: 12.sp),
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
                                    item.isCollect = true;
                                    setState(() {});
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
            )
          ],
        ));
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: 6.w,
    );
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
}
