import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/MediaViewResponse.dart';
import 'package:hsm/pages/Opportunity/ConsultationDetailPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityAdDetailPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 商机收藏列表
class MediaViewListPage extends StatefulWidget {
  const MediaViewListPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MediaViewListPage> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<MediaViewItem> mediaList = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadData(true);
  }

  ///列表
  _loadData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      mediaList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.viewMediaList, {
      "current": current,
      "pageSize": pageSize,
    });
    if (response["code"] == 1) {
      MediaViewResponse res = MediaViewResponse.fromMap(response);
      if (res.data!.isNotEmpty) {
        setState(() {
          mediaList.addAll(res.data!);
        });

        current++;
        refreshController.loadComplete();
        if (res.data!.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SmartRefresher(
        controller: refreshController,
        header: WaterDropMaterialHeader(
          distance: 60.w,
        ),
        enablePullUp: true,
        onRefresh: () {
          _loadData(true);
        },
        onLoading: () {
          _loadData();
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                  left: 15.w, right: 15.w, top: 10.w, bottom: 10.w),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                  var item = mediaList[index];
                  print(item.mediaType);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (item.mediaType == "news") {
                        ConsultationDetailPage consultationDetailPage =
                            ConsultationDetailPage(
                          consultationID: item.mediaId,
                        );
                        Get.to(consultationDetailPage,
                            routeName:
                                "/${consultationDetailPage.runtimeType}" +
                                    consultationDetailPage.hashCode.toString());
                      } else if (item.mediaType == "advertise") {
                        OpportunityAdDetailPage consultationDetailPage =
                            OpportunityAdDetailPage(
                          mediaAdvertiseId: item.mediaId,
                        );
                        Get.to(consultationDetailPage,
                            routeName:
                                "/${consultationDetailPage.runtimeType}" +
                                    consultationDetailPage.hashCode.toString());
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.w),
                      padding: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 14.w, bottom: 14.w),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(5.rdus)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildUser(item),
                          _buildContent(item.content),
                          Container(
                            margin: EdgeInsets.only(
                              top: 6.w,
                            ),
                            child: Button(
                              onPressed: () async {
                                var response = await NetWork.postWithTokenHttp(
                                    item.isCollect
                                        ? Api.mediaCollectCancel
                                        : Api.viewMediaCollect,
                                    {"mediaId": item.mediaId});
                                if (response["code"] == 1) {
                                  showToast(item.isCollect ? "取消收藏成功" : "已收藏");
                                  item.isCollect = !item.isCollect;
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
                                        right: 3.w,
                                      ),
                                      child: ImageIcon(
                                        "star.png".asstsImg,
                                        size: 16.w,
                                        color: item.isCollect
                                            ? aFFBB937A
                                            : Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      item.isCollect ? "已收藏" : "收藏",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: aFF333333,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                }, childCount: mediaList.length),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _buildUser(MediaViewItem item) {
    return Button(
      onPressed: () {
        Get.to(VisitingCardPage(
          userId: item.mediaUserId,
        ));
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(top: 6.w),
            color: Colors.white,
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: item.avatar.imgURL,
                fit: BoxFit.cover,
                width: 44.w,
                height: 44.w,
                // placeholder: (context, url) => const Center(
                //   child: CircularProgressIndicator(),
                // ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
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
                          item.username,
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
                            "/${item.zhiwei}",
                            style: TextStyle(color: aFF666666, fontSize: 11.sp),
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
                                color: item.isMember ? aFFBB937A : Colors.grey,
                              ),
                            ),
                            Text(
                              item.isMember ? "已认证" : "未认证",
                              style: TextStyle(
                                  fontSize: 11.sp,
                                  color:
                                      item.isMember ? aFFBB937A : Colors.grey,
                                  fontWeight: FontWeight.w600),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.only(bottom: 2.w),
                    margin: EdgeInsets.only(top: 4.w, bottom: 10.w),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.companyName,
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
    );
  }

  _buildContent(String content) {
    if (content.startsWith("[")) {
      final doc = quillprefix.Document.fromJson(jsonDecode(content));

      return Container(
        constraints: BoxConstraints(maxHeight: 120.h),
        color: Colors.white,
        child: quillprefix.QuillEditor(
          controller: quillprefix.QuillController(
              document: doc,
              selection: const TextSelection.collapsed(offset: 0)),
          scrollController: ScrollController(),
          scrollPhysics: NeverScrollableScrollPhysics(),
          scrollable: true,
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
      return Container(
        child: Text(
          content,
          style: TextStyle(fontSize: 16.sp),
        ),
      );
    }
  }
}
