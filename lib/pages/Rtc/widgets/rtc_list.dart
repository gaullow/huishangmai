import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/RtcChannel.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../RtcLiveAudience.dart';

class RtcList extends StatefulWidget {
  final bool isFollow;
  const RtcList({Key? key, required this.isFollow}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<RtcList> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<RtcChannelItem> channelList = [];

  @override
  void initState() {
    super.initState();
    _loadData(true);
  }

  ///列表
  _loadData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      channelList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.rtcChannelList, {
      "current": current,
      "pageSize": pageSize,
      "isFollow": widget.isFollow,
    });
    if (response["code"] == 1) {
      RtcChannelListResponseEntity res =
          RtcChannelListResponseEntity.fromMap(response);
      if (res.data!.isNotEmpty) {
        setState(() {
          appendChannels(res.data!);
        });

        current++;
        refreshController.loadComplete();
        if (res.data!.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    }
  }

  void appendChannels(List<RtcChannelItem> value) {
    var items = <RtcChannelItem>[];

    for (var v in value) {
      if (!containVideo(v)) {
        items.add(v);
      }
    }
    channelList.addAll(items);
  }

  bool containVideo(RtcChannelItem value) {
    for (var v in channelList) {
      if (v.uid == value.uid) {
        return true;
      }
    }
    return false;
  }

  Widget _buildListItem(RtcChannelItem item) {
    return Container(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () {
              Get.to(RtcLiveAudience(channelId: item.id!));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.all(
                Radius.circular(10.w),
              ),
              child: CachedNetworkImage(
                width: 183.5.w,
                height: 235.w,
                imageUrl: "$imageURL${item.image}",
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CupertinoActivityIndicator(),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(top: 4.w),
              child: Text(
                item.desc!,
                softWrap: true,
                textAlign: TextAlign.left,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30.w,
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: "$imageURL${item.avatar}",
                    fit: BoxFit.cover,
                    width: 30.w,
                    height: 30.w,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: 4.w),
                  child: Text(item.username!,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12.sp,
                      )),
                ),
              ),
              Image.asset(
                "like.png".imgAssts,
                width: 17.w,
                color: item.isFollow == true ? null : Colors.grey,
              ),
              Container(
                margin: EdgeInsets.only(left: 4.w),
                child: Text(
                  item.follow.toString(),
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 10.sp,
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SmartRefresher(
        controller: refreshController,
        header: WaterDropMaterialHeader(
          distance: 60.w,
        ),
        enablePullUp: true,
        onRefresh: () {
          _loadData(true);
        },
        onLoading: () {
          _loadData();
        },
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(8.0),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, //每行两列
                  childAspectRatio: 0.6, //显示区域宽高相等
                  mainAxisSpacing: 8.w,
                  crossAxisSpacing: 8.h,
                ),
                itemCount: channelList.length,
                itemBuilder: (context, index) {
                  return _buildListItem(channelList[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
