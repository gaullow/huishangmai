import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/model/RtcChannel.dart';
import 'package:hsm/model/RtcToken.dart';

import 'rtc_base.dart';

const pkLimit = 1;

class RtcPkDashboradView extends StatefulWidget {
  final RtcEngineEx engine;
  final ValueChanged<RtcMetaData> onChanged;

  const RtcPkDashboradView({
    Key? key,
    required this.engine,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcPkDashboradState();
}

class RtcPkDashboradState extends State<RtcPkDashboradView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<RtcChannelItem> channelList = [];
  Set<String> current = {};
  List<RtcMetaData> pkList = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _tabController = TabController(length: 2, vsync: this);
    _fetchChannel();
  }

  Future<void> _fetchChannel() async {
    var response =
        await NetWork.getWithTokenHttp(Api.rtcChannelList, {"isFriend": true});
    if (response["code"] == 1) {
      RtcChannelListResponseEntity res =
          RtcChannelListResponseEntity.fromMap(response);
      if (res.data!.isNotEmpty) {
        setState(() {
          channelList = res.data!;
        });
      }
    }
  }

  Future<bool> addOrUpdatePkItem(UserData user, MetaType metaType) async {
    // showToast("加入pk: ${user.username}");
    var item = pkList.firstWhereOrNull((e) => e.user.id == user.id);
    if (item == null) {
      if (pkList.length >= pkLimit) {
        return false;
      }
      setState(() {
        pkList.add(RtcMetaData(user: user, metaType: metaType));
      });
    } else {
      setState(() {
        pkList[pkList.indexOf(item)] =
            RtcMetaData(user: user, metaType: metaType);
      });
    }
    return true;
  }

  Future<bool> updatePkItem(UserData user, MetaType metaType) async {
    var item = pkList.firstWhereOrNull((e) => e.user.id == user.id);
    if (item != null) {
      setState(() {
        pkList[pkList.indexOf(item)] =
            RtcMetaData(user: user, metaType: metaType);
      });
      return true;
    }
    return false;
  }

  removePkItemByCode(String code) {
    var item = pkList.firstWhereOrNull((e) => e.user.code == code);
    if (item != null) {
      setState(() {
        pkList.remove(item);
      });
    }
  }

  removePkItemByUid(int rUid) {
    removePkItemByCode(rUid.toString());
  }

