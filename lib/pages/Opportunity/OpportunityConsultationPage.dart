import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/SVGAAnimationPlayer/SVGAAnimationPlayerPage.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/InformationListResponse.dart';
import 'package:hsm/pages/Opportunity/ConsultationDetailPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityCommentPage.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

class OpportunityConsultationPage extends StatefulWidget {
  const OpportunityConsultationPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityConsultationPageState createState() {
    OpportunityConsultationPageState state = OpportunityConsultationPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityConsultationPageState
    extends BaseState<OpportunityConsultationPage> {
  int current = 1;
  int pageSize = 20;
  List<InformationItem> informationList = [];
  final RefreshController refreshController = RefreshController();

  ///获取资讯列表
  getMediaNewsListData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      informationList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.mediaNewsList, {"current": current, "pageSize": pageSize});
    if (response["code"] == 1) {
      InformationListResponse res = InformationListResponse.fromMap(response);

      if (res.data.isNotEmpty) {
        informationList.addAll(res.data);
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
          padding: EdgeInsets.only(left: 12.w, right: 12.w),
          itemBuilder: itemBuilder,
          separatorBuilder: separatorBuilder,
          itemCount: informationList.length),
    ));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    InformationItem informationModel = informationList[index];

    return Button(
      onPressed: () {
        pushWidget(ConsultationDetailPage(
          consultationID: informationModel.id,
        )).then((value) async {
          if (!informationModel.isViewed) {
            informationModel.isViewed = true;
            informationModel.view += 1;
            setState(() {});
          }
        });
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
              informationModel.title,
              style: TextStyle(
                  color: aFF333333,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600),
            ),
            Container(
              margin: EdgeInsets.only(top: 10.w, bottom: 8.w),
              child: getImageWidget(informationModel),
            ),
            getButtonItems(informationModel),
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
    } else if (informationItem.photos.isNotEmpty) {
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
        constraints: BoxConstraints(maxHeight: 273.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: rowList,
        ),
      );
    } else {
      final doc =
          quillprefix.Document.fromJson(jsonDecode(informationItem.content));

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

  getButtonItems(InformationItem informationItem) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(top: 2.w, bottom: 6.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Button(
                  onPressed: () {
                    pushWidget(OrgDetailPage(
                      orgId: informationItem.orgIds,
                    ));
                  },
                  child: Row(
                    children: [
                      Container(
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: informationItem.orgLogo.imgURL,
                            fit: BoxFit.cover,
                            width: 44.w,
                            height: 44.w,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          child: Text(
                            informationItem.orgName,
                            overflow: TextOverflow.clip,
                            style: TextStyle(color: aFF999999, fontSize: 10.sp),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 50.w,
                child: Row(
                  children: [
                    Image.asset(
                      "seeNum.png".imgAssts,
                      width: 19.w,
                      color: informationItem.isViewed ? aFFBC947B : null,
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 4.w),
                      child: Text(
                        informationItem.view.toString(),
                        style: TextStyle(color: aFF999999, fontSize: 10.sp),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                width: 50.w,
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
                      margin: EdgeInsets.only(left: 4.w),
                      child: Text(
                        informationItem.likes.toString(),
                        style: TextStyle(color: aFF999999, fontSize: 10.sp),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 24.w,
                child: PopupMenuButton(
                  iconSize: 14.w,
                  itemBuilder: (BuildContext context) {
                    return [
                     
                     if(globa_isShow) PopupMenuItem(
                        child: Text("评论"),
                        value: 1,
                      ),
                      PopupMenuItem(
                          child: Text(informationItem.isCollect ? "已收藏" : "收藏"),
                          value: 2),
                    ];
                  },
                  icon: Icon(
                    Icons.more_horiz,
                    color: Colors.grey,
                  ),
                  onSelected: (int object) async {
                    if (object == 1) {
                      pushWidget(OpportunityCommentPage(
                        mediaId: informationItem.id,
                        mediaType: 'news',
                      ));
                    } else if (object == 2) {
                      if (informationItem.isCollect) {
                        showToast("已收藏");
                      } else {
                        var response = await NetWork.postWithTokenHttp(
                            Api.mediaCollectNews,
                            {"mediaId": informationItem.id});
                        if (response["code"] == 1) {
                          showToast("收藏成功");
                          informationItem.isCollect = true;
                          setState(() {});
                        }
                      }
                    }
                    print(object);
                  },
                  onCanceled: () {
                    print("canceled");
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
