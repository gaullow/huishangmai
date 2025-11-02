import 'package:hsm/common/BaseState.dart';

import 'MySecurityCollectPage.dart';
import 'MySecurityFuwuxieyiPage.dart';
import 'MySecurityPermissionPage.dart';
import 'MySecurityThirdpartyPage.dart';
import 'MySecurityYinsibaohuPage.dart';

class MySecurityPage extends StatefulWidget {
  const MySecurityPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MySecurityPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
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
          "安全中心",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MySecurityFuwuxieyiPage())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '服务协议',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MySecurityYinsibaohuPage())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '隐私政策',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MySecurityPermissionPage())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '应用权限说明',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MySecurityCollectPage())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '个人信息清单',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.h,
                    child: InkWell(
                      onTap: () => {Get.to(const MySecurityThirdpartyPage())},
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '第三方共享清单',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            color: Colors.black38,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
