import 'package:hsm/common/BaseState.dart';

import 'RtcRoom.dart';
import 'MyRtcFollow.dart';

class RtcHome extends StatefulWidget {
  const RtcHome({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<RtcHome> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() {
    if (globalUserData == null) {
      showToast("请先登录");
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                Get.back();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "直播间",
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
                color: Colors.white,
                margin: EdgeInsets.only(top: 10.0),
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                ),
                child: Column(
                  children: [
                    Container(
                      height: 70.h,
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: aFFF1F1F1, width: .5)),
                      ),
                      child: InkWell(
                        onTap: () => {Get.to(const RtcRoom())},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '进入我的直播间',
                                style: TextStyle(
                                    color: aFF333333, fontSize: 14.sp),
                              ),
                            ),
                            Image.asset(
                              "rarr.png".imgAssts,
                              width: 5.w,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 70.h,
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: aFFF1F1F1, width: .5)),
                      ),
                      child: InkWell(
                        onTap: () => {Get.to(const MyRtcFollow())},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '我关注的直播间',
                                style: TextStyle(
                                    color: aFF333333, fontSize: 14.sp),
                              ),
                            ),
                            Image.asset(
                              "rarr.png".imgAssts,
                              width: 5.w,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
          )
        ],
      ),
    );
  }
}
