import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BalanceInfoResponse.dart';
import 'package:hsm/model/CheckinConfirmResponse.dart';
import 'package:hsm/pages/My/CashOutPage.dart';

class MyGoldPage extends StatefulWidget {
  final BalanceInfo balanceInfo;
  const MyGoldPage({Key? key, required this.balanceInfo}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyGoldPageState createState() {
    MyGoldPageState state = MyGoldPageState();
    state.isShowLoading = false;
    return state;
  }
}

class MyGoldPageState extends BaseState<MyGoldPage> {
  List<CheckinConfirm> checkinConfirmList = [];
  int continuousCheckIn = 0;

  getCheckinList() async {
    checkinConfirmList.clear();
    var response = await NetWork.getWithTokenHttp(
      Api.checkinList,
    );
    if (response["code"] == 1) {
      CheckinConfirmResponse res = CheckinConfirmResponse.fromMap(response);
      checkinConfirmList.addAll(res.data);
      continuousCheckIn = res.total;
    }
    dismissLoading();
  }

  checkinConfirm() async {
    var response = await NetWork.postWithTokenHttp(
      Api.checkinConfirm,
    );
    if (response["code"] == 1) {
      showToast("签到成功");
      var isCheckInList =
          checkinConfirmList.where((element) => !element.isCheckIn).toList();
      isCheckInList.first.isCheckIn = true;
      widget.balanceInfo.goldCheckin += isCheckInList.first.gold;
      widget.balanceInfo.gold += isCheckInList.first.gold;
      setState(() {});
    }
  }

  @override
  void initData() {
    getCheckinList();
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
          "金币提现",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              child: Stack(
                children: [
                  SizedBox(width: 375.w, height: 486.w),
                  Positioned(
                    top: -64.w,
                    left: 0,
                    right: 0,
                    child: Image.asset(
                      "goldbac.png".imgAssts,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                  Positioned.fromRelativeRect(
                    rect: RelativeRect.fromLTRB(28.w, 268.w, 28.w, 0),
                    child: Column(
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.only(
                              left: 16.w, top: 8.w, right: 16.w, bottom: 8.w),
                          decoration: BoxDecoration(
                            color: "#FFF1F1F1".toColor,
                            borderRadius: BorderRadius.all(15.w.rdus),
                          ),
                          child: Text("已累计签到 $continuousCheckIn 天",
                              style:
                                  TextStyle(color: aFF666666, fontSize: 13.sp)),
                        ),
                        Container(
                          margin: EdgeInsets.only(top: 16.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: getSignInItems(),
                          ),
                        ),
                        Button(
                          onPressed: () {
                            checkinConfirm();
                          },
                          child: Container(
                            margin: EdgeInsets.only(top: 15.w),
                            padding: EdgeInsets.only(
                                left: 16.w, top: 8.w, right: 16.w, bottom: 8.w),
                            decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  stops: [0.0, 1.0],
                                  colors: [aFFCDB4A0, aFFBB937A],
                                ),
                                borderRadius: BorderRadius.all(15.w.rdus)),
                            child: Text("点击签到",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15.sp)),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                left: 13.w,
                right: 13.w,
                top: 16.w,
              ),
              padding: EdgeInsets.only(
                  left: 25.w, right: 13.w, top: 18.w, bottom: 22.w),
              decoration: BoxDecoration(
                color: "##FFFCF8F3".toColor,
                borderRadius: BorderRadius.all(6.w.rdus),
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        child: Text(
                          "签到金币",
                          style: TextStyle(color: aFF333333, fontSize: 15.sp),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 26.w),
                        child: Text(
                          widget.balanceInfo.goldCheckin.toString(),
                          style: TextStyle(color: aFFBB937A, fontSize: 15.sp),
                        ),
                      )
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 26.w),
                    child: Row(
                      children: <Widget>[
                        Container(
                          child: Text(
                            globa_isShow ? "直播金币" : "奖励金币",
                            style: TextStyle(color: aFF333333, fontSize: 15.sp),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 26.w),
                          child: Text(
                            widget.balanceInfo.goldLive.toString(),
                            style: TextStyle(color: aFFBB937A, fontSize: 15.sp),
                          ),
                        )
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 26.w),
                    child: Row(
                      children: <Widget>[
                        Container(
                          child: Text(
                            "累计金币",
                            style: TextStyle(color: aFF333333, fontSize: 15.sp),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 26.w),
                          child: Text(
                            widget.balanceInfo.gold.toString(),
                            style: TextStyle(color: aFFBB937A, fontSize: 15.sp),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(left: 22.w, top: 8.w),
              child: Text(
                "*会商脉的金币均可转换货币提现",
                style: TextStyle(color: aFF666666, fontSize: 12.sp),
              ),
            ),
            Container(
              margin: EdgeInsets.only(),
              child: Button(
                onPressed: () {
                  pushWidget(
                    CashOutPage(
                      balanceInfo: widget.balanceInfo,
                      isGold: true,
                    ),
                  ).then((value) {
                    setState(() {});
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(top: 26.w, bottom: 71.w),
                  padding: EdgeInsets.only(
                      left: 16.w, top: 8.w, right: 16.w, bottom: 8.w),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: [0.0, 1.0],
                        colors: [aFFCDB4A0, aFFBB937A],
                      ),
                      borderRadius: BorderRadius.all(3.w.rdus)),
                  child: Text("立即转换",
                      style: TextStyle(color: Colors.white, fontSize: 15.sp)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  getSignInItems() {
    List<Widget> itemList = [];
    for (var i = 0; i < checkinConfirmList.length; i++) {
      var item = checkinConfirmList[i];
      itemList.add(
        Container(
          height: 75.w,
          width: 39.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 1.0],
                colors: [aFFCDB4A0, aFFBB937A],
              ),
              borderRadius: BorderRadius.all(3.w.rdus)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              item.isCheckIn
                  ? Container(
                      child: Image.asset(
                        "right.png".imgAssts,
                        width: 28.w,
                      ),
                    )
                  : Container(
                      alignment: Alignment.center,
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                          image: DecorationImage(image: "numBac.png".asstsImg)),
                      child: Text(
                        "${i + 1}",
                        style: TextStyle(
                            color: "#FFCE8A39".toColor, fontSize: 12.sp),
                      ),
                    ),
              Container(
                margin: EdgeInsets.only(top: 10.w),
                child: Text(
                  "${item.gold}金币",
                  style: TextStyle(color: Colors.white, fontSize: 10.sp),
                ),
              )
            ],
          ),
        ),
      );
    }
    return itemList;
  }
}
