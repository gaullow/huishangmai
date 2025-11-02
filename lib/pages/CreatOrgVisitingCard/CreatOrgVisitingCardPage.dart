import 'package:hsm/common/BaseState.dart';

import 'CreatOrgPage.dart';
import 'CreatVisitingCardPage.dart';

class CreatOrgVisitingCardPage extends StatefulWidget {
  const CreatOrgVisitingCardPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatOrgVisitingCardPageState createState() {
    CreatOrgVisitingCardPageState state = CreatOrgVisitingCardPageState();
    state.isShowLoading = false;
    return state;
  }
}

Tab _tabBarItem(String title, {bool showRightImage = true}) {
  return Tab(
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
  ));
}

class CreatOrgVisitingCardPageState
    extends BaseState<CreatOrgVisitingCardPage> {
  List<Tab> tabs = <Tab>[
    _tabBarItem('创建社群'),
    _tabBarItem('创建名片', showRightImage: false)
  ];
  List<Widget> tabBarViewChilds = [CreatOrgPage(), CreatVisitingCardPage()];

  late TabController tabController;
  @override
  void initData() {
    if (globalUserData?.isCard != true) {
      tabController =
          TabController(initialIndex: 1, length: tabs.length, vsync: this);
    } else {
      tabController =
          TabController(initialIndex: 0, length: tabs.length, vsync: this);
    }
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
          "免费创建",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: <Widget>[
          Material(
            color: Colors.white,
            child: TabBar(
              enableFeedback: true,
              tabs: tabs,
              // isScrollable: true,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorColor: aFFBB937A,
              labelColor: aFFBB937A,
              unselectedLabelColor: aFFADADAD,
              controller: tabController,
              indicatorWeight: 2.w,
              labelPadding: EdgeInsets.zero,
              indicatorPadding:
                  EdgeInsets.only(left: 2.w, bottom: 0.5, right: 2.w),
              onTap: (index) {
                if (globalUserData?.isCard != true && index == 0) {
                  showToast("创建名片后才能创建社群");
                  tabController.index = 1;
                } else if (index == 1 && globalUserData?.isCard == true) {
                  showToast("您已创建名片请到我的页面进行编辑");
                  tabController.index = 0;
                }
              },
            ),
          ),
          Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              controller: tabController,
              children: tabBarViewChilds,
            ),
          )
        ],
      ),
    );
  }
}
