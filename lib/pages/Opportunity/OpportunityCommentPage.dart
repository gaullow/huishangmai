import 'dart:async';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CommentResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 评论列表
class OpportunityCommentPage extends StatefulWidget {
  final String mediaId;
  final String mediaType;
  const OpportunityCommentPage(
      {Key? key, required this.mediaId, required this.mediaType})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<OpportunityCommentPage> {
  final RefreshController refreshController = RefreshController();
  int current = 1;
  int pageSize = 20;
  List<CommentItem> commentList = [];
  bool loading = false;

  String refId = "";
  bool sendVisible = false;
  final FocusNode _sendFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // 创建一个界面变化的观察者
    _loadData(true);
  }

  @override
  void dispose() {
    super.dispose();
  }

  ///列表
  _loadData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      commentList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.commentList, {
      "mediaId": widget.mediaId,
    });
    if (response["code"] == 1) {
      CommentResponse res = CommentResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        setState(() {
          commentList.addAll(res.data);
        });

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
  }

  _onPressFocus() {
    refId = "";
    _showSend();
  }

  _onPressUnfocus() {
    _sendFocus.unfocus();
    sendVisible = false;
    setState(() {});
  }

  _showSend() {
    sendVisible = true;
    setState(() {});
    // 获取焦点
    Timer(const Duration(milliseconds: 100), () {
      FocusScope.of(context).requestFocus(_sendFocus);
    });
  }

  Future<void> _deleteMedia(CommentItem item) async {
    if (loading) return;
    loading = true;

    final response =
        await NetWork.deleteWithTokenHttp("${Api.commentDelete}/${item.id}");
    if (response["code"] == 1) {
      showToast("删除成功");
      _loadData(true);
    }

    loading = false;
  }

  Future<void> _onDelete(CommentItem item) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定删除评论吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () {
                Navigator.of(context).pop(true);
                _deleteMedia(item);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _onMessageSend(String message) async {
    _onPressUnfocus();

    if (!message.isEmpty) {
      var body = {
        "mediaId": widget.mediaId,
        "commentType": widget.mediaType,
        "comment": message,
      };
      if (refId.isNotEmpty) {
        body["refId"] = refId;
      }
      var response = await NetWork.postWithTokenHttp(Api.commentCreate, body);
      if (response["code"] == 1) {
        showToast("发表评论成功");
        _loadData(true);
      }
    }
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
          "评论",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Stack(
          children: [
            SizedBox.expand(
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
                  slivers: _buildSlivers(),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Offstage(
                offstage: sendVisible,
                child: Container(
                  height: 40.w,
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: InkWell(
                    onTap: _onPressFocus,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 10.w),
                      decoration: BoxDecoration(
                        color: aFFF5F6F8,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "说点什么...",
                            style: TextStyle(
                              color: HexColor("#999999"),
                              fontSize: 12.sp,
                            ),
                          ),
                          Icon(
                            Icons.chat,
                            color: Colors.black26,
                            size: 22.0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: sendVisible,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 50.h,
                    color: Colors.white,
                    padding: EdgeInsets.only(
                        left: 14.w, right: 5.w, top: 5.w, bottom: 5.w),
                    child: TextField(
                      focusNode: _sendFocus,
                      textInputAction: TextInputAction.done,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.black54,
                      ),
                      decoration: InputDecoration(
                        hintText: refId.isEmpty ? '说点什么...' : '回复:',
                        hintStyle: TextStyle(
                          color: HexColor("#999999"),
                          fontSize: 12.sp,
                        ),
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
                          top: 8.w,
                          bottom: 8.w,
                        ),
                      ),
                      onSubmitted: (value) {
                        _onMessageSend(value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _buildSlivers() {
    List<Widget> slivers = [];
    for (var i = 0; i < commentList.length; i++) {
      var item = commentList[i];
      slivers.add(
        SliverToBoxAdapter(
          child: Container(
            color: Colors.white,
            padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUser(item),
                Text(
                  item.comment,
                  style: TextStyle(fontSize: 12.sp),
                ),
                _buildButton(item),
              ],
            ),
          ),
        ),
      );

      if (item.replay != null) {
        slivers.addAll(
          item.replay!.map((replay) {
            return SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.only(left: 30.w, right: 12.w, bottom: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUser(replay),
                    Text(
                      replay.comment,
                      style: TextStyle(fontSize: 12.sp),
                    ),
                    _buildButton(replay, true),
                  ],
                ),
              ),
            );
          }),
        );
      }

      if (item.isReplyTip) {
        slivers.add(
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.only(left: 12.w, bottom: 12.w),
              child: _buildRefer(item),
            ),
          ),
        );
      }
    }

    return slivers;
  }

  _buildUser(CommentItem item) {
    return Button(
      onPressed: () {
        Get.to(VisitingCardPage(
          userId: item.userId,
        ));
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(top: 6.w),
            color: Colors.white,
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: item.avatar.imgURL,
                fit: BoxFit.cover,
                width: 44.w,
                height: 44.w,
                // placeholder: (context, url) => const Center(
                //   child: CircularProgressIndicator(),
                // ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: 8.w, top: 8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        child: Text(
                          item.username,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                              color: aFF333333,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(left: 4.w, top: 2.w),
                          child: Text(
                            "/${item.zhiwei}",
                            style: TextStyle(color: aFF666666, fontSize: 11.sp),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(
                          right: 10.w,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              margin: EdgeInsets.only(
                                right: 4.w,
                              ),
                              child: ImageIcon(
                                "renzheng.png".asstsImg,
                                size: 12.w,
                                color: item.isMember ? aFFBB937A : Colors.grey,
                              ),
                            ),
                            Text(
                              item.isMember ? "已认证" : "未认证",
                              style: TextStyle(
                                  fontSize: 11.sp,
                                  color:
                                      item.isMember ? aFFBB937A : Colors.grey,
                                  fontWeight: FontWeight.w600),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.only(bottom: 2.w),
                    margin: EdgeInsets.only(top: 4.w, bottom: 10.w),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.companyName,
                            maxLines: 1,
                            style: TextStyle(
                              color: aFFADADAD,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  _buildButton(CommentItem item, [isReply = false]) {
    return Container(
      margin: EdgeInsets.only(top: 8.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
                "${item.createdAt.month}月${item.createdAt.day}日 ${item.createdAt.hour}:${item.createdAt.minute}",
                style: TextStyle(fontSize: 12.sp, color: Colors.black26)),
          ),
          item.userId == globalUserData?.id
              ? Button(
                  onPressed: () {
                    _onDelete(item);
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 10.w),
                    alignment: Alignment.center,
                    child: Text(
                      "删除",
                      style: TextStyle(fontSize: 13.sp, color: Colors.black26),
                    ),
                  ),
                )
              : Container(),
          isReply
              ? Container()
              : Button(
                  onPressed: () {
                    refId = item.id;
                    _showSend();
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      "回复",
                      style: TextStyle(fontSize: 13.sp, color: aFF333333),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  _buildRefer(CommentItem item) {
    return item.refer > 0
        ? Button(
            onPressed: () async {
              item.isReplyTip = false;
              var response = await NetWork.getWithTokenHttp(Api.commentReply, {
                "mediaId": item.id,
              });
              if (response["code"] == 1) {
                CommentResponse res = CommentResponse.fromMap(response);
                if (res.data.isNotEmpty) {
                  item.replay = res.data;
                  setState(() {});
                }
              }
            },
            child: Container(
              margin: EdgeInsets.only(left: 12.w, top: 8.w),
              child: Row(children: [
                Container(
                  width: 30.w,
                  height: 1,
                  color: Colors.black12,
                ),
                Text(
                  "展开${item.refer}条回复",
                  style: TextStyle(fontSize: 12.sp),
                ),
                Icon(
                  item.isReply
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black38,
                  size: 20,
                )
              ]),
            ),
          )
        : Container();
  }
}
