import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatAdModel.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';

import 'OpportunityAdDetailPage.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

///商机广告
class OpportunityAdPage extends StatefulWidget {
  const OpportunityAdPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityAdPageState createState() {
    OpportunityAdPageState state = OpportunityAdPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityAdPageState extends BaseState<OpportunityAdPage> {
  int current = 1;
  int pageSize = 20;
  List<CreatAdModel> advertiseList = [];
  final RefreshController refreshController = RefreshController();

  ///获取广告列表
  getADlistData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      advertiseList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.mediaAdvertiseList, {"current": current, "pageSize": pageSize});
    if (response["code"] == 1) {
      CreatAdModelResponse res = CreatAdModelResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        advertiseList.addAll(res.data);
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
    getADlistData();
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
        getADlistData(true);
      },
      onLoading: () {
        getADlistData();
      },
      child: ListView.separated(
          padding: EdgeInsets.only(left: 12.w, right: 12.w),
          itemBuilder: itemBuilder,
          separatorBuilder: separatorBuilder,
          itemCount: advertiseList.length),
    ));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    CreatAdModel creatAdModel = advertiseList[index];

    return Button(
      onPressed: () async {
        var data = await Get.to(OpportunityAdDetailPage(
          mediaAdvertiseId: creatAdModel.id,
        ));
        if (data != null && data.length > 0) {
          setState(() {});
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10.w),
        padding:
            EdgeInsets.only(left: 12.w, right: 12.w, top: 14.w, bottom: 14.w),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.all(5.rdus)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              creatAdModel.title!,
              style: TextStyle(
                  color: aFF333333,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600),
            ),
            Container(
              margin: EdgeInsets.only(top: 10.w, bottom: 8.w),
              child: getImageWidget(creatAdModel),
            ),
            getButtonItems(creatAdModel),
          ],
        ),
      ),
    );
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return SizedBox(
      height: 6.w,
    );
  }

  getImageWidget(CreatAdModel creatAdModel) {
    if (creatAdModel.video != null && creatAdModel.video!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(3.w),
        child: SizedBox(
          height: 273.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3.w),
            child: VideoPlayerWidget(
              playPath: creatAdModel.video!.videoURL,
            ),
          ),
        ),
      );
    } else if (creatAdModel.photos != null && creatAdModel.photos!.isNotEmpty) {
      List<String> photos = creatAdModel.photos!.split(",");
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
    if (creatAdModel.photos == null || creatAdModel.photos!.isEmpty) {
      final doc =
          quillprefix.Document.fromJson(jsonDecode(creatAdModel.content!));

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
    }
  }

  getButtonItems(CreatAdModel creatAdModel) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(top: 2.w, bottom: 6.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: UserAvatarWidget(
                  avatar: creatAdModel.avatar!,
                  userId: creatAdModel.userId,
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 6.w),
                child: Text(
                  creatAdModel.username!,
                  style: TextStyle(color: aFF999999, fontSize: 10.sp),
                ),
              ),
              Expanded(
                child: Text(
                  textAlign: TextAlign.center,
                  "剩余查看数：${creatAdModel.pubQuantity! - creatAdModel.view!}人",
                  style: TextStyle(color: aFF999999, fontSize: 10.sp),
                ),
              ),
              Text(
                creatAdModel.updatedAt!.utcHm,
                style: TextStyle(color: aFF999999, fontSize: 10.sp),
              ),
            ],
          ),
        ),
        if (globa_isShow)
          Button(
            // onPressed: () {},
            padding: EdgeInsets.symmetric(vertical: 4.w, horizontal: 10.w),
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0.0, 1.0],
              colors: creatAdModel.pubQuantity == creatAdModel.view ||
                      creatAdModel.isViewed!
                  ? [Colors.grey.withAlpha(60), Colors.grey]
                  : [aFFCDB4A0, aFFBB937A],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  creatAdModel.pubQuantity == creatAdModel.view ||
                          creatAdModel.isViewed!
                      ? "hongbaojieshu.png".imgAssts
                      : "hongbao.png".imgAssts,
                  width: 20.w,
                  height: 20.w,
                ),
                Container(
                  margin: EdgeInsets.only(left: 6.w),
                  child: Text(
                      creatAdModel.isViewed!
                          ? "已查看"
                          : "查看收益：${(creatAdModel.viewIncome! / 100.0).toStringAsFixed(2)}元",
                      style: TextStyle(color: Colors.white, fontSize: 13.sp)),
                )
              ],
            ),
          ),
      ],
    );
  }
}
