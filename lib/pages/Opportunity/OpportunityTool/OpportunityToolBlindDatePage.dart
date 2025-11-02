import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';

class OpportunityToolBlindDatePage extends StatefulWidget {
  const OpportunityToolBlindDatePage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolBlindDatePageState createState() {
    OpportunityToolBlindDatePageState state =
        OpportunityToolBlindDatePageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolBlindDatePageState
    extends BaseState<OpportunityToolBlindDatePage> {
  @override
  void initData() {}
  Widget initView(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   automaticallyImplyLeading: false,
      //   backgroundColor: Colors.white,
      //   leading: Builder(
      //     builder: (BuildContext context) {
      //       return
      //         tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      //       );
      //     },
      //   ),
      //   elevation: 0.0,
      //   title: Text(
      //     "高端相亲",
      //     style: TextStyle(
      //         color: aFF333333, fontSize: 18.sp, fontWeight: FontWeight.w600),
      //   ),
      // ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image:
              DecorationImage(image: "xiangqin.jpg".asstsImg, fit: BoxFit.fill),
        ),
        child: Column(
          children: <Widget>[
            Container(
              margin: EdgeInsets.only(top: topPadding),
              width: double.infinity,
              alignment: Alignment.topLeft,
              child: IconButton(
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  popWidget();
                },
              ),
            ),
            Container(
              child: Text(
                "高端相亲说明",
                style: TextStyle(fontSize: 18.sp),
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 24.w),
              child: Text(
                "1、男方净资产要求300万以上，女方净资产要求100万以上，且同意尽调。年龄限24-50岁之间无不良嗜好的单身男女。\n\n2、需缴纳入会费66600元，一年不限次数在约定的时间到指定合作咖啡厅/茶室对接，茶饮全年全部免费。\n\n3、如一年内匹配对接不成功，则仅退还33300元。\n\n4、请先添加红娘微信进行初步沟通后，缴纳费用后，方可邀请进入相亲平台",
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 24.w),
              child: Button(
                padding: EdgeInsets.only(
                    left: 24.w, right: 24.w, top: 6.w, bottom: 6.w),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: "hui-yao6688"));
                  showToast("复制完成");
                },
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 1.0],
                  colors: ["#FECEDA".toColor, "#DE6880".toColor],
                ),
                child: Text(
                  "点击复制微信",
                  style: TextStyle(color: Colors.black54, fontSize: 18.sp),
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 64.w),
              child: Button(
                padding: EdgeInsets.only(
                    left: 24.w, right: 24.w, top: 6.w, bottom: 6.w),
                onPressed: () {
                  showToast("你并未被邀请进入");
                },
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 1.0],
                  colors: ["#FECEDA".toColor, "#DE6880".toColor],
                ),
                child: Text(
                  "进入高端相亲",
                  style: TextStyle(color: Colors.black54, fontSize: 18.sp),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
