import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/HmsMsgListResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class HsmMsgPage extends StatefulWidget {
  final String messageType;
  final String messageTitle;
  final String conversationUserId;
  const HsmMsgPage(
      {Key? key,
      required this.messageType,
      required this.messageTitle,
      required this.conversationUserId})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  HsmMsgPageState createState() {
    HsmMsgPageState state = HsmMsgPageState();
    state.isShowLoading = false;
    return state;
  }
}

class HsmMsgPageState extends BaseState<HsmMsgPage> {
  int current = 1;
  int pageSize = 20;
  final RefreshController refreshController = RefreshController();
  List<HmsMsg> hmsMsgList = [];

  ///获取消息列表
  getMsgList([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      hmsMsgList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.messageList, {"messageType": widget.messageType});
    if (response["code"] == 1) {
      HmsMsgListResponse res = HmsMsgListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        hmsMsgList.addAll(res.data);
        current++;
        refreshController.loadComplete();
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    }
    dismissLoading();
  }

  @override
  void initData() async {
    V2TimCallback markC2CMessageAsReadRes = await TencentImSDKPlugin
        .v2TIMManager
        .getMessageManager()
        .markC2CMessageAsRead(
            userID: widget.conversationUserId); // 需要设置消息已读的用户id
    if (markC2CMessageAsReadRes.code == 0) {
      // 标记成功
      print("标记成功");
    }
    getMsgList();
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
                  popWidget();
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          elevation: 0.5,
          title: Text(
            widget.messageTitle,
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: SmartRefresher(
            controller: refreshController,
            header: WaterDropMaterialHeader(
              distance: 60.w,
            ),
            enablePullDown: true,
            enablePullUp: false,
            onRefresh: () {
              getMsgList(true);
            },
            onLoading: () {
              getMsgList();
            },
            child: ListView.separated(
                itemBuilder: itemBuilder,
                separatorBuilder: separatorBuilder,
                itemCount: hmsMsgList.length)));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    HmsMsg msg = hmsMsgList[index];
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: aFFF7F7F7, width: 1.w))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            msg.title,
            style: TextStyle(fontSize: 14.sp, color: aFF333333),
          ),
          Container(
            margin: EdgeInsets.only(top: 2.w),
            // alignment: Alignment.centerRight,
            child: Text(
              msg.updatedAt.utcYmdhms,
              style: TextStyle(fontSize: 9.sp, color: aFF4C4C4C),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4.w),
            child: Text(
              msg.content,
              style: TextStyle(fontSize: 12.sp, color: aFF333333),
            ),
          ),
        ],
      ),
    );
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return Container();
  }
}
