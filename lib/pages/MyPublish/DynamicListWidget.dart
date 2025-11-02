import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/discuss_photo_list.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatDynamicResponse.dart';
import 'package:hsm/service/Pay.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

class DynamicListWidget extends StatefulWidget {
  const DynamicListWidget({
    Key? key,
  }) : super(key: key);

  @override
  DynamicListWidgetState createState() {
    return DynamicListWidgetState();
  }
}

class DynamicListWidgetState extends BaseState<DynamicListWidget> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<CreatDynamicResponseData> listData = [];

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
    var response = await NetWork.getWithTokenHttp(Api.publishDynamicList, {
      "current": current,
      "pageSize": pageSize,
    });
    if (response["code"] == 1) {
      MyDynamicListResponse res = MyDynamicListResponse.fromMap(response);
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

  _buildPhotos(String photoContent, int index) {
    List<String> photos = photoContent.split(",");
    if (photos.isEmpty) {
      return const SizedBox();
    }

    if (photos.length == 1) {
      return Container(
        margin: EdgeInsets.only(right: 20.w, top: 14.w),
        // width: double.infinity,

        constraints: BoxConstraints(maxWidth: 320.w, maxHeight: 180.w),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            animationPush(DiscussPhotoList(photos, 0, id: index.toString()));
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
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      margin: EdgeInsets.only(right: 20.w, top: 14.w),
      child: Wrap(
        spacing: 2.w,
        runSpacing: 2.w,
        children: getImageWidgetList(photos, index),
      ),
    );
  }

  _buildButtonItems(CreatDynamicResponseData item) {
    Button deleteBtn = Button(
      onPressed: () {
        Get.defaultDialog(
          confirmTextColor: Colors.white,
          title: "提示",
          middleText: "确定删除该动态么?",
          textConfirm: "确定",
          textCancel: "取消",
          onConfirm: () {
            deleteDynamic(item);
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
    return item.isPayed
        ? Row(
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
              deleteBtn,
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                      (item.payment == "alipay"
                              ? "alipay.png"
                              : "wechatPay.png")
                          .imgAssts,
                      height: 20.w),
                  Container(
                    margin: EdgeInsets.only(left: 4.w),
                    child: Text(
                      "${(item.pubMoney / 100).toStringAsFixed(2)}元",
                      style: TextStyle(fontSize: 13.sp, color: aFFF80202),
                    ),
                  ),
                ],
              ),
              Button(
                onPressed: () {
                  PayService.TradePay(item.payment, item.no);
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
  }

  deleteDynamic(CreatDynamicResponseData item) async {
    var response = await NetWork.deleteWithTokenHttp(
      "${Api.publishDynamicDelete}/${item.id}",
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
                CreatDynamicResponseData item = listData[index];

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
                        margin: EdgeInsets.only(top: 8.w),
                        child: Text(
                          item.content,
                          strutStyle: const StrutStyle(forceStrutHeight: true),
                          style: TextStyle(fontSize: 14.sp, color: aFF333333),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 10.w, bottom: 8.w),
                        child: _buildPhotos(item.photos, index),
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

  @override
  void initData() {
    // TODO: implement initData
  }

  @override
  Widget initView(BuildContext context) {
    // TODO: implement initView
    throw UnimplementedError();
  }
}
