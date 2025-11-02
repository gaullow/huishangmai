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
import 'widgets/rtc_mic_dashborad.dart';
import 'widgets/rtc_pk_dashborad.dart';
import 'widgets/rtc_shop_dashborad.dart';

class RtcLiveBroadcaster extends StatefulWidget {
  const RtcLiveBroadcaster({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<RtcLiveBroadcaster> {
  String channelId = globalUserData!.id;
  String roomUsername = "";
  String roomAvatar = "";
  String roomZhiwei = "";
  String roomCompanyName = "";

  ClientRoleType role = ClientRoleType.clientRoleBroadcaster;
  // ClientRoleType role = ClientRoleType.clientRoleAudience;

  GlobalKey<RtcMessageDashboradState> keyRtcMessageDashborad = GlobalKey();
  GlobalKey<RtcMicDashboradState> keyRtcMicDashborad = GlobalKey();
  GlobalKey<RtcPkDashboradState> keyRtcPkDashborad = GlobalKey();
  GlobalKey<RtcAnimationState> keyRtcAnimation = GlobalKey();

  late final RtcEngineEx _engine;
  late RtcConnection _channel;

  bool isJoined = false, switchCamera = true, switchRender = true;
  int online = 1;
  int localUid = 0;
  List<int> remoteUid = [];
  late int localStreamId;

  @override
  void initState() {
    super.initState();
    Wakelock.enable();

    _initEngine();
  }

  @override
  void dispose() {
    super.dispose();
    _dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannelEx(connection: _channel);
    await _engine.release();
  }

  Future<void> _initEngine() async {
    // Future.delayed(const Duration(seconds: 2), () {
    //   keyRtcPkDashborad.currentState
    //       ?.addOrUpdatePkItem(globalUserData!, MetaType.pkRequest);
    //   keyRtcMicDashborad.currentState?.addOrUpdateMicItem(
    //       globalUserData!, MetaType.audienceMicRequest,
    //       streamId: 0);
    // });

    _engine = createAgoraRtcEngineEx();
    await _engine.initialize(const RtcEngineContext(
      appId: rtcAppId,
    ));

    _engine.registerEventHandler(RtcEngineEventHandler(
      onError: (ErrorCodeType err, String msg) {
        // logSink.log('[onError] err: $err, msg: $msg');
      },
      onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
        // showToast("成功加入直播间:${connection.localUid}");
        // logSink.log(
        //     '[onJoinChannelSuccess] connection: ${connection.toJson()} elapsed: $elapsed');
        if (connection.channelId == channelId) {
          setState(() {
            isJoined = true;
          });
        }
      },
      onLeaveChannel: (RtcConnection connection, RtcStats stats) {
        // logSink.log(
        //     '[onLeaveChannel] connection: ${connection.toJson()} stats: ${stats.toJson()}');
        if (connection.channelId == channelId) {
          setState(() {
            isJoined = false;
          });
        }
      },
      onUserJoined: (RtcConnection connection, int rUid, int elapsed) {
        _userJoined();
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
    await _engine.enableLocalAudio(true);
    await _engine.enableLocalVideo(true);
    await _engine.startPreview();

    // 设置频道场景
    await _engine
        .setChannelProfile(ChannelProfileType.channelProfileLiveBroadcasting);
    // 设置用户角色为主播(观众不能发消息)
    await _engine.setClientRole(role: role);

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

    // await _engine.setVideoEncoderConfiguration(
    //   const VideoEncoderConfiguration(
    //     dimensions: VideoDimensions(width: 640, height: 360),
    //     frameRate: 15,
    //     bitrate: 0,
    //   ),
    // );

    await _fetchToken(true);
  }

  Future<void> _onMessageReply(
      MetaType metaType, String metaData, int streamId) async {
    var mes = "$metaType&<>&$metaData";

    final data = Uint8List.fromList(utf8.encode(mes));
    await _engine.sendStreamMessage(
        streamId: streamId, data: data, length: data.length);
  }

  Future<void> _onMessageSend(MetaType metaType, String metaData) async {
    var mes = "$metaType&<>&$metaData";

    final data = Uint8List.fromList(utf8.encode(mes));
    await _engine.sendStreamMessage(
        streamId: localStreamId, data: data, length: data.length);
  }

  Future<void> _onMessageSendWithUser(MetaType metaType, UserData user) async {
    var metaData = json.encode(user.toMap());
    _onMessageSend(metaType, metaData);
  }

  Future<void> _onMessageReceive(String message, {int? streamId}) async {
    var messages = message.split('&<>&');
    if (messages.length < 2) {
      return;
    }

    if (messages[0] == MetaType.messageTypeOnline.toString()) {
      _sendOnline(streamId!);
    } else if (messages[0] == MetaType.audienceLike.toString()) {
      _onReceiveLike(messages[1]);
    } else if (messages[0] == MetaType.messageTypeInfo.toString()) {
      keyRtcMessageDashborad.currentState?.addMessage(messages[1]);
    } else if (messages[0] == MetaType.audienceGiftSend.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = RtcMetaDataGift.fromMap(valueMap);
      _onRtcGiftChange(body);
    } else if (messages[0] == MetaType.audienceMicRequest.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);

      var isOk = await keyRtcMicDashborad.currentState?.addOrUpdateMicItem(
          body, MetaType.audienceMicRequest,
          streamId: streamId);
      // 连接上限
      if (!isOk!) {
        _onMessageSendWithUser(MetaType.connectMicClose, body);
      }
    } else if (messages[0] == MetaType.audienceMicJoin.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);
      var rUid = int.parse(body.code);

      keyRtcMicDashborad.currentState?.addOrUpdateMicItem(
          body, MetaType.audienceMicJoin,
          streamId: streamId);

      if (!remoteUid.contains(rUid)) {
        setState(() {
          remoteUid.add(rUid);
        });
      }
    } else if (messages[0] == MetaType.connectMicClose.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      final body = UserData.fromMap(valueMap);
      var rUid = int.parse(body.code);

      keyRtcMicDashborad.currentState?.removeMicItemByCode(body.code);
      setState(() {
        remoteUid.remove(rUid);
      });
    } else if (messages[0] == MetaType.pkRequest.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      // 请求方
      final user = UserData.fromMap(valueMap);

      var isOk = await keyRtcPkDashborad.currentState
          ?.addOrUpdatePkItem(user, MetaType.pkRequest);
      // 连接上限
      if (!isOk!) {
        _onMessageSendWithUser(MetaType.pkClose, globalUserData!);
      }
    } else if (messages[0] == MetaType.pkAccept.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      // 同意方
      final user = UserData.fromMap(valueMap);

      var isOk = await keyRtcPkDashborad.currentState
          ?.addOrUpdatePkItem(user, MetaType.pkConnect);
      // 连接上限
      if (isOk!) {
        var rUid = int.parse(user.code);
        if (!remoteUid.contains(rUid)) {
          setState(() {
            remoteUid.add(rUid);
          });
        }
        _onMessageSendWithUser(MetaType.pkConnect, globalUserData!);
      } else {
        _onMessageSendWithUser(MetaType.pkClose, globalUserData!);
      }
    } else if (messages[0] == MetaType.pkConnect.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      // 请求方
      final user = UserData.fromMap(valueMap);

      var isOk = await keyRtcPkDashborad.currentState
          ?.updatePkItem(user, MetaType.pkConnect);
      if (isOk!) {
        var rUid = int.parse(user.code);
        if (!remoteUid.contains(rUid)) {
          setState(() {
            remoteUid.add(rUid);
          });
        }
      }
    } else if (messages[0] == MetaType.pkClose.toString()) {
      Map<String, dynamic> valueMap = json.decode(messages[1]);
      // 关闭方
      final user = UserData.fromMap(valueMap);
      if (user.id != channelId) {
        var pkChannel = RtcConnection(channelId: user.id, localUid: localUid);
        _engine.leaveChannelEx(connection: pkChannel);
      }

      keyRtcPkDashborad.currentState?.removePkItemByCode(user.code);

      var rUid = int.parse(user.code);
      setState(() {
        remoteUid.remove(rUid);
      });
    }
  }

  Future<void> _userJoined() async {
    setState(() {
      online += 1;
    });
  }

  Future<void> _userOffline(int rUid) async {
    if (online > 1) {
      setState(() {
        online -= 1;
      });
    }

    if (remoteUid.contains(rUid)) {
      keyRtcMicDashborad.currentState?.removeMicItemByUid(rUid);
      keyRtcPkDashborad.currentState?.removePkItemByUid(rUid);
      setState(() {
        remoteUid.remove(rUid);
      });
    }
  }

  Future<void> _sendOnline(int streamId) async {
    var mes = "${MetaType.messageTypeOnline}&<>&$online";
    final data = Uint8List.fromList(utf8.encode(mes));
    await _engine.sendStreamMessage(
        streamId: streamId, data: data, length: data.length);
  }

  Future<void> _fetchToken(bool needJoinChannel) async {
    var response = await NetWork.postWithTokenHttp(Api.rtcToken, {
      "channelId": channelId,
      "roleNum": role.value(),
    });
    if (response["code"] == 1) {
      RtcTokenResponseEntity res = RtcTokenResponseEntity.fromMap(response);
      if (needJoinChannel) {
        localUid = res.data!.uid!;
        _channel = RtcConnection(channelId: channelId, localUid: localUid);

        await _engine.joinChannelEx(
          token: res.data?.token ?? "",
          connection: _channel,
          options: ChannelMediaOptions(
            // 设置频道场景
            channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
            // 设置用户角色为主播
            clientRoleType: role,
            publishCameraTrack: true,
            publishMicrophoneTrack: true,
          ),
        );

        // await _engine.updateChannelMediaOptionsEx(
        //     options: const ChannelMediaOptions(
        //         publishMicrophoneTrack: true, publishCameraTrack: true),
        //     connection: _channel);

        localStreamId = await _engine.createDataStream(
            const DataStreamConfig(syncWithAudio: false, ordered: false));
      } else {
        await _engine.renewToken(res.data?.token ?? "");
      }

      setState(() {
        roomUsername = res.data!.roomUsername!;
        roomAvatar = res.data!.roomAvatar!;
        roomZhiwei = res.data!.roomZhiwei!;
        roomCompanyName = res.data!.roomCompanyName!;
      });
    }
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

  Future<void> _onRtcGiftChange(RtcMetaDataGift value) async {
    if (value.gift!.gold! >= 500) {
      keyRtcAnimation.currentState?.addAniHigh("$imageURL${value.gift!.gif!}");
    } else {
      keyRtcAnimation.currentState?.addAniLow("$imageURL${value.gift!.gif!}");
    }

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

  Future<void> _switchCamera() async {
    await _engine.switchCamera();
    setState(() {
      switchCamera = !switchCamera;
    });
  }

  Widget _buildVideoViewItem(int index) {
    return Container(
      child: index == 0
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
                canvas: VideoCanvas(uid: remoteUid[index - 1]),
                connection: RtcConnection(channelId: channelId),
              ),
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
                        Text(
                          "$roomUsername $roomZhiwei",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: HexColor("#eeeeee"),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          roomCompanyName,
                          maxLines: 1,
                          style: TextStyle(
                              color: HexColor("#eeeeee"),
                              overflow: TextOverflow.clip,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600),
                        )
                      ],
                    ),
                  ),
                ),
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
        child: Stack(
          children: [
            remoteUid.isEmpty
                ? AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: _engine,
                      canvas: const VideoCanvas(uid: 0),
                      // useFlutterTexture: true,
                      // useAndroidSurfaceView: true,
                    ),
                  )
                : Positioned.fill(
                    top: 80.h,
                    child: GridView.count(
                      crossAxisCount:
                          remoteUid.length + 1 >= 3 ? 3 : remoteUid.length + 1,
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
                height: 55.w,
                margin: EdgeInsets.only(top: 4.w),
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
                          // Container(
                          //   width: 30.w,
                          //   color: Colors.blue,
                          //   child: IconButton(
                          //     icon: const Icon(Icons.flip_camera_android),
                          //     color: Colors.white,
                          //     onPressed: _switchCamera,
                          //   ),
                          // ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  color: Colors.white,
                                ),
                                Text(
                                  online.toString(),
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.flip_camera_android),
                            color: Colors.white,
                            onPressed: _switchCamera,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            RtcMessageDashboradView(key: keyRtcMessageDashborad),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                height: 50,
                padding: const EdgeInsets.all(5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    RtcMicDashboradView(
                      key: keyRtcMicDashborad,
                      onChanged: (RtcMetaData value) async {
                        if (value.metaType == MetaType.broadcasterMicAccept ||
                            value.metaType == MetaType.broadcasterMicRefuse) {
                          _onMessageReply(
                              value.metaType, value.user.code, value.streamId!);
                        } else if (value.metaType == MetaType.connectMicClose) {
                          _onMessageSendWithUser(value.metaType, value.user);
                        }
                      },
                    ),
                    RtcShopDashboradView(
                      channelId: channelId,
                      // role: ClientRoleType.clientRoleBroadcaster,
                      onChanged: (String? value) {},
                    ),
                    isJoined
                        ? RtcPkDashboradView(
                            key: keyRtcPkDashborad,
                            engine: _engine,
                            onChanged: (RtcMetaData value) {
                              if (value.metaType == MetaType.pkClose) {
                                if (value.user.id != channelId) {
                                  var pkChannel = RtcConnection(
                                      channelId: value.user.id,
                                      localUid: localUid);
                                  _engine.leaveChannelEx(connection: pkChannel);
                                }
                              }
                              _onMessageSendWithUser(
                                  value.metaType, value.user);
                            },
                          )
                        : Container(
                            width: 35,
                            height: 35,
                            margin:
                                const EdgeInsets.only(left: 4.0, right: 4.0),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.all(
                                Radius.circular(20.0),
                              ),
                            ),
                            child: const Icon(
                              Icons.diversity_2_outlined,
                              color: Colors.white,
                              size: 22.0,
                            ),
                          )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
