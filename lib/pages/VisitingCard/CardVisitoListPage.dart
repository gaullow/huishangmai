import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../common/UserAvatarWidget.dart';

class CardVisitoListPage extends StatefulWidget {
  final String? userId;

  const CardVisitoListPage({Key? key, this.userId}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CardVisitoListPageState createState() {
    CardVisitoListPageState state = CardVisitoListPageState();
// state.isShowLoading = false;
    return state;
  }
}

class CardVisitoListPageState extends BaseState<CardVisitoListPage> {
  List<CardVisitor> cardVisitorList = [];
  var cardVisitorNum = 0.obs;
  int cardVisitorcurrent = 1;
  int cardVisitorpageSize = 20;
  final RefreshController refreshController = RefreshController();

  ///到访人数
  getCardVisitor([bool isnew = true]) async {
    if (isnew) {
      cardVisitorcurrent = 1;
      cardVisitorList.clear();
    }
    var response = await NetWork.getWithTokenHttp(Api.userMyvisito, {
      "current": cardVisitorcurrent,
      "pageSize": cardVisitorpageSize,
      "userId": widget.userId,
    });
    if (response["code"] == 1) {
      CardVisitorResponse res = CardVisitorResponse.fromMap(response);
      cardVisitorList.addAll(res.data);
      cardVisitorNum.value = res.total;

      cardVisitorcurrent++;
      refreshController.loadComplete();
      if (res.data.length < cardVisitorpageSize) {
        refreshController.loadNoData();
      }
    } else {
      refreshController.loadNoData();
    }
    refreshController.refreshCompleted();

    dismissLoading();
  }

  @override
  void initData() {
    getCardVisitor();
  }

  Widget initView(BuildContext context) {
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
                popWidget();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "名片访客",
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
        enablePullUp: true,
        onRefresh: () {
          getCardVisitor(true);
        },
        onLoading: () {
          getCardVisitor(false);
        },
        child: ListView.separated(
            padding: EdgeInsets.all(12.w),
            itemCount: cardVisitorList.length,
            separatorBuilder: (BuildContext context, int index) {
              return SizedBox(
                height: 8.w,
              );
            },
            itemBuilder: itemBuilder),
      ),
    );
  }

  Widget? itemBuilder(BuildContext context, int index) {
    CardVisitor cardVisitor = cardVisitorList[index];
    return Button(
      onPressed: () {
        pushWidget(VisitingCardPage(
          userId: cardVisitor.id,
        ));
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.all(2.rdus)),
        child: Row(
          children: <Widget>[
            ClipOval(
              child: UserAvatarWidget(
                size: Size(36.w, 36.w),
                avatar: cardVisitor.avatar.imgURL,
                userId: cardVisitor.id,
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 2.w, left: 8.w),
              child: Text(
                cardVisitor.username,
                maxLines: 1,
                style: TextStyle(fontSize: 14.sp, color: aFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
