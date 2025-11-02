import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:wakelock/wakelock.dart';
import 'package:flutter/foundation.dart';
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/model/RtcToken.dart';
import 'widgets/rtc_animation.dart';
import 'widgets/rtc_base.dart';
import 'widgets/rtc_message_dashborad.dart';
import 'widgets/rtc_gift_dashborad.dart';
import 'widgets/rtc_shop_dashborad.dart';
import 'widgets/rtc_mic_audience.dart';

class RtcLiveAudience extends StatefulWidget {
  final String channelId;
  const RtcLiveAudience({Key? key, required this.channelId}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<RtcLiveAudience> {
  String roomUsername = "";
  String roomAvatar = "";
  String roomZhiwei = "";
  String roomCompanyName = "";
  ClientRoleType role = ClientRoleType.clientRoleBroadcaster;
  // ClientRoleType role = ClientRoleType.clientRoleAudience;

  GlobalKey<RtcMessageDashboradState> keyRtcMessageDashborad = GlobalKey();
  GlobalKey<RtcGiftDashboradState> keyRtcGiftDashborad = GlobalKey();
  GlobalKey<RtcMicAudienceState> keyRtcMicAudience = GlobalKey();
  GlobalKey<RtcAnimationState> keyRtcAnimation = GlobalKey();

  late final RtcEngine _engine;

  bool isJoined = false;
  int online = 1;
  int localUid = 0;
  int broadcasterUid = 0;
  List<int> remoteUid = [];
  bool isFollow = false;
  bool isLike = false;

  late int localStreamId;
  final messageController = TextEditingController();
  bool sendVisible = false;
  final FocusNode _sendFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    Wakelock.enable();

    _initEngine();
  }

  @override
  void dispose() {
    /// 销毁
    super.dispose();
    _dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
  }

  Future<void> _initEngine() async {
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: rtcAppId,
    ));

