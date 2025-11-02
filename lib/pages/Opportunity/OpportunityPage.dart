import 'package:hsm/common/BaseState.dart';
import 'package:hsm/pages/Opportunity/OpportunityAdPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityConsultationPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityDynamicPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityToolsPage.dart';

Tab _tabBarItem(String title, String subTitle) {
  return Tab(
      child: Column(
    children: <Widget>[
      Text(
        title,
        style: TextStyle(fontSize: 14.sp),
      ),
      Container(
        margin: EdgeInsets.only(top: 8.w),
        child: Text(
          subTitle,
          style: TextStyle(fontSize: 9.sp),
        ),
      )
    ],
  ));
}

class OpportunityPage extends StatefulWidget {
  const OpportunityPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityPageState createState() {
    OpportunityPageState state = OpportunityPageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityPageState extends BaseState<OpportunityPage> {
  late TabController tabController;
  List<Tab> tabs = <Tab>[
    _tabBarItem('商机广告', "定向行业人群查看"),
    _tabBarItem('商友动态', "你的圈子商友可见"),
    _tabBarItem('社群资讯', "所有用户均可查看"),
    if (globa_isShow) _tabBarItem('商务工具', "助您事业蓬勃发展"),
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
        elevation: 0.0,
        title: Text(
          "商机",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      // SingleChildScrollView
      body: NestedScrollView(
          headerSliverBuilder: headerSliverBuilder,
          body: TabBarView(
            controller: tabController,
            children: [
              OpportunityAdPage(),
              OpportunityDynamicPage(),
              OpportunityConsultationPage(),
              if (globa_isShow) OpportunityToolsPage(),
            ],
          )),
    );
  }

  List<Widget> headerSliverBuilder(
      BuildContext context, bool innerBoxIsScrolled) {
    return [
      SliverOverlapAbsorber(
        handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        sliver: SliverAppBar(
          backgroundColor: Colors.white,
          forceElevated: innerBoxIsScrolled,
          bottom: PreferredSize(
              preferredSize: Size.fromHeight(110.w), child: Container()),
          flexibleSpace: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(
                  left: 15.w,
                  right: 15.w,
                ),
                width: double.infinity,
                child: Image.asset(
                  "shangjiLogo.png".imgAssts,
                  fit: BoxFit.fitWidth,
                ),
              )
            ],
          ),
        ),
      ),
      SliverPersistentHeader(
        delegate: MySliverDelegate(
          minHeight: 60.w,
          maxHeight: 60.w,
          child: Container(
            margin: EdgeInsets.only(bottom: 10.w),
            color: Colors.white,
            alignment: Alignment.center,
            child: TabBar(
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
            ),
          ),
        ),
        pinned: true,
      ),
    ];
  }
}
