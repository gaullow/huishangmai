import 'package:hsm/common/BaseState.dart';
import 'package:hsm/pages/MyResources/InviteOrgPage.dart';
import 'package:hsm/pages/MyResources/MyOrgViewDIdPage.dart';

import 'AccessionApplyForPage.dart';
import 'AllianceApplicationPage.dart';
import 'AlliedOrgPage.dart';
import 'MyFollowOrgPage.dart';
import 'MyJoinPage.dart';
import 'MyCreateOrgPage.dart';

class MyResourcesPage extends StatefulWidget {
  const MyResourcesPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MyResourcesPageState createState() {
    MyResourcesPageState state = MyResourcesPageState();
    state.isShowLoading = false;
    return state;
  }
}

class MyResourcesPageState extends BaseState<MyResourcesPage> {
  GetXMyResourcesController getXMyResourcesController =
      Get.put(GetXMyResourcesController());

  late Map<String, Widget> buttonMap = {
    "入群申请": AccessionApplyForPage(),
    "邀请入群": InviteOrgPage(),
    "结盟申请": AllianceApplicationPage(),
    "我创建的": MyCreateOrgPage(),
    "我加入的": MyJoinPage(),
    "我结盟的": AlliedOrgPage(),
    "我关注的": MyFollowOrgPage(),
    "社群\n浏览记录": MyOrgViewDIdPage()
  };
  var selectTitle = 0.obs;
  late List ringtWidgetList = buttonMap.values.toList();

  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0.0,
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
        title: Text(
          "我的资源",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      // SingleChildScrollView
      body: NestedScrollView(
          headerSliverBuilder: headerSliverBuilder, body: getBody()),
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
          leading: Container(),
          bottom: PreferredSize(
              preferredSize: Size.fromHeight(130.w), child: Container()),
          flexibleSpace: Column(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 16.w),
                width: double.infinity,
                child: Image.asset(
                  "wodeziyuanLogo.png".imgAssts,
                  fit: BoxFit.fitWidth,
                ),
              )
            ],
          ),
        ),
      ),
      SliverPersistentHeader(
        delegate: MySliverDelegate(
          minHeight: 44.w,
          maxHeight: 44.w,
          child: Container(
            alignment: Alignment.center,
            height: 28.w,
            color: Colors.white,
            padding: EdgeInsets.only(left: 8.w, right: 8.w),
            child: TextField(
              // padding: EdgeInsets.all(4.w),
              // cursorHeight: 12.w,
              textInputAction: TextInputAction.search,
              keyboardType: TextInputType.text,
              style: TextStyle(
                // color: ThemeCfg.textBlack,
                // textBaseline: TextBaseline.alphabetic,
                fontSize: 12.sp,
              ),
              autocorrect: false,
              enableSuggestions: false,
              // inputFormatters: <TextInputFormatter>[
              //   LengthLimitingTextInputFormatter(1200) //限制长度
              // ],
              decoration: InputDecoration(
                  fillColor: aFFF7F6FB, // 设置输入框背景色为灰色
                  filled: true,
                  isCollapsed: true,
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(28.rdus),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(28.rdus),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(28.rdus),
                  ),
                  contentPadding:
                      EdgeInsets.only(top: 10.w, left: 8.w, bottom: 10.w),
                  hintText: "请输入搜索词",
                  hintStyle: TextStyle(color: aFF666666, fontSize: 12.sp),
                  prefixIconConstraints:
                      BoxConstraints(maxWidth: 44.w, maxHeight: 32.w),
                  prefixIcon: Container(
                    margin: EdgeInsets.only(left: 8.w, right: 4.w),
                    child: Image.asset("search.png".imgAssts,
                        width: 14.w, height: 14.w),
                  ),
                  suffixIcon: Container(
                    margin: EdgeInsets.only(right: 14.w),
                    child: Button(
                      child: Text(
                        "搜索",
                        style: TextStyle(
                            color: aFFBC947B,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  suffixIconConstraints:
                      BoxConstraints(maxWidth: 44.w, maxHeight: 32.w)),
              onChanged: (value) {
                getXMyResourcesController.search.value = value;
              },
            ),
          ),
        ),
        pinned: true,
      ),
    ];
  }

  getBody() {
    return Row(
      children: [
        Container(
          width: 75.w,
          margin: EdgeInsets.only(bottom: 0.w),
          child: Obx(
            () => ListView(
              children: getLeftButton(),
            ),
          ),
        ),
        Expanded(child: Obx(() => ringtWidgetList[selectTitle.value])),
      ],
    );
  }

  getLeftButton() {
    List<Widget> buttons = [];
    int index = 0;
    List<String> keys = buttonMap.keys.toList();
    buttonMap.forEach((key, value) {
      buttons.add(
        Button(
          onPressed: () {
            selectTitle.value = keys.indexOf(key);
          },
          child: Container(
            padding: EdgeInsets.only(
              left: 13.w,
              top: 20.w,
              right: 13.w,
            ),
            decoration: BoxDecoration(
              color: selectTitle.value == index ? Colors.white : aFFF7F6FB,
              borderRadius: BorderRadius.only(
                  topRight: (index == 0 || selectTitle.value + 1 == index
                      ? 13.w.rdus
                      : Radius.zero),
                  bottomRight: (selectTitle.value - 1 == index
                      ? 13.w.rdus
                      : Radius.zero)),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  key,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: selectTitle.value == index ? aFFBB937A : aFF333333,
                      fontSize: 12.sp,
                      fontWeight: selectTitle.value == index
                          ? FontWeight.w600
                          : FontWeight.w500),
                ),
                Container(
                  margin: EdgeInsets.only(top: 3.w, bottom: 18.w),
                  width: 18.w,
                  height: 1.5.w,
                  color: selectTitle.value == index ? aFFBB937A : aFFF7F6FB,
                ),
                Container(
                  width: 57.w,
                  height: 1.w,
                  color: Colors.white,
                )
              ],
            ),
          ),
        ),
      );
      index++;
    });
    return buttons;
  }
}
