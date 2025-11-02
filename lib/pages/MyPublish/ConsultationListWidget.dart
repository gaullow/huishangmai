import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatConsultationModel.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

class ConsultationListWidget extends StatefulWidget {
  const ConsultationListWidget({Key? key}) : super(key: key);

  @override
  ConsultationListWidgetState createState() {
    return ConsultationListWidgetState();
  }
}

class ConsultationListWidgetState extends State<ConsultationListWidget> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<CreatConsultationModel> listData = [];

  @override
  void initState() {
    super.initState();
    _loadData(true);
  }

  ///列表
  _loadData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      listData.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.publishNewsList, {
      "current": current,
      "pageSize": pageSize,
    });
    if (response["code"] == 1) {
      MyConsultationListResponse res =
          MyConsultationListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        setState(() {
          listData.addAll(res.data);
        });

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
  }

  _buildTitle(String title) {
    return Container(
      alignment: Alignment.bottomLeft,
      child: Text(
        title,
        style: TextStyle(fontSize: 16.sp),
      ),
    );
  }

  _buildItem(CreatConsultationModel item) {
    if (item.video != null && item.video!.isNotEmpty) {
      return _buildVideo(item.video!);
    }
    if (item.photos != null && item.photos!.isNotEmpty) {
      return _buildPhotos(item.photos!);
    }
    if (item.content != null && item.content!.isNotEmpty) {
      return _buildContent(item.content!);
    }
  }

  _buildVideo(String video) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3.w),
      child: SizedBox(
        height: 273.w,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3.w),
          child: VideoPlayerWidget(
            playPath: video.videoURL,
          ),
        ),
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
        alignment: Alignment.bottomLeft,
        child: Text(
          content,
          style: TextStyle(fontSize: 16.sp),
        ),
      );
    }
  }

  _buildPhotos(String photoContent) {
    List<String> photos = photoContent.split(",");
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
      constraints: BoxConstraints(maxHeight: 273.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: rowList,
      ),
    );
  }

  deleteNews(CreatConsultationModel item) async {
    var response = await NetWork.deleteWithTokenHttp(
      "${Api.publishNewsDelete}/${item.id}",
    );
    if (response["code"] == 1) {
      showToast("删除成功");
      listData.remove(item);
      Get.back();
      setState(() {});
    }
  }

  _buildButtonItems(CreatConsultationModel item) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Button(
          onPressed: () {
            Get.defaultDialog(
              confirmTextColor: Colors.white,
              title: "提示",
              middleText: "确定删除该资讯么?",
              textConfirm: "确定",
              textCancel: "取消",
              onConfirm: () {
                deleteNews(item);
              },
            );
          },
          child: Container(
            width: 74.w,
            height: 25.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                border: Border.all(color: aFFBFBFBF, width: 0.5),
                borderRadius: BorderRadius.all(3.rdus)),
            child: Text(
              "删除",
              style: TextStyle(fontSize: 13.sp, color: aFF333333),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: refreshController,
      header: WaterDropMaterialHeader(
        distance: 60.w,
      ),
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
              delegate:
                  SliverChildBuilderDelegate((BuildContext context, int index) {
                CreatConsultationModel item = listData[index];

                return Container(
                  margin: EdgeInsets.only(bottom: 10.w),
                  padding: EdgeInsets.only(
                      left: 12.w, right: 12.w, top: 14.w, bottom: 14.w),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(5.rdus)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitle(item.title!),
                      Container(
                        margin: EdgeInsets.only(top: 10.w, bottom: 8.w),
                        child: _buildItem(item),
                      ),
                      _buildButtonItems(item),
                    ],
                  ),
                );
              }, childCount: listData.length),
            ),
          ),
        ],
      ),
    );
  }
}
