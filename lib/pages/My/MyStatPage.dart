import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BalanceInfoResponse.dart';
import 'package:hsm/model/RegionAgent.dart';

class MyStatPage extends StatefulWidget {
  final BalanceInfo balanceInfo;
  const MyStatPage({Key? key, required this.balanceInfo}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MyStatPage> {
  RegionAgentStat stat = RegionAgentStat();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadData() async {
    final result = await NetWork.getWithTokenHttp(Api.regionAgentStat);
    if (result["code"] == 1) {
      stat = RegionAgentStat.fromMap(result["data"]);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#f7f6fb"),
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
          "收支统计",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: 100.w,
              ),
              child: Image.asset(
                "收支统计-1.png".imgAssts,
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.all(10.w),
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(const Radius.circular(13)),
              ),
              child: Column(
                children: [
                  Column(
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 15.w),
                        child: Text(
                          "累计已收益金额",
                          style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(bottom: 20.w),
                        child: Text(
                          "¥${(widget.balanceInfo.totalIncome / 100).toStringAsFixed(2)}",
                          style: TextStyle(
                              fontSize: 30.sp,
                              color: aFFBC947B,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: aFFF1F1F1, width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.incomeOrg / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "群主分润累计收益",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 50.w,
                          color: aFFF1F1F1,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.incomeShare / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "分享社群/名片收益",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: aFFF1F1F1, width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.incomeDynamic / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "查看动态累计收益",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 50.w,
                          color: aFFF1F1F1,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.incomeAdvertise / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "查看广告累计收益",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.only(left: 10.w, right: 10.w, bottom: 10.w),
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(const Radius.circular(13)),
              ),
              child: Column(
                children: [
                  Column(
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 15.w),
                        child: Text(
                          "累计已支出金额",
                          style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(bottom: 20.w),
                        child: Text(
                          "¥${(widget.balanceInfo.totalExpense / 100).toStringAsFixed(2)}",
                          style: TextStyle(
                              fontSize: 30.sp,
                              color: aFFBC947B,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: aFFF1F1F1, width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.expenseDynamic / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "发布动态累计支出",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 50.w,
                          color: aFFF1F1F1,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "¥${(widget.balanceInfo.expenseAdvertise / 100).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "发布广告累计支出",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: 100.w,
              ),
              child: Image.asset(
                "收支统计-2.png".imgAssts,
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.only(left: 10.w, right: 10.w, bottom: 10.w),
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(const Radius.circular(13)),
              ),
              child: Column(
                children: [
                  Column(
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 15.w),
                        child: Text(
                          "区域代理总收益",
                          style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(bottom: 20.w),
                        child: Text(
                          "¥${(widget.balanceInfo.incomeAgenter / 100).toStringAsFixed(2)}",
                          style: TextStyle(
                              fontSize: 30.sp,
                              color: aFFBC947B,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: aFFF1F1F1, width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "${stat.total ?? 0}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "我的区域用户总数",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 50.w,
                          color: aFFF1F1F1,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                margin:
                                    EdgeInsets.only(top: 20.w, bottom: 10.w),
                                child: Text(
                                  "${stat.add ?? 0}",
                                  style: TextStyle(
                                      fontSize: 24.sp, color: aFFBC947B),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 20.w),
                                child: Text(
                                  "区域昨日新增用户数",
                                  style: TextStyle(
                                      fontSize: 14.sp, color: Colors.black38),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
