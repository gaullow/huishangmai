import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/ToolPartnershipListResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import 'OpportunityToolSiteInformationDetailPage.dart';

class OpportunityToolPartnershipPastInformationPage extends StatefulWidget {
  final String userId;
  const OpportunityToolPartnershipPastInformationPage(
      {Key? key, required this.userId})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolPartnershipPastInformationPageState createState() {
    OpportunityToolPartnershipPastInformationPageState state =
        OpportunityToolPartnershipPastInformationPageState();
// state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolPartnershipPastInformationPageState
    extends BaseState<OpportunityToolPartnershipPastInformationPage> {
  int current = 1;
  int pageSize = 20;
  List<ToolPartnership> toolPartnershipList = [];
  final RefreshController refreshController = RefreshController();

  getToolPlaceAcreage([bool isNew = false]) async {
    if (isNew) {
      current = 1;
      toolPartnershipList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.toolPartnershipList, {
      "current": current,
      "pageSize": pageSize,
      "userId": widget.userId,
    });
    if (response["code"] == 1) {
      ToolPartnershipListResponse res =
          ToolPartnershipListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        toolPartnershipList.addAll(res.data);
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
    getToolPlaceAcreage(true);
  }

  Widget initView(BuildContext context) {
    return Scaffold(
        backgroundColor: "#FFD9F0EA".toColor,
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: "#FFD9F0EA".toColor,
          leading: Builder(
            builder: (BuildContext context) {
              return IconButton(
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  popWidget();
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          elevation: 0.0,
          title: Text(
            "信息内容",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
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
              getToolPlaceAcreage(true);
            },
            onLoading: () {
              getToolPlaceAcreage();
            },
            child: ListView.separated(
                padding: EdgeInsets.only(left: 12.w, right: 12.w),
                itemBuilder: itemBuilder,
                separatorBuilder: separatorBuilder,
                itemCount: toolPartnershipList.length)));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    ToolPartnership item = toolPartnershipList[index];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        pushWidget(OpportunityToolSiteInformationDetailPage(
          id: item.id,
          showButton: false,
        ));
      },
      child: Container(
        margin: EdgeInsets.only(top: 6.w, bottom: 6.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        padding:
            EdgeInsets.only(left: 16.w, bottom: 12.w, top: 22.w, right: 10.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              margin: EdgeInsets.only(bottom: 12.w),
              child: Text(
                item.title,
                style: TextStyle(
                    color: aFF333333,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600),
              ),
            ),
            getContent(item),
            Container(
              margin: EdgeInsets.only(top: 15.w, left: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                      width: 80.w,
                      child: Text(
                        item.updatedAt.utcYmd,
                        style: TextStyle(fontSize: 12.sp, color: aFF999999),
                      )),
                  Container(
                    width: 80.w,
                    child: Button(
                      onPressed: () async {
                        if (!item.isLike) {
                          var response = await NetWork.postWithTokenHttp(
                              Api.toolPlaceLike, {"placeId": item.id});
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
                  Container(
                    width: 80.w,
                    child: Button(
                      child: Row(
                        children: [
                          Image.asset(
                            "eye.png".imgAssts,
                            width: 15.w,
                            // color: Colors.black,
                          ),
                          Container(
                            margin: EdgeInsets.only(left: 5.w),
                            child: Text(
                              item.collect.toString(),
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
                  if (widget.userId == globalUserData!.id)
                    Container(
                      child: Button(
                        onPressed: () async {
                          var response = await NetWork.deleteWithTokenHttp(
                              Api.toolPlaceDelete + item.id);
                          if (response["code"] == 1) {
                            showToast("删除成功");
                            toolPartnershipList.remove(item);
                          }
                        },
                        child: Image.asset(
                          "deleteicon.png".imgAssts,
                          width: 15.w,
                        ),
                      ),
                    )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return SizedBox(
      height: 13.w,
    );
  }

  getContent(ToolPartnership item) {
    bool ishowImage = false;
    List<String> imagePaths = [];
    List contentList = [];
    try {
      var content = jsonDecode(item.content);
      contentList.addAll(content);
      content.forEach((element) {
        if (element is Map) {
          var insert = (element)["insert"];
          if (insert is Map) {
            String? imagePath = (insert)["image"];
            if (imagePath != null &&
                imagePath.isNotEmpty &&
                imagePaths.length < 3) {
              imagePaths.add(imagePath);
            }
          }
        }
      });
    } catch (e) {}

    if (imagePaths.isEmpty && contentList.isNotEmpty) {
      final doc = quillprefix.Document.fromJson(contentList);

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
    } else if (imagePaths.isEmpty) {
      return Container(
        child: Text(
          item.content,
          style: TextStyle(color: aFF666666, fontSize: 14.sp),
        ),
      );
    }

    List<Widget> rowList = [];
    double imageWidth = 320.w;
    double imageHeight = 180.w;

    if (imagePaths.length == 2) {
      imageWidth = 159.w;
      imageHeight = 89.w;
    } else if (imagePaths.length == 3) {
      imageWidth = 105.w;
      imageHeight = 60.w;
    }
    for (var element in imagePaths) {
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
}
