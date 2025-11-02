import 'dart:convert';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/VideoPlayer/VideoPlayerWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/CreatAdModel.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

///投放数据
class DataDisplayBoardPage extends StatefulWidget {
  final CreatAdModel creatAdModel;
  const DataDisplayBoardPage({Key? key, required this.creatAdModel})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  DataDisplayBoardPageState createState() {
    DataDisplayBoardPageState state = DataDisplayBoardPageState();
    state.isShowLoading = false;
    return state;
  }
}

class DataDisplayBoardPageState extends BaseState<DataDisplayBoardPage> {
  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: aFFF7F6FB,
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
          "投放数据",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              left: 15.w,
              right: 15.w,
              top: 12.w,
              bottom: 10,
            ),
            sliver: SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.only(bottom: 10.w),
                padding: EdgeInsets.only(top: 14.w, bottom: 1.w),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(14.rdus)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(
                        left: 12.w,
                        right: 12.w,
                      ),
                      child: Text(
                        widget.creatAdModel.title!,
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 10.w, bottom: 8.w),
                      child: getImageWidget(widget.creatAdModel),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 12.w, bottom: 8.w),
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: aFFEEEEEE, width: 0.5.w),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "投放地区",
                            style: TextStyle(
                                color: aFF333333,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600),
                          ),
                          Wrap(
                            spacing: 12.w,
                            runSpacing: 4.w,
                            children: getSendAddressWidgetList(),
                          )
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin:
                          EdgeInsets.only(left: 12.w, right: 12.w, bottom: 8.w),
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: aFFEEEEEE, width: 0.5.w),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "投放群体",
                            style: TextStyle(
                                color: aFF333333,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600),
                          ),
                          Wrap(
                            spacing: 12.w,
                            runSpacing: 4.w,
                            children: getSenBusinessWidgetList(),
                          )
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin:
                          EdgeInsets.only(left: 12.w, right: 12.w, bottom: 8.w),
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        border: Border.all(color: aFFEEEEEE, width: 0.5.w),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "投放行业",
                            style: TextStyle(
                                color: aFF333333,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600),
                          ),
                          Wrap(
                            spacing: 12.w,
                            runSpacing: 4.w,
                            children: getSenBusinessTypWidgetList(),
                          )
                        ],
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 21.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "查  看  总  人  数",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 21.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "消    费    金    额",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 21.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "群 创 建 者 分 成",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 21.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "区域合伙人分成",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 21.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "平 台 分 成 金 额",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      height: 0.5.w,
                      color: aFFF1F1F1,
                    ),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.topLeft,
                      margin: EdgeInsets.only(
                          left: 12.w, right: 12.w, top: 21.w, bottom: 27.w),
                      padding: EdgeInsets.all(8.w),
                      child: Text(
                        "剩     余     金     额",
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  List<Widget> getSendAddressWidgetList() {
    List<Widget> addressWidegetList = [];
    if (widget.creatAdModel.province != null) {
      List<String>? provinceList = widget.creatAdModel.province?.split("|");
      provinceList?.removeWhere((element) => element.isEmpty);
      if (provinceList != null && provinceList.isNotEmpty) {
        addressWidegetList.addAll(provinceList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (widget.creatAdModel.city != null) {
      List<String>? cityList = widget.creatAdModel.city?.split("|");
      cityList?.removeWhere((element) => element.isEmpty);

      if (cityList != null) {
        addressWidegetList.addAll(cityList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (widget.creatAdModel.area != null) {
      List<String>? areaList = widget.creatAdModel.area?.split("|");
      areaList?.removeWhere((element) => element.isEmpty);
      if (areaList != null) {
        addressWidegetList.addAll(areaList
            .map((e) => Container(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(e,
                          style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                    ],
                  ),
                ))
            .toList());
      }
    }
    if (addressWidegetList.isEmpty) {
      addressWidegetList
          .add(Text("全国", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return addressWidegetList;
  }

  List<Widget> getSenBusinessWidgetList() {
    List<Widget> hangyeWidegetList = [];
    List<String> didSelectBusinessOrgList = widget.creatAdModel.orgType == null
        ? []
        : widget.creatAdModel.orgType!.split(",");
    if (didSelectBusinessOrgList.isNotEmpty) {
      hangyeWidegetList.addAll(didSelectBusinessOrgList
          .map((e) => Container(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e, style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                  ],
                ),
              ))
          .toList());
    }

    if (hangyeWidegetList.isEmpty) {
      hangyeWidegetList
          .add(Text("全部", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return hangyeWidegetList;
  }

  List<Widget> getSenBusinessTypWidgetList() {
    List<Widget> hangyeWidegetList = [];
    List<String> didSelectbusinessTypeModelList =
        widget.creatAdModel.hangye == null
            ? []
            : widget.creatAdModel.hangye!.split("|");
    if (didSelectbusinessTypeModelList.isNotEmpty) {
      hangyeWidegetList.addAll(didSelectbusinessTypeModelList
          .map((e) => Container(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e, style: TextStyle(fontSize: 8.sp, color: aFF333333)),
                  ],
                ),
              ))
          .toList());
    }

    if (hangyeWidegetList.isEmpty) {
      hangyeWidegetList
          .add(Text("全部", style: TextStyle(fontSize: 8.sp, color: aFF333333)));
    }
    return hangyeWidegetList;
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
    }
    if (creatAdModel.photos == null || creatAdModel.photos!.isEmpty) {
      final doc =
          quillprefix.Document.fromJson(jsonDecode(creatAdModel.content!));

      return Container(
        constraints: BoxConstraints(maxHeight: 273.w),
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
      );
    } else {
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
  }
}
