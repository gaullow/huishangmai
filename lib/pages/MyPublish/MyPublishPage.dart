import 'package:hsm/common/BaseState.dart';
import 'package:hsm/pages/MyPublish/CreatADPage.dart';
import 'package:hsm/pages/MyPublish/CreatNotificationPage.dart';

import 'CreatConsultationPage.dart';
import 'CreatDynamicPage.dart';
import 'MediaCollectListPage.dart';
import 'MediaViewListPage.dart';

Tab _tabBarItem(String title, {bool showRightImage = true}) {
  return Tab(
    child: SizedBox(
      width: 84.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Center(
              child: Text(title),
            ),
          ),

          ///分割符自定义，可以放任何widget
          showRightImage
              ? Container(
                  width: 1,
                  margin: const EdgeInsets.only(top: 15, bottom: 15),
                  color: aFFADADAD,
                )
              : Container(
                  width: 1,
                  margin: const EdgeInsets.only(top: 15, bottom: 15),
                )
        ],
      ),
    ),
  );
}

class MyPublishPage extends StatefulWidget {
  const MyPublishPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyPublishPageState createState() {
    MyPublishPageState state = MyPublishPageState();
    state.isShowLoading = false;
    return state;
  }
}

class MyPublishPageState extends BaseState<MyPublishPage> {
  late TabController tabController;
  List<Tab> tabs = <Tab>[
    _tabBarItem('商机广告'),
    _tabBarItem('发布动态'),
    _tabBarItem('发布资讯'),
    _tabBarItem('发布通知'),
    _tabBarItem('商机收藏'),
    _tabBarItem('浏览记录', showRightImage: false),
  ];

  @override
  void initData() {
    tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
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
          "我的发布",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      // SingleChildScrollView
      body: Column(
        children: <Widget>[
          Material(
            color: Colors.white,
            child: SingleChildScrollView(
              child: TabBar(
                tabs: tabs,
                isScrollable: true,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorColor: aFFBB937A,
                labelColor: aFFBB937A,
                unselectedLabelColor: aFFADADAD,
                controller: tabController,
                indicatorWeight: 2.w,
                labelPadding: EdgeInsets.zero,
                indicatorPadding:
                    EdgeInsets.only(left: 2.w, bottom: 0.5, right: 2.w),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                const CreatADPage(),
                const CreatDynamicPage(),
                const CreatConsultationPage(),
                const CreatNotificationPage(),
                const MediaCollectListPage(),
                const MediaViewListPage(),
              ],
            ),
          )
        ],
      ),
    );
  }
}
