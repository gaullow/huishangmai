import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/MediaCollectResponse.dart';
import 'package:hsm/pages/Opportunity/ConsultationDetailPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityAdDetailPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 商机收藏列表
class MediaCollectListPage extends StatefulWidget {
  const MediaCollectListPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MediaCollectListPage> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<MediaCollectItem> mediaList = [];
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
    var response = await NetWork.getWithTokenHttp(Api.mediaCollectList, {
      "current": current,
      "pageSize": pageSize,
    });
    if (response["code"] == 1) {
      MediaCollectResponse res = MediaCollectResponse.fromMap(response);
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

  Future<void> _deleteMedia(MediaCollectItem item) async {
    if (loading) return;
    loading = true;

    final response = await NetWork.postWithTokenHttp(
        Api.mediaCollectCancel, {"mediaId": item.mediaId});
    if (response["code"] == 1) {
      showToast("删除成功");
      mediaList.remove(item);
      setState(() {});
    }

    loading = false;
  }

  Future<void> _onDelete(MediaCollectItem item) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定删除收藏记录吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () {
                Navigator.of(context).pop(true);
                _deleteMedia(item);
              },
            ),
          ],
        );
      },
    );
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
                            margin: EdgeInsets.only(top: 6.w),
                            child: Center(
                              child: Button(
                                onPressed: () => _onDelete(item),
                                child: Container(
                                  width: 74.w,
                                  height: 25.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: aFFBFBFBF, width: 0.5),
                                      borderRadius: BorderRadius.all(3.rdus)),
                                  child: Text(
                                    "删除",
                                    style: TextStyle(
                                        fontSize: 13.sp, color: aFF333333),
                                  ),
                                ),
                              ),
                            ),
                          ),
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

  _buildUser(MediaCollectItem item) {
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
        constraints: BoxConstraints(maxHeight: 120.w),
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
