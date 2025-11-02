import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/LoginResponse.dart';

import './rtc_base.dart';

const micLimit = 8;

class RtcMicDashboradView extends StatefulWidget {
  final ValueChanged<RtcMetaData> onChanged;

  const RtcMicDashboradView({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcMicDashboradState();
}

class RtcMicDashboradState extends State<RtcMicDashboradView> {
  List<RtcMetaData> micList = [];

  @override
  void initState() {
    super.initState();
  }

  Future<bool> addOrUpdateMicItem(UserData user, MetaType metaType,
      {int? streamId}) async {
    var item = micList.firstWhereOrNull((e) => e.user.id == user.id);
    if (item == null) {
      if (micList.length >= micLimit) {
        return false;
      }
      setState(() {
        micList.add(
            RtcMetaData(user: user, metaType: metaType, streamId: streamId));
      });
    } else {
      setState(() {
        micList[micList.indexOf(item)] =
            RtcMetaData(user: user, metaType: metaType, streamId: streamId);
      });
    }
    return true;
  }

  removeMicItemByCode(String code) {
    setState(() {
      var item = micList.firstWhereOrNull((e) => e.user.code == code);

      if (item != null) {
        micList.remove(item);
      }
    });
  }

  removeMicItemByUid(int uid) {
    removeMicItemByCode(uid.toString());
  }

  Widget _buildItem(void Function(void Function()) setState, RtcMetaData item) {
    if (item.metaType == MetaType.audienceMicRequest) {
      return Container(
        height: 20.h,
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
                  fontSize: 16.sp,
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
                        var data = RtcMetaData(
                            user: item.user,
                            metaType: MetaType.broadcasterMicRefuse,
                            streamId: item.streamId);
                        widget.onChanged(data);
                        setState(() {
                          micList.remove(item);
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
                      var data = RtcMetaData(
                          user: item.user,
                          metaType: MetaType.broadcasterMicAccept,
                          streamId: item.streamId!);
                      widget.onChanged(data);
                      setState(() {
                        micList[micList.indexOf(item)] = data;
                      });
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
    } else if (item.metaType == MetaType.audienceMicJoin) {
      return Container(
        height: 20.h,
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
                  fontSize: 16.sp,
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
                          user: item.user,
                          metaType: MetaType.connectMicClose,
                          streamId: item.streamId);
                      widget.onChanged(data);
                      setState(() {
                        micList.remove(item);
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
                        "关闭连麦",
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
        height: 20.h,
        margin: EdgeInsets.all(2.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            SizedBox(
              width: 200.w,
              child: Text(
                item.user.username!,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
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
            height: 300.h,
            padding: EdgeInsets.only(top: 10.w, left: 10.w, right: 10.w),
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
                      Text(
                        "连麦列表",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontSize: 16.sp,
                        ),
                      ),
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
                Expanded(
                  child: CustomScrollView(
                    slivers: <Widget>[
                      SliverFixedExtentList(
                        itemExtent: 40.h,
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            return _buildItem(
                                setState,
                                micList
                                    .where((e) =>
                                        e.metaType == MetaType.audienceMicJoin)
                                    .toList()[index]);
                          },
                          childCount: micList
                              .where(
                                  (e) => e.metaType == MetaType.audienceMicJoin)
                              .length,
                        ),
                      ),
                      SliverFixedExtentList(
                        itemExtent: 40.h,
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            return _buildItem(
                                setState,
                                micList
                                    .where((e) =>
                                        e.metaType ==
                                        MetaType.broadcasterMicAccept)
                                    .toList()[index]);
                          },
                          childCount: micList
                              .where((e) =>
                                  e.metaType == MetaType.broadcasterMicAccept)
                              .length,
                        ),
                      ),
                      SliverFixedExtentList(
                        itemExtent: 40.h,
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            return _buildItem(
                                setState,
                                micList
                                    .where((e) =>
                                        e.metaType ==
                                        MetaType.audienceMicRequest)
                                    .toList()[index]);
                          },
                          childCount: micList
                              .where((e) =>
                                  e.metaType == MetaType.audienceMicRequest)
                              .length,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
          Icons.settings_voice,
          color: Colors.white,
          size: 22.0,
        ),
      ),
    );
  }
}
