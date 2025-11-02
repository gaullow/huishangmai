import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MyCollectionFriendPage extends StatefulWidget {
  const MyCollectionFriendPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyCollectionFriendPageState createState() {
    MyCollectionFriendPageState state = MyCollectionFriendPageState();
// state.isShowLoading = false;
    return state;
  }
}

class MyCollectionFriendPageState extends BaseState<MyCollectionFriendPage> {
  final RefreshController refreshController = RefreshController();
  List<CardVisitor> collectionFriendList = [];
  GetXMyNetWorkController getXMyNetWorkController = Get.find();
  int current = 1;
  int pageSize = 20;

  ///收藏的用户
  getUserMycollect([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      collectionFriendList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.userMycollect, {
      "current": current,
      "pageSize": pageSize,
      "search": getXMyNetWorkController.search.value
    });
    if (response["code"] == 1) {
      CardVisitorResponse res = CardVisitorResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        collectionFriendList.addAll(res.data);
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
  void initData() {
    ever(getXMyNetWorkController.search, (callback) => getUserMycollect(true));
    getUserMycollect(true);
  }

  Widget initView(BuildContext context) {
    return SmartRefresher(
      controller: refreshController,
      header: WaterDropMaterialHeader(
        distance: 60.w,
      ),
      enablePullUp: true,
      onRefresh: () {
        getUserMycollect(true);
      },
      onLoading: () {
        getUserMycollect();
      },
      child: ListView.separated(
        itemCount: collectionFriendList.length,
        separatorBuilder: (BuildContext context, int index) {
          return Container();
        },
        itemBuilder: (BuildContext context, int index) {
          CardVisitor item = collectionFriendList[index];
          return getApplyMeItemBuilder(item, index);
        },
      ),
    );
  }

  ///申请加入我管理群的人
  getApplyMeItemBuilder(CardVisitor friend, int index) {
    return Button(
      onPressed: () {
        pushWidget(VisitingCardPage(
          userId: friend.id,
        ));
      },
      child: Container(
        padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
        // decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.vertical(
        //         top: index == 0 ? 13.rdus : Radius.zero,
        //         bottom: index == businessOrgWaitList.length - 1
        //             ? 13.rdus
        //             : Radius.zero)),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(top: 6.w),
                  color: Colors.white,
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: friend.avatar.imgURL,
                      fit: BoxFit.cover,
                      width: 44.w,
                      height: 44.w,
                      // placeholder: (context, url) => const Center(
                      //   child: CircularProgressIndicator(),
                      // ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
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
                                friend.username,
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
                                  "/${friend.zhiwei}",
                                  style: TextStyle(
                                      color: aFF666666, fontSize: 11.sp),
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
                                      color: friend.isMember
                                          ? aFFBB937A
                                          : Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    friend.isMember ? "已认证" : "未认证",
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: friend.isMember
                                            ? aFFBB937A
                                            : Colors.grey,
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
                                  friend.companyName,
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
            index == collectionFriendList.length - 1
                ? Container(
                    margin: EdgeInsets.only(top: 16.w),
                  )
                : Container(
                    margin: EdgeInsets.only(top: 16.w),
                    color: aFFF7F7F7,
                    height: 1.w,
                    width: double.infinity,
                  )
          ],
        ),
      ),
    );
  }
}
