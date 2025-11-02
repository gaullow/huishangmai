import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BalanceInfoResponse.dart';

class CashOutPage extends StatefulWidget {
  final BalanceInfo balanceInfo;
  final bool isGold;

  const CashOutPage({Key? key, required this.balanceInfo, this.isGold = false})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CashOutPageState createState() {
    CashOutPageState state = CashOutPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CashOutPageState extends BaseState<CashOutPage> {
  late TextEditingController CashOutTextController = TextEditingController();
  late TextEditingController AaliPayNumTextController = TextEditingController();

  tradeWithdrawAlipayBalance() async {
    double? amt = double.tryParse(CashOutTextController.text);
    if (amt == null || amt == 0) {
      showToast("请填写正确的金额");
      return;
    }
    if (!widget.isGold && (amt > widget.balanceInfo.balance)) {
      showToast("提现金额大于待提现金额");
      return;
    }
    if (widget.isGold && (amt > widget.balanceInfo.gold)) {
      showToast("提现金币数量大于待提现金币数量");
      return;
    }
    if (!AaliPayNumTextController.text.isEmail &&
        !AaliPayNumTextController.text.isPhoneNumber) {
      showToast("请填写正确的支付宝账号");
      return;
    }
    if (widget.isGold) {
      var response = await NetWork.postWithTokenHttp(
          Api.tradeWithdrawAlipayGold,
          {"account": AaliPayNumTextController.text, "gold": amt.toInt()});
      if (response["code"] == 1) {
        showToast("提现成功 请注意查收");
        widget.balanceInfo.balance -= amt;
        popWidget();
      }
    } else {
      var response = await NetWork.postWithTokenHttp(
          Api.tradeWithdrawAlipayBalance, {
        "account": AaliPayNumTextController.text,
        "amt": (amt * 100).toInt()
      });
      if (response["code"] == 1) {
        showToast("提现成功 请注意查收");
        widget.balanceInfo.balance -= amt;
        popWidget();
      }
    }
  }

  @override
  void initData() {}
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
          widget.isGold ? "金币提现" : "收益提现",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Image.asset(
              "txtop.png".imgAssts,
              width: double.infinity,
            ),
            Container(
              margin: EdgeInsets.only(top: 30.w),
              child: Text(
                widget.isGold
                    ? "金币 ${widget.balanceInfo.gold}"
                    : "￥${widget.balanceInfo.balance}",
                style: TextStyle(fontSize: 30.sp, color: aFFBB937A),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 10.w, bottom: 30.w),
              child: Text(
                widget.isGold ? "账户金币" : "账户余额",
                style: TextStyle(fontSize: 13.sp, color: aFFBB937A),
              ),
            ),
            Container(
              width: double.infinity,
              height: 1.w,
              color: Colors.black12,
            ),
            Container(
              margin: EdgeInsets.only(top: 30.w),
              constraints: BoxConstraints(maxWidth: 240.w),
              child: TextField(
                  // padding: EdgeInsets.all(4.w),
                  // cursorHeight: 12.w,
                  controller: CashOutTextController,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: aFFBB937A,
                    // textBaseline: TextBaseline.alphabetic,
                    fontSize: 18.sp,
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    isCollapsed: true,
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    contentPadding: EdgeInsets.only(
                        top: 10.w, left: 16.w, bottom: 10.w, right: 16.w),
                    hintText: widget.isGold ? "请输入金币数量" : "请输入提现金额",
                    hintStyle:
                        TextStyle(color: "#FFCDB39F".toColor, fontSize: 18.sp),
                    prefixIcon: widget.isGold
                        ? Image.asset("jinbiguanli.png".imgAssts, width: 30.w)
                        : Text(
                            "￥",
                            style: TextStyle(fontSize: 30.sp, color: aFFBB937A),
                          ),
                  ),
                  onSubmitted: (text) {}),
            ),
            Container(
              margin: EdgeInsets.only(top: 10.w, bottom: 30.w),
              child: Button(
                onPressed: () {
                  setState(() {
                    CashOutTextController.text = widget.isGold
                        ? "${widget.balanceInfo.gold}"
                        : "${widget.balanceInfo.balance}";
                  });
                },
                child: Text("全部提现",
                    style: TextStyle(fontSize: 13.sp, color: aFFBB937A)),
              ),
            ),
            Container(
              width: double.infinity,
              height: 1.w,
              color: Colors.black12,
            ),
            Container(
              margin: EdgeInsets.only(top: 57.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    child: Text(
                      "提现至",
                      style: TextStyle(fontSize: 13.sp, color: aFF333333),
                    ),
                  ),
                  Container(
                    child: Image.asset(
                      "alipayLogo.png".imgAssts,
                      height: 26.w,
                    ),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 77.w),
              constraints: BoxConstraints(maxWidth: 198.w),
              child: TextField(
                  // padding: EdgeInsets.all(4.w),
                  // cursorHeight: 12.w,
                  controller: AaliPayNumTextController,
                  textInputAction: TextInputAction.done,
                  // keyboardType: TextInputType.number,
                  style: TextStyle(
                    color: aFF333333,
                    // textBaseline: TextBaseline.alphabetic,
                    fontSize: 18.sp,
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  // inputFormatters: <TextInputFormatter>[
                  //   LengthLimitingTextInputFormatter(1200) //限制长度
                  // ],
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    isCollapsed: true,
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      // borderRadius: BorderRadius.all(28.rdus),
                    ),
                    contentPadding: EdgeInsets.only(
                        top: 10.w, left: 16.w, bottom: 10.w, right: 16.w),
                    hintText: "请输入支付宝账号",
                    hintStyle: TextStyle(color: aFF333333, fontSize: 18.sp),
                  ),
                  onSubmitted: (text) {}),
            ),
            Container(
              margin: EdgeInsets.only(top: 40.w),
              color: "#FFF5F6FA".toColor,
              child: Column(
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.only(top: 40.w),
                    child: Button(
                      onPressed: () {
                        tradeWithdrawAlipayBalance();
                      },
                      child: Container(
                        margin: EdgeInsets.only(top: 26.w, bottom: 71.w),
                        padding: EdgeInsets.only(
                            left: 77.w, top: 14.w, right: 77.w, bottom: 14.w),
                        decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: [0.0, 1.0],
                              colors: [aFFCDB4A0, aFFBB937A],
                            ),
                            borderRadius: BorderRadius.all(3.w.rdus)),
                        child: Text("二小时内到账   确认提现",
                            style: TextStyle(
                                color: Colors.white, fontSize: 18.sp)),
                      ),
                    ),
                  ),
                  if (globa_isShow)
                    Container(
                      margin: EdgeInsets.only(
                        left: 12.w,
                        right: 12.w,
                      ),
                      child: Image.asset("shouyishuoming.png".imgAssts,
                          width: double.infinity),
                    ),
                  if (globa_isShow)
                    Container(
                      child: Image.asset("tixianbom.png".imgAssts,
                          width: double.infinity),
                    ),
                  Container(
                    margin: EdgeInsets.only(top: 14.w, bottom: 100.w),
                    child: Text(
                      "杭州会商脉网络技术有限公司\n拥有最终解释权",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.sp, color: aFF666666),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
