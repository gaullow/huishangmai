import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:flutter_picker/picker.dart';
import 'package:hsm/model/GetXRtcModel.dart';
import 'package:hsm/model/RtcChannel.dart';
import 'package:hsm/pages/Rtc/MyRtcProduct.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class MyRtcSetting extends StatefulWidget {
  const MyRtcSetting({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MyRtcSetting> {
  GetXRtcController getXRtcController = Get.find();
  RtcChannelItem detail = RtcChannelItem();
  bool loading = false;
  static TextEditingController descController = TextEditingController();

  String image = '';
  bool isPublic = true;
  bool isMic = true;
  bool isPk = true;
  String t1 = '';
  String t2 = '';

  @override
  void initState() {
    _init();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _init() async {
    detail = getXRtcController.rtcChannel.value;
    setState(() {
      // print("uid: ${res.data!.uid}");
      image = detail.image!;
      isPublic = detail.isPublic!;
      isMic = detail.isMic!;
      isPk = detail.isPk!;
      descController.text = detail.desc!;

      var ts = detail.onlineTime!.split("-");
      if (ts.length == 2) {
        t1 = ts[0];
        t2 = ts[1];
      }
    });
  }

  Future<void> _onSave() async {
    if (loading) return;
    if (t1.isEmpty || t2.isEmpty) {
      showToast("请选择在线时间");
      return;
    }
    loading = true;
    detail.image = image;
    detail.desc = descController.text;
    detail.isPublic = isPublic;
    detail.isMic = isMic;
    detail.isPk = isPk;
    detail.onlineTime = "$t1-$t2";
    // showToast("${detail.uid}");

    if (detail.uid! > 0) {
      final result =
          await NetWork.putWithTokenHttp(Api.rtcChannelUpdate, detail.toMap());
      if (result["code"] == 1) {
        showToast("更新成功");
        Get.back(result: "true");
      }
    } else {
      final result =
          await NetWork.postWithTokenHttp(Api.rtcChannelCreate, detail.toMap());
      if (result["code"] == 1) {
        showToast("保存成功");
        Get.back(result: "true");
      }
    }
    loading = false;
  }

  showPickerDateRange(BuildContext context) {
    Picker ps = Picker(
      hideHeader: true,
      adapter: DateTimePickerAdapter(type: PickerDateTimeType.kHM),
      onConfirm: (Picker picker, List value) {
        var t = (picker.adapter as DateTimePickerAdapter).value;
        setState(() {
          t1 = t!.hm;
        });
      },
    );

    Picker pe = Picker(
      hideHeader: true,
      adapter: DateTimePickerAdapter(type: PickerDateTimeType.kHM),
      onConfirm: (Picker picker, List value) {
        var t = (picker.adapter as DateTimePickerAdapter).value;
        setState(() {
          t2 = t!.hm;
        });
      },
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: 280.h,
          padding: const EdgeInsets.all(10.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => {Navigator.pop(context)},
                      child: Text(
                        "取消",
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                    Text(
                      "开播时间",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 16.sp,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        ps.onConfirm?.call(ps, ps.selecteds);
                        pe.onConfirm?.call(pe, pe.selecteds);
                      },
                      child: Text(
                        "确定",
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 16.sp,
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  SizedBox(
                    width: 160.w,
                    child: ps.makePicker(),
                  ),
                  const Text("至"),
                  SizedBox(
                    width: 160.w,
                    child: pe.makePicker(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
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
                  Get.back();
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
                  Get.back();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                Get.back();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "直播间设置",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  Container(
                    height: 260.h,
                    margin: const EdgeInsets.only(bottom: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          width: 160.w,
                          height: 260.h,
                          color: Colors.black12,
                          child: Stack(
                            children: [
                              SizedBox.expand(
                                child: Button(
                                  onPressed: () {
                                    getImageFile((response) {
                                      setState(() {
                                        image = response!.key!;
                                      });
                                    });
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Image.asset("addimg.png".imgAssts,
                                          width: 35.w, height: 35.w),
                                      Container(
                                        margin: EdgeInsets.only(
                                            top: 15.w, bottom: 10.w),
                                        child: Text(
                                          "拍照/上传",
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            color: aFFAAAAAA,
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              image.length > 0
                                  ? IgnorePointer(
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: CachedNetworkImage(
                                          width: 160.w,
                                          height: 260.h,
                                          imageUrl: "$imageURL${image}",
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const Center(
                                            child: CupertinoActivityIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                        ),
                                      ),
                                    )
                                  : Container(),
                            ],
                          ),
                        ),
                        SizedBox(
                            width: 160.w,
                            height: 260.h,
                            child: Stack(
                              children: [
                                SizedBox.expand(
                                  child: Image.asset("assets/images/rtc.jpg",
                                      width: 160.w, fit: BoxFit.cover),
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 80.w,
                                    height: 20.h,
                                    color: Colors.black26,
                                    child: Center(
                                      child: Text(
                                        "示例",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            )),
                      ],
                    ),
                  ),
                  TextField(
                    controller: descController,
                    maxLines: 4, //or null
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp,
                    ),
                    decoration:
                        const InputDecoration.collapsed(hintText: "输入播主的直播说明"),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MyRtcProduct())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '上传商品链接',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '直播间仅对本社群成员开放',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: !isPublic,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              isPublic = !value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '同意商友可以发起与我连麦',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: isMic,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              isMic = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '同意其他主播可以发起与我连屏',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Switch(
                          value: isPk,
                          activeColor: HexColor("#BC947B"),
                          onChanged: (value) {
                            setState(() {
                              isPk = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => showPickerDateRange(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '选择每日开播时间',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          t1.isNotEmpty && t2.isNotEmpty
                              ? SizedBox(
                                  width: 140.w,
                                  child: Row(
                                    children: [
                                      Text(
                                        t1,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.black38,
                                        ),
                                      ),
                                      Text(
                                        '-',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                      Text(
                                        t2,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.black38,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Container(),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                      top: 10.w,
                    ),
                    width: 360.w,
                    child: ElevatedButton(
                      onPressed: _onSave,
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                            HexColor("#BC947B")), //背景颜色
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white), //字体颜色
                        overlayColor: MaterialStateProperty.all(
                            const Color(0xffFFF8E5)), // 高亮色
                        shadowColor: MaterialStateProperty.all(
                            const Color(0xffffffff)), //阴影颜色
                        elevation: MaterialStateProperty.all(0), //阴影值
                        textStyle: MaterialStateProperty.all(
                            const TextStyle(fontSize: 12)), //字体
                        side: MaterialStateProperty.all(const BorderSide(
                            width: 1, color: Color(0xffffffff))), //边框
                        shape: MaterialStateProperty.all(
                          const StadiumBorder(
                              side: BorderSide(
                            //设置 界面效果
                            style: BorderStyle.solid,
                            color: Color(0xffFF7F24),
                          )),
                        ),
                        //圆角弧度/圆形弧度
                      ),
                      child: const Text('确定'),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
