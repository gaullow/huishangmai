import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/InformationDetailResponse.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import '../Org/OrgDetailPage.dart';

class ConsultationDetailPage extends StatefulWidget {
  final String consultationID;
  const ConsultationDetailPage({Key? key, required this.consultationID})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  ConsultationDetailPageState createState() {
    ConsultationDetailPageState state = ConsultationDetailPageState();
// state.isShowLoading = false;
    return state;
  }
}

class ConsultationDetailPageState extends BaseState<ConsultationDetailPage> {
  InformationDetail? informationDetail;
  late TextEditingController textController = TextEditingController();

  getMediaNewsDetail() async {
    var response = await NetWork.getWithTokenHttp(
      Api.mediaNewsDetail + "/${widget.consultationID}",
    );

    if (response["code"] == 1) {
      InformationDetailResponse res =
          InformationDetailResponse.fromMap(response);
      informationDetail = res.data;
    }
    dismissLoading();
  }

  complaintDynamic(String content) async {
    var response = await NetWork.postWithTokenHttp(Api.complaintNews,
        {"mediaId": informationDetail!.id, "content": content});

    if (response["code"] == 1) {
      showToast("投诉成功");
    }
  }

  @override
  void initData() {
    getMediaNewsDetail();
  }

  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                popWidget();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "资讯详情",
          style: TextStyle(
              color: aFF333333, fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(
              right: 12.w,
            ),
            child: Button(
              onPressed: () async {
                var response = await NetWork.postWithTokenHttp(
                    informationDetail!.isCollect
                        ? Api.mediaUncollectNews
                        : Api.mediaCollectNews,
                    {"mediaId": informationDetail!.id});
                if (response["code"] == 1) {
                  showToast(informationDetail!.isCollect ? "取消收藏成功" : "已收藏");
                  informationDetail!.isCollect = !informationDetail!.isCollect;
                  setState(() {});
                }
              },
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
                      color: informationDetail!.isCollect
                          ? aFFBB937A
                          : Colors.grey,
                    ),
                  ),
                  Text(
                    informationDetail!.isCollect ? "已收藏" : "收藏",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: aFF333333,
                    ),
                  )
                ],
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(
              right: 12.w,
            ),
            child: Button(
                onPressed: () {
                  String? imageUrl;
                  if (informationDetail!.video.isNotEmpty) {
                    imageUrl = informationDetail!.video.videoImg;
                  } else if (informationDetail!.photos.isNotEmpty) {
                    List<String> photos = informationDetail!.photos.split(",");
                    imageUrl = photos.first;
                  }
                  var params = json.encode({
                    "code": globalUserData!.code,
                    "pagetype": "consultation",
                    "id": widget.consultationID
                  }).encodeBase64;
                  Get.bottomSheet(ShareView(
                    title: informationDetail!.title,
                    content: "90%的老板都在用的商业社交工具",
                    image: imageUrl,
                    url: "https://m.huishangmai.cn/share.html?$params",
                  ));
                },
                child: Row(
                  children: [
                    ImageIcon(
                      "fenxiangicon.png".asstsImg,
                      size: 16.w,
                      color: aFFBB937A,
                    ),
                    Container(
                      child: Text(
                        "分享",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: aFF333333,
                        ),
                      ),
                    )
                  ],
                )),
          )
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.only(top: 22.w, left: 12.w, right: 12.w),
              child: Text(
                informationDetail!.title,
                style: TextStyle(
                    fontSize: 16.sp,
                    color: aFF333333,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.only(top: 22.w, left: 12.w, right: 12.w),
              child: Button(
                onPressed: () {
                  pushWidget(
                    OrgDetailPage(
                      orgId: informationDetail!.orgIds,
                    ),
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(right: 12.w),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: informationDetail!.orgLogo.imgURL,
                          fit: BoxFit.cover,
                          width: 50.w,
                          height: 50.w,
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            margin: EdgeInsets.only(top: 4.w),
                            child: Text(
                              informationDetail!.orgName,
                              style: TextStyle(
                                  color: aFF333333,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          Row(
                            children: <Widget>[
                              Container(
                                margin: EdgeInsets.only(top: 4.w),
                                child: Text(
                                  informationDetail!.orgKeyword,
                                  style: TextStyle(
                                      color: aFF999999, fontSize: 10.sp),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Container(
                        margin: EdgeInsets.only(top: 4.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Container(
                              margin: EdgeInsets.only(bottom: 4.w),
                              child: Text(
                                informationDetail!.updatedAt.utcYmdhm,
                                style: TextStyle(
                                    color: aFF999999, fontSize: 10.sp),
                              ),
                            ),
                            Button(
                              onPressed: () {
                                textController.text = "";
                                Get.defaultDialog(
                                  title: "请填写投诉内容",
                                  textConfirm: "确定",
                                  textCancel: "取消",
                                  onConfirm: () {
                                    popWidget();
                                    complaintDynamic(textController.text);
                                  },
                                  content: TextField(
                                      // padding: EdgeInsets.all(4.w),
                                      // cursorHeight: 12.w,
                                      controller: textController,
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
                                          borderRadius:
                                              BorderRadius.all(3.rdus),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide.none,
                                          borderRadius:
                                              BorderRadius.all(3.rdus),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide.none,
                                          borderRadius:
                                              BorderRadius.all(3.rdus),
                                        ),
                                        contentPadding: EdgeInsets.only(
                                            top: 10.w,
                                            left: 16.w,
                                            bottom: 10.w,
                                            right: 16.w),
                                        hintText: "请填写投诉内容",
                                        hintStyle: TextStyle(
                                            color: aFF666666, fontSize: 12.sp),
                                      ),
                                      onSubmitted: (text) {}),
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(top: 4.w),
                                child: Text(
                                  "投诉",
                                  style: TextStyle(
                                      color: aFF999999, fontSize: 10.sp),
                                ),
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ),
          ),
          _buildPhotos(),
          getContentWidget(),
        ],
      ),
    );
  }

  _buildPhotos() {
    List<String> photos = informationDetail!.photos.split(",");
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
    return SliverToBoxAdapter(
      child: Container(
        constraints: BoxConstraints(maxHeight: 273.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: rowList,
        ),
      ),
    );
  }

  getContentWidget() {
    try {
      final doc =
          quillprefix.Document.fromJson(jsonDecode(informationDetail!.content));

      return SliverToBoxAdapter(
        child: Container(
          margin: EdgeInsets.only(left: 12.w, right: 12.w),
          color: Colors.white,
          child: quillprefix.QuillEditor(
            controller: quillprefix.QuillController(
                document: doc,
                selection: const TextSelection.collapsed(offset: 0)),
            scrollController: ScrollController(),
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
        ),
      );
    } catch (e) {
      return SliverToBoxAdapter(
        child: Container(
          margin: EdgeInsets.only(top: 22.w, left: 12.w, right: 12.w),
          child: Text(
            informationDetail!.content,
            style: TextStyle(fontSize: 14.sp, color: aFF333333),
          ),
        ),
      );
    }
  }
}
