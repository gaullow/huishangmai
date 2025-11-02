import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart' as quillprefix;
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatAdModel.dart';
import 'package:hsm/service/Pay.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class DraftListWidget extends StatefulWidget {
  final ValueChanged<CreatAdModel> onValueChanged;

  const DraftListWidget({Key? key, required this.onValueChanged})
      : super(key: key);

  @override
  DraftListWidgetState createState() {
    return DraftListWidgetState();
  }
}

class DraftListWidgetState extends State<DraftListWidget> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<CreatAdModel> listData = [];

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
    var response = await NetWork.getWithTokenHttp(Api.publishAdvertiseList, {
      "current": current,
      "pageSize": pageSize,
    });
    if (response["code"] == 1) {
      CreatAdModelResponse res = CreatAdModelResponse.fromMap(response);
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

  deleteAd(CreatAdModel item) async {
    var response = await NetWork.deleteWithTokenHttp(
      "${Api.publishAdvertiseDraftDelete}/${item.id}",
    );
    if (response["code"] == 1) {
      showToast("删除成功");
      listData.remove(item);
      Get.back();
      setState(() {});
    }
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
                CreatAdModel item = listData[index];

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

  _buildItem(CreatAdModel item) {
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

  _buildButtonItems(CreatAdModel item) {
    Button editButton = Button(
      onPressed: () {
        widget.onValueChanged(item);
      },
      child: Container(
        width: 74.w,
        height: 25.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            border: Border.all(color: aFFBFBFBF, width: 0.5),
            borderRadius: BorderRadius.all(3.rdus)),
        child: Text(
          "编辑重发",
          style: TextStyle(fontSize: 13.sp, color: aFF333333),
        ),
      ),
    );
    Button deleteBtn = Button(
      onPressed: () {
        Get.defaultDialog(
          confirmTextColor: Colors.white,
          title: "提示",
          middleText: "确定删除该广告么?",
          textConfirm: "确定",
          textCancel: "取消",
          onConfirm: () {
            deleteAd(item);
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
    );
    switch (item.status) {
      case ADStatusType.draft:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 74.w,
              height: 25.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  border: Border.all(color: aFFBFBFBF, width: 0.5),
                  borderRadius: BorderRadius.all(3.rdus)),
              child: Text(
                "草稿",
                style: TextStyle(fontSize: 13.sp, color: aFF333333),
              ),
            ),
            editButton,
            deleteBtn,
          ],
        );
      case ADStatusType.create:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(
                    (item.payment == "alipay" ? "alipay.png" : "wechatPay.png")
                        .imgAssts,
                    height: 20.w),
                Container(
                  margin: EdgeInsets.only(left: 4.w),
                  child: Text(
                    "${(item.pubMoney! / 100).toStringAsFixed(2)}元",
                    style: TextStyle(fontSize: 13.sp, color: aFFF80202),
                  ),
                ),
              ],
            ),
            Button(
              onPressed: () {
                PayService.TradePay(item.payment!, item.no!);
              },
              child: Container(
                width: 74.w,
                height: 25.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(color: aFFF80202, width: 0.5),
                    borderRadius: BorderRadius.all(3.rdus)),
                child: Text(
                  "待支付",
                  style: TextStyle(fontSize: 13.sp, color: aFFF80202),
                ),
              ),
            ),
            deleteBtn,
          ],
        );
      case ADStatusType.wait:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Button(
              child: Container(
                width: 74.w,
                height: 25.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(color: aFFF80202, width: 0.5),
                    borderRadius: BorderRadius.all(3.rdus)),
                child: Text(
                  "待审核",
                  style: TextStyle(fontSize: 13.sp, color: aFFF80202),
                ),
              ),
            ),
          ],
        );
      case ADStatusType.audit:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 74.w,
              height: 25.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  border: Border.all(color: aFFBFBFBF, width: 0.5),
                  borderRadius: BorderRadius.all(3.rdus)),
              child: Text(
                "已投放",
                style: TextStyle(fontSize: 13.sp, color: aFF333333),
              ),
            ),
            Button(
              child: Container(
                width: 74.w,
                height: 25.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(color: aFFBFBFBF, width: 0.5),
                    borderRadius: BorderRadius.all(3.rdus)),
                child: Text(
                  "投放数据",
                  style: TextStyle(fontSize: 13.sp, color: aFF333333),
                ),
              ),
            ),
            deleteBtn,
          ],
        );
      default:
        return deleteBtn;
    }
  }
}
