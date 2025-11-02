import 'dart:async';
import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/SVGAAnimationPlayer/SVGAAnimationPlayerPage.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatAdModel.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

class OpportunityAdDetailPage extends StatefulWidget {
  final CreatAdModel? creatAdModel;
  final String? mediaAdvertiseId;
  const OpportunityAdDetailPage(
      {Key? key, this.creatAdModel, this.mediaAdvertiseId})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityAdDetailPageState createState() {
    OpportunityAdDetailPageState state = OpportunityAdDetailPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class OpportunityAdDetailPageState extends BaseState<OpportunityAdDetailPage> {
  Timer? countdownTimer;
  var countdownNum = 0.obs;
  late CreatAdModel creatAdModel;
  void dispose() {
    countdownTimer?.cancel();
    countdownTimer = null;

    super.dispose();
  }

  @override
  void initData() async {
    if (widget.creatAdModel != null) {
      creatAdModel = widget.creatAdModel!;
      if (creatAdModel.pubQuantity != creatAdModel.view &&
          !creatAdModel.isViewed!) {
        countdownNum.value = creatAdModel.duration!;
        countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) {
            if (countdownNum > 0) {
              countdownNum.value--;
            } else {
              countdownNum.value = 0;

              countdownTimer?.cancel();
              countdownTimer = null;
            }
          }
        });
      }
    } else if (widget.mediaAdvertiseId != null) {
      var response = await NetWork.getWithTokenHttp(
        Api.mediaAdvertiseDetail + "/" + widget.mediaAdvertiseId!,
      );
      if (response["code"] == 1) {
        creatAdModel = CreatAdModel.fromMap(response["data"]);
      }
    }

    dismissLoading();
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
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  if (creatAdModel.isViewed!) {
                    Get.back(result: creatAdModel.id);
                  } else {
                    Get.back();
                  }
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          elevation: 0.5.w,
          title: Text(
            "商机广告内容",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
          actions: [
            Container(
              margin: EdgeInsets.only(
                right: 12.w,
              ),
              child: Button(
                onPressed: () async {
                  var response = await NetWork.postWithTokenHttp(
                      creatAdModel.isCollect!
                          ? Api.mediaUncollectAdvertise
                          : Api.mediaCollectAdvertise,
                      {"mediaId": creatAdModel.id});
                  if (response["code"] == 1) {
                    showToast(creatAdModel.isCollect! ? "取消收藏成功" : "已收藏");
                    creatAdModel.isCollect = !creatAdModel.isCollect!;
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
                          color:
                              creatAdModel.isCollect! ? aFFBB937A : Colors.grey,
                        ),
                      ),
                      Text(
                        creatAdModel.isCollect! ? "已收藏" : "收藏",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: aFF333333,
                        ),
                      )
                    ],
                  ),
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
                  if (creatAdModel.video!.isNotEmpty) {
                    imageUrl = creatAdModel.video!.videoImg;
                  } else if (creatAdModel.photos!.isNotEmpty) {
                    List<String> photos = creatAdModel.photos!.split(",");
                    imageUrl = photos.first.imgURL;
                  }
                  var params = json.encode({
                    "code": globalUserData!.code,
                    "pagetype": "AdDetail",
                    "id": creatAdModel.id
                  }).encodeBase64;
                  Get.bottomSheet(ShareView(
                    title: creatAdModel.title!,
                    content: "90%的老板都在用的商业社交工具",
                    image: imageUrl,
                    url: "https://m.huishangmai.cn/share.html?$params",
                  ));
                },
                child: ImageIcon(
                  "fenxiangicon.png".asstsImg,
                  size: 16.w,
                  color: aFFBB937A,
                ),
              ),
            )
          ],
        ),
        body: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(
                      left: 14.w, right: 14.w, top: 18.w, bottom: 16.w),
                  child: Text(
                    creatAdModel.title!,
                    style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
                        color: aFF333333),
                  ),
                ),
                Expanded(
                  child: getContentWidget(),
                ),
              ],
            ),
            if (globa_isShow)
              Positioned(
                bottom: 44.w,
                child: Button(
                  onPressed: () async {
                    if (countdownNum == 0) {
                      var response = await NetWork.postWithTokenHttp(
                          Api.viewMediaAdvertise, {"mediaId": creatAdModel.id});
                      if (response["code"] == 1) {
                        creatAdModel.isViewed = true;
                        creatAdModel.view = creatAdModel.view! + 1;
                        setState(() {});
                        putWidget(SVGAAnimationPlayerPage(
                          svgaFilePath: "assets/svga/红包.svga",
                          sondeFilePath: "sond/shouqian.mp3",
                        ));
                      }
                    }
                  },
                  borderRadius: BorderRadius.all(Radius.circular(4.w)),
                  gradient: LinearGradient(
                    //渐变位置
                    begin: Alignment.topRight, //右上
                    end: Alignment.bottomLeft, //左下
                    stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                    //渐变颜色[始点颜色, 结束颜色]
                    colors: creatAdModel.pubQuantity == creatAdModel.view ||
                            creatAdModel.isViewed!
                        ? [Colors.grey.withAlpha(60), Colors.grey]
                        : [aFFCDB4A0, aFFBB937A],
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.only(bottom: 2.w),
                    width: 176.w,
                    height: 35.w,
                    child: creatAdModel.pubQuantity == creatAdModel.view
                        ? Text(
                            "已经领完了",
                            maxLines: 1,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600),
                          )
                        : (creatAdModel.isViewed!
                            ? Text(
                                "您已经领取过",
                                maxLines: 1,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600),
                              )
                            : Obx(
                                () => Text(
                                  "点击获取收益${countdownNum == 0 ? "" : "(${countdownNum})"}",
                                  maxLines: 1,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600),
                                ),
                              )),
                  ),
                ),
              )
          ],
        ));
  }

  getContentWidget() {
    final doc =
        quillprefix.Document.fromJson(jsonDecode(creatAdModel.content!));

    return Container(
      // constraints: BoxConstraints(maxHeight: 273.w),
      margin: EdgeInsets.only(left: 14.w, right: 14.w, bottom: 44.w),
      color: Colors.white,
      child: quillprefix.QuillEditor(
        controller: quillprefix.QuillController(
            document: doc, selection: const TextSelection.collapsed(offset: 0)),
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
    );
  }
}
