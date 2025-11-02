import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CreatCardProductModel.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class CreatCardProductPage extends StatefulWidget {
  final CreatCardProductModel? cardProductModel;
  const CreatCardProductPage({Key? key, this.cardProductModel})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatCardProductPageState createState() {
    CreatCardProductPageState state = CreatCardProductPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatCardProductPageState extends BaseState<CreatCardProductPage> {
  late CreatCardProductModel cardProductModel = new CreatCardProductModel();

  setCardProduct() async {
    if (cardProductModel.name!.isEmpty) {
      showToast("请填写商品名");
      return;
    }
    if (cardProductModel.category!.isEmpty) {
      showToast("请填写分类");
      return;
    }
    if (cardProductModel.image!.isEmpty) {
      showToast("请填添加图片");
      return;
    }
    if (cardProductModel.style!.isEmpty) {
      showToast("请填添加规格");
      return;
    }
    if (widget.cardProductModel == null) {
      var response = await NetWork.postWithTokenHttp(
          Api.cardProductCreate, cardProductModel.toMapNet());
      if (response["code"] == 1) {
        showToast("新增成功");
        cardProductModel = CreatCardProductModel();
        popWidget();
      }
    } else {
      var response = await NetWork.putWithTokenHttp(
          Api.cardProductUpdate, cardProductModel.toMapNet());
      if (response["code"] == 1) {
        showToast("修改成功");
        popWidget();
      }
    }

    dismissLoading();
  }

  @override
  void initData() {
    if (widget.cardProductModel != null) {
      cardProductModel = widget.cardProductModel!;
    }
  }

  Widget initView(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0.5.w,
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
          title: Text(
            "商城设置",
            style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
            ),
          ),
        ),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: aFFBB937A,
                padding: EdgeInsets.only(
                    left: 12.w, right: 12.w, top: 12.w, bottom: 12.w),
                child: Text(
                  "注意：以下信息必须都要填入",
                  style: TextStyle(color: Colors.white, fontSize: 15.sp),
                ),
              ),
              getItemWidget(
                title: "商品类目",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(cardProductModel.category,
                      keyboardType: TextInputType.text, onChanged: (str) {
                    cardProductModel.category = str;
                  }),
                ),
              ),
              getItemWidget(
                title: "商品名称",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(cardProductModel.name,
                      keyboardType: TextInputType.text, onChanged: (str) {
                    cardProductModel.name = str;
                  }),
                ),
              ),
              getItemWidget(
                title: "商品介绍",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(cardProductModel.style,
                      keyboardType: TextInputType.text, onChanged: (str) {
                    cardProductModel.style = str;
                  }),
                ),
              ),
              getItemWidget(
                title: "原价",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                      cardProductModel.originalPrice == 0
                          ? ""
                          : cardProductModel.originalPrice?.toStringAsFixed(2),
                      onChanged: (str) {
                    cardProductModel.originalPrice = double.tryParse(str!);
                  }),
                ),
              ),
              getItemWidget(
                title: "现价",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                      cardProductModel.retailPrice == 0
                          ? ""
                          : cardProductModel.retailPrice?.toStringAsFixed(2),
                      onChanged: (str) {
                    cardProductModel.retailPrice = double.tryParse(str!);
                  }),
                ),
              ),
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                  top: 8.w,
                ),
                child: Text(
                  "上传商品图片",
                  style: TextStyle(color: aFF333333, fontSize: 15.sp),
                ),
              ),
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                  top: 8.w,
                ),
                width: 160.w,
                height: 160.w,
                child: Button(
                    color: aFF8F8F8F,
                    border: Border.all(color: aFF8F8F8F, width: 1.w),
                    onPressed: () {
                      getImageFile((response) {
                        cardProductModel.image = response!.key;
                        setState(() {});
                      });
                    },
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Image.asset("addimg.png".imgAssts,
                                width: 35.w, height: 35.w),
                            Container(
                              margin: EdgeInsets.only(top: 15.w, bottom: 12.w),
                              child: Text(
                                "拍照/上传",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: aFFAAAAAA,
                                ),
                              ),
                            ),
                          ],
                        ),
                        cardProductModel.image!.isEmpty
                            ? SizedBox()
                            : Positioned(
                                child: CachedNetworkImage(
                                  imageUrl: cardProductModel.image!.imgURL,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                      ],
                    )),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SizedBox(),
                    ),
                    SafeArea(
                      child: Container(
                        width: double.infinity,
                        color: aFFBB937A,
                        child: Button(
                          onPressed: () {
                            setCardProduct();
                          },
                          padding: EdgeInsets.only(
                              left: 12.w, right: 12.w, top: 12.w, bottom: 12.w),
                          child: Text(
                            widget.cardProductModel == null ? "确定新增" : "确定修改",
                            style:
                                TextStyle(color: Colors.white, fontSize: 15.sp),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ));
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = aFF666666,
      String hitText = "请填写",
      Color hitTextColor = aFF666666,
      double edgeRight = 0,
      int maxLength = 24,
      int maxLines = 1,
      int minLines = 1,
      void Function(String? str)? onChanged,
      TextAlign textAlign = TextAlign.right,
      TextInputAction? textInputAction = TextInputAction.next,
      TextInputType? keyboardType = TextInputType.number,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      // constraints: BoxConstraints(maxWidth: 120.w, minWidth: 50.w),
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
        right: edgeRight,
      ),
      child: TextField(
        maxLines: maxLines,
        minLines: minLines,
        textAlign: textAlign,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        controller: TextEditingController(text: initText),
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: inputFormats,
        decoration: getInputDecoration(hitText, hitTextColor: hitTextColor),
        onChanged: (str) {
          if (onChanged != null) {
            onChanged(str);
          }
        },
      ),
    );
  }

  InputDecoration getInputDecoration(String hintText,
      {Color hitTextColor = aFF666666}) {
    return InputDecoration(
      isCollapsed: true,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.only(
        left: 8.w,
      ),
      hintText: hintText,
      hintStyle: TextStyle(color: hitTextColor, fontSize: 12.sp),
    );
  }

  Widget getItemWidget(
      {required String title,
      required Widget rightWidget,
      CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
      double top = 20,
      double bottom = 12,
      Widget? subtitle,
      AlignmentGeometry? rightWidgetAlignment = Alignment.centerRight,
      double edgeRight = 8}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: EdgeInsets.only(top: top.w),
          margin: EdgeInsets.only(
            bottom: bottom.w,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: crossAxisAlignment,
            children: [
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                ),
                child: Text.rich(TextSpan(
                  text: title,
                  style: TextStyle(color: aFF333333, fontSize: 14.sp),
                )),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: edgeRight),
                  alignment: rightWidgetAlignment,
                  child: rightWidget,
                ),
              ),
            ],
          ),
        ),
        subtitle ?? Container(),
        Container(
          height: 0.48.w,
          width: double.infinity,
          color: aFFF1F1F1,
        )
      ],
    );
  }

  getImageFile(void Function(PutResponse? response) fn) {
    Get.bottomSheet(
        Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.panorama),
                title: const Text('相册'),
                onTap: () async {
                  popWidget();
                  List<String>? photosPaths =
                      await getPicture(Permission.photos, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('相机'),
                onTap: () async {
                  popWidget();

                  List<String>? photosPaths =
                      await getPicture(Permission.camera, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white);
  }
}