  Future<void> _onRequest(
      void Function(void Function()) setState, String channelId) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定发起交流请求吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () async {
                setState(() {
                  current.add(channelId);
                });
                Navigator.of(context).pop();
                await _fetchToken(channelId);
                var data = RtcMetaData(
                    user: globalUserData!, metaType: MetaType.pkRequest);
                widget.onChanged(data);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchToken(String channelId) async {
    var response = await NetWork.postWithTokenHttp(Api.rtcToken, {
      "channelId": channelId,
      "roleNum": ClientRoleType.clientRoleBroadcaster.value()
    });
    if (response["code"] == 1) {
      RtcTokenResponseEntity res = RtcTokenResponseEntity.fromMap(response);
      var pkChannel =
          RtcConnection(channelId: channelId, localUid: res.data!.uid!);

      await widget.engine.joinChannelEx(
        token: res.data?.token ?? "",
        connection: pkChannel,
        options: const ChannelMediaOptions(),
      );
    }
  }

  Widget _buildChannelItem(void Function(void Function()) setState, int index) {
    return Container(
      height: 40.h,
      margin: EdgeInsets.all(2.w),
      alignment: Alignment.center,
      child: Row(
        children: [
          SizedBox(
            width: 200.w,
            child: Text(
              channelList[index].username!,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14.sp,
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    if (!current.contains(channelList[index].id!)) {
                      _onRequest(setState, channelList[index].id!);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: current.contains(channelList[index].id!)
                          ? Colors.green
                          : Colors.red,
                      borderRadius: BorderRadius.all(
                        Radius.circular(30.0),
                      ),
                    ),
                    child: Text(
                      current.contains(channelList[index].id!)
                          ? "等待连接"
                          : "发起连接",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(void Function(void Function()) setState, RtcMetaData item) {
    if (item.metaType == MetaType.pkRequest) {
      return Container(
        height: 40.h,
        margin: EdgeInsets.all(2.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            SizedBox(
              width: 200.w,
              child: Text(
                item.user.username,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: InkWell(
                      onTap: () {
                        // showToast("拒绝");
                        var data = RtcMetaData(
                            user: item.user, metaType: MetaType.pkClose);
                        widget.onChanged(data);
                        setState(() {
                          pkList.remove(item);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: HexColor('#ff5e25'),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(30.0),
                          ),
                        ),
                        child: Text(
                          "拒绝",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // showToast("连接");
                      var data = RtcMetaData(
                          user: item.user, metaType: MetaType.pkAccept);
                      widget.onChanged(data);
                      pkList[pkList.indexOf(item)] = data;
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15.0, vertical: 8.0),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.all(
                          Radius.circular(30.0),
                        ),
                      ),
                      child: Text(
                        "连接",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      );
    } else if (item.metaType == MetaType.pkConnect) {
      return Container(
        height: 40.h,
        margin: EdgeInsets.all(2.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            SizedBox(
              width: 200.w,
              child: Text(
                item.user.username,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      var data = RtcMetaData(
                          user: item.user, metaType: MetaType.pkClose);
                      widget.onChanged(data);
                      setState(() {
                        pkList.remove(item);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: HexColor('#ff5e25'),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(30.0),
                        ),
                      ),
                      child: Text(
                        "关闭连接",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        height: 40.h,
        margin: EdgeInsets.all(2.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            SizedBox(
              width: 200.w,
              child: Text(
                item.user.username,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  _showMicDashborad() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(builder:
            (BuildContext context, void Function(void Function()) setState) {
          return Container(
            height: 400.h,
            padding: EdgeInsets.only(top: 10.w, left: 10.w, right: 10.w),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(children: [
              SizedBox(
                height: 20.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: () => {Navigator.of(context).pop()},
                      child: Icon(
                        Icons.close,
                        color: Colors.black54,
                        size: 16.sp,
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 30.h,
                child: TabBar(
                  controller: _tabController,
                  padding: EdgeInsets.zero,
                  indicatorColor: Colors.red, // 下划线颜色
                  indicatorWeight: 2, // 下划线大小
                  indicatorPadding: EdgeInsets.symmetric(
                      horizontal: 80.w), // 可以根据每个tab的宽度设置padding来调整下划线的宽度
                  tabs: [
                    Tab(
                        child: Text(
                      "连线列表",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontSize: 14.sp,
                      ),
                    )),
                    Tab(
                        child: Text(
                      "直播列表",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontSize: 14.sp,
                      ),
                    )),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    CustomScrollView(
                      slivers: <Widget>[
                        SliverFixedExtentList(
                          itemExtent: 40.h,
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              return _buildItem(
                                  setState,
                                  pkList
                                      .where((e) =>
                                          e.metaType == MetaType.pkConnect)
                                      .toList()[index]);
                            },
                            childCount: pkList
                                .where((e) => e.metaType == MetaType.pkConnect)
                                .length,
                          ),
                        ),
                        SliverFixedExtentList(
                          itemExtent: 40.h,
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              return _buildItem(
                                  setState,
                                  pkList
                                      .where((e) =>
                                          e.metaType == MetaType.pkAccept)
                                      .toList()[index]);
                            },
                            childCount: pkList
                                .where((e) => e.metaType == MetaType.pkAccept)
                                .length,
                          ),
                        ),
                        SliverFixedExtentList(
                          itemExtent: 40.h,
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              return _buildItem(
                                  setState,
                                  pkList
                                      .where((e) =>
                                          e.metaType == MetaType.pkRequest)
                                      .toList()[index]);
                            },
                            childCount: pkList
                                .where((e) => e.metaType == MetaType.pkRequest)
                                .length,
                          ),
                        ),
                      ],
                    ),
                    ListView.builder(
                      itemCount: channelList.length,
                      itemBuilder: (context, index) {
                        return _buildChannelItem(setState, index);
                      },
                    ),
                  ],
                ),
              )
            ]),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _showMicDashborad,
      child: Container(
        width: 35,
        height: 35,
        margin: const EdgeInsets.only(left: 4.0, right: 4.0),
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
      ),
    );
  }
}
