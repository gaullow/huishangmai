import 'package:hsm/common/BaseState.dart';
import 'package:badges/badges.dart' as badges;
import 'package:hsm/pages/Download/DownloadPage.dart';
import 'package:hsm/pages/Rtc/RtcList.dart';

import 'OpportunityTool/OpportunityToolBlindDatePage.dart';
import 'OpportunityTool/OpportunityToolConsultingPage.dart';
import 'OpportunityTool/OpportunityToolPartnershipInformationPage.dart';
import 'OpportunityTool/OpportunityToolSiteInformationPage.dart';

///商务工具
class OpportunityToolsPage extends StatefulWidget {
  const OpportunityToolsPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolsPageState createState() {
    OpportunityToolsPageState state = OpportunityToolsPageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityTool {
  final String title;
  final String icon;
  final Widget? pushWidget;
  OpportunityTool(this.title, this.icon, [this.pushWidget]);
}

class OpportunityToolsPageState extends BaseState<OpportunityToolsPage> {
  List<OpportunityTool> opportunityToolList = [
    OpportunityTool("商务咨询", "商务咨询.png", OpportunityToolConsultingPage()),
    OpportunityTool("场地信息", "场地信息.png", OpportunityToolSiteInformationPage()),
    OpportunityTool(
        "合伙信息", "合伙信息.png", OpportunityToolPartnershipInformationPage()),
    OpportunityTool("商业资料", "商业资料.png", DownloadPage()),
    OpportunityTool(
      "AI 智能",
      "头脑王者.png",
      // OpportunityToolAiPage(),
    ),
  ];
  List<OpportunityTool> heidOpportunityToolList = [
    OpportunityTool(
      "企业直播间",
      "企业直播间.png",
      RtcListPage(),
    ),
    OpportunityTool("高端相亲", "高端相亲.png", OpportunityToolBlindDatePage()),
    OpportunityTool(
      "万灵许愿树",
      "万零许愿树.png",
    ),
    OpportunityTool(
      "智商测试",
      "智商测试.png",
    ),
    OpportunityTool(
      "情商测试",
      "情商测试.png",
    ),
    OpportunityTool(
      "财商测试",
      "财商测试.png",
    ),
    OpportunityTool(
      "心理测试",
      "心理测试.png",
    ),
    OpportunityTool(
      "会展论坛",
      "会展论坛.png",
    ),
    OpportunityTool(
      "星座运势",
      "星座运势.png",
    ),
    OpportunityTool(
      "金融服务",
      "金融服务.png",
    ),
    OpportunityTool(
      "塔罗牌测试",
      "塔罗牌测试.png",
    ),
    OpportunityTool(
      "周易算命",
      "周易算命.png",
    ),
    OpportunityTool(
      "投融资平台",
      "投融资平台.png",
    ),
    OpportunityTool(
      "众筹平台",
      "众筹平台.png",
    ),
  ];
  @override
  void initData() {
    if (globa_isShow) {
      opportunityToolList.addAll(heidOpportunityToolList);
    }
  }

  Widget initView(BuildContext context) {
    return Scaffold(
        body: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: 12.w, left: 12.w, right: 12.w),
          sliver: SliverGrid.builder(
              itemCount: opportunityToolList.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8.w,
                crossAxisSpacing: 8.w,
                childAspectRatio: 1 / 1,
              ),
              itemBuilder: itemBuilder),
        )
      ],
    ));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    OpportunityTool tool = opportunityToolList[index];
    return Button(
        onPressed: () {
          if (tool.pushWidget == null) {
            showToast("开发中");
          } else {
            pushWidget(tool.pushWidget!);
          }
        },
        child: Column(
          children: <Widget>[
            badges.Badge(
              position: badges.BadgePosition.topEnd(top: -6.w, end: -12.w),
              badgeStyle: badges.BadgeStyle(
                  borderRadius: BorderRadius.circular(2.w),
                  badgeColor: aFFFF0002,
                  shape: badges.BadgeShape.square,
                  padding: EdgeInsets.all(2.w)),
              showBadge: tool.pushWidget == null,
              badgeContent: Text(
                "开发中",
                style: TextStyle(color: Colors.white, fontSize: 8.w),
              ),
              child: Image.asset(
                tool.icon.imgAssts,
                width: 46.w,
                height: 46.w,
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 8.w),
              child: Text(
                tool.title,
                style: TextStyle(
                  color: aFF333333,
                  fontSize: 11.w,
                ),
              ),
            )
          ],
        ));
  }
}