    _engine.registerEventHandler(RtcEngineEventHandler(
      onError: (ErrorCodeType err, String msg) {
        // logSink.log('[onError] err: $err, msg: $msg');
      },
      onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
        // logSink.log(
        //     '[onJoinChannelSuccess] connection: ${connection.toJson()} elapsed: $elapsed');
        // showToast("成功加入直播间:${connection.localUid}");
        _joinChannel();
      },
      onLeaveChannel: (RtcConnection connection, RtcStats stats) {
        // logSink.log(
        //     '[onLeaveChannel] connection: ${connection.toJson()} stats: ${stats.toJson()}');
        setState(() {
          isJoined = false;
        });
      },
      onUserOffline:
          (RtcConnection connection, int rUid, UserOfflineReasonType reason) {
        _userOffline(rUid);
      },
      onStreamMessage: (RtcConnection connection, int rUid, int streamId,
          Uint8List data, int length, int sentTs) {
        var message = utf8.decode(data);
        _onMessageReceive(message, streamId: streamId);
      },
      onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
        // logSink.log('[onTokenPrivilegeWillExpire] token: $token');
        _fetchToken(false);
      },
      onRequestToken: (RtcConnection connection) {
        // logSink.log('[onRequestToken]');
        _fetchToken(true);
      },
    ));

    // _engine.registerMediaMetadataObserver(
    //   observer: MetadataObserver(
    //     onMetadataReceived: (metadata) {
    //       // logSink.log(
    //       //     '[onMetadataReceived] metadata: ${metadata.toJson()}, metadata.buffer: ${metadata.buffer}');

    //       var message = utf8.decode(metadata.buffer!, allowMalformed: true);
    //       _onMessageReceive(message);
    //     },
    //   ),
    //   type: MetadataType.videoMetadata,
    // );

    await _engine.enableVideo();
    await _engine.enableLocalAudio(false);
    await _engine.enableLocalVideo(false);

    // 设置频道场景
    await _engine
        .setChannelProfile(ChannelProfileType.channelProfileLiveBroadcasting);
    // 设置用户角色为主播(观众不能发消息)
    await _engine.setClientRole(role: role);

    await _fetchToken(true);
  }

  Future<void> _onMessageReceive(String message, {int? streamId}) async {
    var messages = message.split('&<>&');
    if (messages.length < 2) {
      return;
    }

    if (messages[0] == MetaType.messageTypeOnline.toString()) {
      var quantity = int.parse(messages[1]);
      if (quantity > 0) {
        setState(() {
          online = quantity;
        });
      }
    } else if (messages[0] == MetaType.audienceLike.toString()) {
      _onReceiveLike(messages[1]);
    } else if (messages[0] == MetaType.messageTypeInfo.toString()) {
      keyRtcMessageDashborad.currentState?.addMessage(messages[1]);
    } else if (messages[0] == MetaType.audienceGiftSend.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = RtcMetaDataGift.fromMap(valueMap);

      keyRtcMessageDashborad.currentState
          ?.addMessage("收到礼物${body.username}:${body.gift!.name}");
    } else if (messages[0] == MetaType.broadcasterMicAccept.toString()) {
      var rUid = int.parse(messages[1]);
      if (localUid == rUid && !remoteUid.contains(rUid)) {
        await _engine.enableLocalAudio(true);
        await _engine.enableLocalVideo(true);
        await _engine.setBeautyEffectOptions(
          enabled: true,
          options: BeautyOptions(
            lighteningContrastLevel:
                LighteningContrastLevel.lighteningContrastNormal,
            lighteningLevel: 0.2,
            smoothnessLevel: 0.2,
            rednessLevel: 0.4,
            sharpnessLevel: 0.5,
          ),
        );

        keyRtcMicAudience.currentState
            ?.updateMicStatus(MetaType.audienceMicJoin);
        _onMessageSendWithUser(MetaType.audienceMicJoin);
        if (!remoteUid.contains(rUid)) {
          setState(() {
            remoteUid.add(rUid);
          });
        }
      }
    } else if (messages[0] == MetaType.broadcasterMicRefuse.toString()) {
      var rUid = int.parse(messages[1]);
      if (localUid == rUid) {
        keyRtcMicAudience.currentState
            ?.updateMicStatus(MetaType.audienceMicOffline);
      }
    } else if (messages[0] == MetaType.audienceMicJoin.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);
      var rUid = int.parse(body.code);
      if (!remoteUid.contains(rUid)) {
        setState(() {
          remoteUid.add(rUid);
        });
      }
    } else if (messages[0] == MetaType.connectMicClose.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);
      var rUid = int.parse(body.code);

      if (localUid == rUid) {
        await _engine.enableLocalAudio(false);
        await _engine.enableLocalVideo(false);
        await _engine.setBeautyEffectOptions(
          enabled: false,
          options: BeautyOptions(
            lighteningContrastLevel:
                LighteningContrastLevel.lighteningContrastNormal,
            lighteningLevel: 0.0,
            smoothnessLevel: 0.0,
            rednessLevel: 0.0,
            sharpnessLevel: 0.0,
          ),
        );

        keyRtcMicAudience.currentState
            ?.updateMicStatus(MetaType.audienceMicOffline);
      }
      setState(() {
        remoteUid.remove(rUid);
      });
    } else if (messages[0] == MetaType.pkConnect.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);

      var rUid = int.parse(body.code);
      if (!remoteUid.contains(rUid)) {
        setState(() {
          remoteUid.add(rUid);
        });
      }
    } else if (messages[0] == MetaType.pkClose.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);
      var rUid = int.parse(body.code);

      setState(() {
        remoteUid.remove(rUid);
      });
    }
  }

  Future<void> _onMessageSend(MetaType metaType, String metaData) async {
    var mes = "$metaType&<>&$metaData";

    final data = Uint8List.fromList(utf8.encode(mes));
    await _engine.sendStreamMessage(
        streamId: localStreamId, data: data, length: data.length);

    keyRtcMessageDashborad.currentState?.addMessage(metaData);
  }

  Future<void> _onMessageSendWithUser(MetaType metaType) async {
    var metaData = json.encode(globalUserData!.toMap());
    _onMessageSend(metaType, metaData);
  }

  Future<void> _onInputSend() async {
    if (messageController.text.isEmpty) {
      _onPressUnfocus();
      return;
    }

    _onMessageSend(MetaType.messageTypeInfo,
        "${globalUserData!.username}: ${messageController.text}");
    messageController.clear();
    _onPressUnfocus();
  }

  Future<void> _onRtcMicAudienceChange(MetaType metaType) async {
    _onMessageSendWithUser(metaType);

    if (metaType == MetaType.connectMicClose) {
      await _engine.enableLocalAudio(false);
      await _engine.enableLocalVideo(false);
      setState(() {
        remoteUid.remove(localUid);
      });
    }
  }

  Future<void> _onRtcGiftChange(RtcMetaDataGift value) async {
    if (value.gift!.gold! >= 500) {
      keyRtcAnimation.currentState?.addAniHigh("$imageURL${value.gift!.gif!}");
    } else {
      keyRtcAnimation.currentState?.addAniLow("$imageURL${value.gift!.gif!}");
    }
    var metaData = json.encode(value.toMap());
    _onMessageSend(MetaType.audienceGiftSend, metaData);

    keyRtcMessageDashborad.currentState?.addMessage(
      Row(
        children: [
          Text(
            "${globalUserData!.username} 送出礼物: ",
            style: const TextStyle(
              fontSize: 12,
              color: Color.fromARGB(255, 249, 196, 4),
              fontWeight: FontWeight.w800,
            ),
          ),
          CachedNetworkImage(
            width: 50.w,
            height: 50.w,
            imageUrl: "$imageURL${value.gift!.image}",
            fit: BoxFit.cover,
            placeholder: (context, url) => const Center(
              child: CupertinoActivityIndicator(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchToken(bool needJoinChannel) async {
    var response = await NetWork.postWithTokenHttp(Api.rtcToken, {
      "channelId": widget.channelId,
      "roleNum": role.value(),
    });
    if (response["code"] == 1) {
      RtcTokenResponseEntity res = RtcTokenResponseEntity.fromMap(response);
      if (needJoinChannel) {
        localUid = res.data!.uid!;
        broadcasterUid = res.data!.roomUid!;
        // showToast("broadcasterUid:$broadcasterUid");
        await _engine.joinChannel(
          token: res.data?.token ?? "",
          channelId: widget.channelId,
          uid: localUid,
          options: ChannelMediaOptions(
            // 设置频道场景
            channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
            // 设置用户角色为主播(观众不能发消息)
            clientRoleType: role,
            // publishCameraTrack: true,
            // publishMicrophoneTrack: true,
          ),
        );

        localStreamId = await _engine.createDataStream(
            const DataStreamConfig(syncWithAudio: false, ordered: false));

        // logSink.log('[streamId]: $localStreamId');
      } else {
        await _engine.renewToken(res.data?.token ?? "");
      }
      setState(() {
        isFollow = res.data!.isFollow!;
        roomUsername = res.data!.roomUsername!;
        roomAvatar = res.data!.roomAvatar!;
        roomZhiwei = res.data!.roomZhiwei!;
        roomCompanyName = res.data!.roomCompanyName!;
      });
    }
  }

  Future<void> _joinChannel() async {
    _onMessageSend(MetaType.messageTypeOnline, "");
    setState(() {
      isJoined = true;
    });
  }

  Future<void> _userOffline(int rUid) async {
    if (remoteUid.contains(rUid)) {
      setState(() {
        remoteUid.remove(rUid);
      });
    }
  }

  _onPressFocus() {
    setState(() {
      sendVisible = true;
      // 获取焦点
      FocusScope.of(context).requestFocus(_sendFocus);
    });
  }

  _onPressUnfocus() {
    setState(() {
      _sendFocus.unfocus();
      sendVisible = false;
    });
  }

  Future<void> _followChannel() async {
    if (isFollow) {
      await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("提示"),
            content: const Text("确定取消关注吗?"),
            actions: <Widget>[
              TextButton(
                child: const Text("取消"),
                onPressed: () => Navigator.of(context).pop(), // 关闭对话框
              ),
              TextButton(
                child: const Text("确定"),
                onPressed: () async {
                  var ok = await _followConfirm();
                  if (ok) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          );
        },
      );
    } else {
      _followConfirm();
    }
  }

  Future<bool> _followConfirm() async {
    var response = await NetWork.postWithTokenHttp(Api.rtcChannelFollow, {
      "channelId": widget.channelId,
      "isFollow": !isFollow,
    });
    if (response["code"] == 1) {
      showToast(isFollow ? "取消关注成功" : "关注成功");
      setState(() {
        isFollow = !isFollow;
      });
      return true;
    }
    return false;
  }

  Widget _buildVideoViewItem(int index) {
    var uid = broadcasterUid;

    if (index > 0) {
      uid = remoteUid[index - 1];
    }

    return uid == localUid
        ? AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: _engine,
              canvas: const VideoCanvas(uid: 0),
              // useFlutterTexture: true,
              // useAndroidSurfaceView: true,
            ),
          )
        : AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: _engine,
              canvas: VideoCanvas(uid: uid),
              connection: RtcConnection(channelId: widget.channelId),
            ),
          );
  }

  List<Widget> _getVideoView() {
    List<Widget> list = [];
    for (var i = 0; i <= remoteUid.length; i++) {
      list.add(_buildVideoViewItem(i));
    }
    return list;
  }

  Future<void> _onReceiveLike(String username) async {
    keyRtcAnimation.currentState?.addAniLow("assets/svga/点心.svga");
    keyRtcMessageDashborad.currentState?.addMessage(Row(
      children: [
        Text(
          "${username}: ",
          style: const TextStyle(
            fontSize: 12,
            color: Color.fromARGB(255, 249, 196, 4),
            fontWeight: FontWeight.w800,
          ),
        ),
        Container(
          child: Icon(
            Icons.thumb_up_alt,
            color: Color.fromARGB(255, 249, 196, 4),
          ),
        )
      ],
    ));
  }

  Future<void> _onLikeChange() async {
    if (isLike) {
      showToast("已点赞");
    } else {
      keyRtcAnimation.currentState?.addAniLow("assets/svga/点心.svga");
      keyRtcMessageDashborad.currentState?.addMessage(
        Row(
          children: [
            Text(
              "${globalUserData!.username}: ",
              style: const TextStyle(
                fontSize: 12,
                color: Color.fromARGB(255, 249, 196, 4),
                fontWeight: FontWeight.w800,
              ),
            ),
            Container(
              child: Icon(
                Icons.thumb_up_alt,
                color: Color.fromARGB(255, 249, 196, 4),
              ),
            )
          ],
        ),
      );

      _onMessageSend(MetaType.audienceLike, globalUserData!.username);
      setState(() {
        isLike = true;
      });
    }
  }

  Widget _buildRoomUser() {
    return SizedBox(
      width: 240.w,
      child: roomAvatar.length > 0
          ? Row(
              children: [
                Container(
                  width: 55.w,
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: "$imageURL$roomAvatar",
                      fit: BoxFit.cover,
                      width: 55.w,
                      height: 55.w,
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(left: 10.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: [
                            Text(
                              "$roomUsername ",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: HexColor("#eeeeee"),
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                            Button(
                              onPressed: _followChannel,
                              color: isFollow ? Colors.white : aFFBB937A,
                              border: Border.all(color: aFFBB937A, width: 0.5),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(3)),
                              gradient: isFollow
                                  ? null
                                  : const LinearGradient(
                                      //渐变位置
                                      begin: Alignment.topRight, //右上
                                      end: Alignment.bottomLeft, //左下
                                      stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                                      //渐变颜色[始点颜色, 结束颜色]
                                      colors: [aFFCDB4A0, aFFBB937A],
                                    ),
                              child: Container(
                                alignment: Alignment.center,
                                padding: EdgeInsets.only(bottom: 2.w),
                                width: 40.w,
                                height: 20.w,
                                child: Text(
                                  isFollow ? "已关注" : "关  注",
                                  maxLines: 1,
                                  style: TextStyle(
                                      color:
                                          isFollow ? aFFBB937A : Colors.white,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          roomCompanyName,
                          maxLines: 1,
                          style: TextStyle(
                              color: HexColor("#eeeeee"),
                              fontSize: 12.sp,
                              overflow: TextOverflow.clip,
                              fontWeight: FontWeight.w600),
                        )
                      ],
                    ),
                  ),
                )
              ],
            )
          : Container(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#666666"),
      body: SafeArea(
        child: isJoined
            ? Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        remoteUid.isEmpty
                            ? AgoraVideoView(
                                controller: VideoViewController.remote(
                                  rtcEngine: _engine,
                                  canvas: VideoCanvas(uid: broadcasterUid),
                                  connection: RtcConnection(
                                      channelId: widget.channelId),
                                ),
                              )
                            : Positioned.fill(
                                top: 80.h,
                                child: GridView.count(
                                  crossAxisCount: remoteUid.length + 1 >= 3
                                      ? 3
                                      : remoteUid.length + 1,
                                  childAspectRatio: 0.9, //显示区域宽高相等
                                  children: _getVideoView(),
                                ),
                              ),
                        RtcAnimationView(
                          key: keyRtcAnimation,
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            margin: EdgeInsets.only(top: 4.w, right: 4.w),
                            height: 55.w,
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back),
                                  color: Colors.white,
                                  onPressed: () => Get.back(),
                                ),
                                _buildRoomUser(),
                                Expanded(
                                  child: Row(
                                    children: [
                                      // SizedBox(
                                      //   width: 40,
                                      //   child: Center(
                                      //       child: IconButton(
                                      //     color: Colors.white,
                                      //     icon:
                                      //         const Icon(Icons.favorite_border),
                                      //     onPressed: () {},
                                      //   )),
                                      // ),
                                      Expanded(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            const Icon(
                                              Icons.person_outline,
                                              color: Colors.white,
                                            ),
                                            Text(
                                              online.toString(),
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12.sp),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // IconButton(
                                      //   icon: const Icon(Icons.share),
                                      //   color: Colors.white,
                                      //   onPressed: () {},
                                      // )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        RtcMessageDashboradView(key: keyRtcMessageDashborad),
                        Visibility(
                          visible: !sendVisible,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 50.0,
                              padding: const EdgeInsets.all(5),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: _onPressFocus,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: Colors.black12,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Text("说点什么...",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12)),
                                      ),
                                    ),
                                  ),
                                  RtcMicAudienceView(
                                    key: keyRtcMicAudience,
                                    onChanged: _onRtcMicAudienceChange,
                                  ),
                                  RtcShopDashboradView(
                                    channelId: widget.channelId,
                                    onChanged: (String? value) {},
                                  ),
                                  RtcGiftDashboradView(
                                    key: keyRtcGiftDashborad,
                                    channelId: widget.channelId,
                                    onChanged: _onRtcGiftChange,
                                  ),
                                  InkWell(
                                    onTap: _onLikeChange,
                                    child: Container(
                                      width: 35,
                                      height: 35,
                                      margin: const EdgeInsets.only(
                                          left: 4.0, right: 4.0),
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: Colors.black38,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(20.0),
                                        ),
                                      ),
                                      child: Icon(
                                        isLike
                                            ? Icons.thumb_up_alt
                                            : Icons.thumb_up_off_alt,
                                        color: Colors.white,
                                        size: 22.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  Offstage(
                    offstage: !sendVisible,
                    child: Container(
                      height: 50.h,
                      padding:
                          EdgeInsets.only(left: 5.w, right: 5.w, bottom: 10.h),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: messageController,
                              focusNode: _sendFocus,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                hintText: '说点什么...',
                                hintStyle: TextStyle(
                                  color: HexColor("#999999"),
                                ),
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _onInputSend,
                            child: const Text('发送'),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              )
            : Container(),
      ),
    );
  }
}
