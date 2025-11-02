import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/GetXRtcModel.dart';
import 'package:hsm/model/RtcChannel.dart';

import 'MyRtcSetting.dart';
import 'RtcLiveAudience.dart';
import 'RtcLiveBroadcaster.dart';

class RtcRoom extends StatefulWidget {
  final String? channelId;
  const RtcRoom({Key? key, this.channelId}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<RtcRoom> {
  GetXRtcController getXRtcController = Get.put(GetXRtcController());
  RtcChannelItem rtcChannel = RtcChannelItem();

  @override
  void initState() {
    super.initState();
    _init();
    _loadData();
  }

  Future<void> _init() async {
    await getCameraPermission();
  }

  Future<void> _loadData() async {
    final result = await NetWork.getWithTokenHttp(Api.rtcChannelInfo,
        {"channelId": widget.channelId ?? globalUserData!.id});
    RtcChannelDetailResponseEntity res =
        RtcChannelDetailResponseEntity.fromMap(result);

    if (res.code == 1) {
      getXRtcController.rtcChannel.value = res.data ?? RtcChannelItem();
      setState(() {
        rtcChannel = res.data ?? RtcChannelItem();
      });
      if (rtcChannel.id == globalUserData!.id && rtcChannel.uid == 0) {
        var data = await Get.to(const MyRtcSetting());
        if (data.length > 0) {
          _loadData();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SizedBox.expand(
              child: (rtcChannel.image ?? "").length > 0
                  ? CachedNetworkImage(
                      imageUrl: "$imageURL${rtcChannel.image}",
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CupertinoActivityIndicator(),
                      ),
                      // errorWidget: (context, url, error) =>
                      //     const Icon(Icons.error),
                    )
                  : SizedBox.expand(
                      child: Image.asset("assets/images/rtc.jpg",
                          fit: BoxFit.cover),
                    ),
            ),
            (rtcChannel.id ?? "") == globalUserData!.id
                ? Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.all(5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.keyboard_arrow_left,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              Get.back();
                            },
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.settings,
                              color: Colors.white,
                            ),
                            onPressed: () async {
                              var data = await Get.to(const MyRtcSetting());
                              if (data.length > 0) {
                                _loadData();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(),
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 200.w,
                height: 120.h,
                child: Column(
                  children: [
                    (rtcChannel.uid ?? 0) > 0
                        ? InkWell(
                            onTap: () {
                              if (rtcChannel.id! == globalUserData!.id) {
                                Get.to(const RtcLiveBroadcaster());
                              } else {
                                Get.to(RtcLiveAudience(
                                    channelId: widget.channelId!));
                              }
                            },
                            child: Container(
                              width: 200.w,
                              height: 60.h,
                              margin: EdgeInsets.only(bottom: 8.w),
                              decoration: BoxDecoration(
                                color: HexColor("#BC947B"),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(5.0),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "进入直播间",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : widget.channelId == null
                            ? InkWell(
                                onTap: () async {
                                  var data = await Get.to(const MyRtcSetting());
                                  if (data.length > 0) {
                                    _loadData();
                                  }
                                },
                                child: Container(
                                  width: 200.w,
                                  height: 60.h,
                                  margin: EdgeInsets.only(bottom: 8.w),
                                  decoration: BoxDecoration(
                                    color: HexColor("#BC947B"),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(5.0),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "开通直播间",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                width: 200.w,
                                height: 60.h,
                                margin: EdgeInsets.only(bottom: 8.w),
                                decoration: BoxDecoration(
                                  color: HexColor("#BC947B"),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(5.0),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "暂未开通直播间",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              ),
                    (rtcChannel.onlineTime ?? "").length > 0
                        ? Text(
                            "开播时间${rtcChannel.onlineTime}",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15.sp,
                            ),
                          )
                        : Container()
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
