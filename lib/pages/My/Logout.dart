import 'package:hsm/common/BaseState.dart';

class LogoutPage extends StatefulWidget {
  const LogoutPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<LogoutPage> {
  bool loading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> logout() async {
    if (loading) return;
    loading = true;
    final result = await NetWork.postWithTokenHttp(Api.authUserLogout);
    if (result["code"] == 1) {
      showToast("注销成功");
      globalUserData = null;
      Serialization.deleteUser();
      Get.back();
    }
    loading = false;
  }

  Future<void> _onLogout() async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定注销账户吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () {
                Navigator.of(context).pop(true);
                logout();
              },
            ),
          ],
        );
      },
    );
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
          "账户注销",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.w),
              child: Text(
                '以下信息将被清空且无法找回',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 16.sp,
                ),
              ),
            ),
            Container(
              height: 160.h,
              width: double.infinity,
              margin: EdgeInsets.only(
                  left: 10.w, right: 10.w, top: 20.h, bottom: 10.h),
              padding: EdgeInsets.only(top: 16.w, left: 10.w, right: 10.w),
              color: HexColor("#eeeeee"),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '1 身份账号信息',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '2 交易记录',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '3 个人隐私信息',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '4 发布记录、评论等',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.h),
              child: Text(
                '当前账号的粉丝将无法继续关注你或通过该账号与你互动',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 10.h),
              child: Text(
                '注销该账号后，你将无法再使用本账号，也将无法找回当前账号中及与账号相关的任信息',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14.sp,
                ),
              ),
            ),
            SizedBox(
              width: 360.w,
              child: ElevatedButton(
                onPressed: _onLogout,
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all(HexColor("#BC947B")), //背景颜色
                  foregroundColor:
                      MaterialStateProperty.all(Colors.white), //字体颜色
                  overlayColor:
                      MaterialStateProperty.all(const Color(0xffFFF8E5)), // 高亮色
                  shadowColor:
                      MaterialStateProperty.all(const Color(0xffffffff)), //阴影颜色
                  elevation: MaterialStateProperty.all(0), //阴影值
                  textStyle: MaterialStateProperty.all(
                      const TextStyle(fontSize: 12)), //字体
                  side: MaterialStateProperty.all(const BorderSide(
                      width: 1, color: Color(0xffffffff))), //边框
                  shape: MaterialStateProperty.all(
                    const StadiumBorder(
                        side: BorderSide(
                      //设置 界面效果
                      style: BorderStyle.solid,
                      color: Color(0xffFF7F24),
                    )),
                  ),
                  //圆角弧度/圆形弧度
                ),
                child: const Text('确定注销'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
