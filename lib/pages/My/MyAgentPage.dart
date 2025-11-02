import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/RegionAgent.dart';

class MyAgentPage extends StatefulWidget {
  const MyAgentPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MyAgentPage> {
  RegionAgent agent = RegionAgent();
  bool loading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _onSave() async {
    if (loading) return;
    loading = true;
    final result =
        await NetWork.postWithTokenHttp(Api.regionAgentApprove, agent.toMap());
    if (result["code"] == 1) {
      showToast("申请区域代理成功");
      Get.back();
    }
    loading = false;
  }

  Widget getItemWidget(
      {required String title,
      required Widget rightWidget,
      bool isMust = false,
      Widget? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          color: Colors.white,
          padding: EdgeInsets.only(top: 10.w, bottom: 10.w, right: 10.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                ),
                child: isMust
                    ? Text.rich(
                        TextSpan(
                            text: "* ",
                            style: TextStyle(color: aFFF80202, fontSize: 14.sp),
                            children: [
                              TextSpan(
                                text: title,
                                style: TextStyle(
                                    color: HexColor("#333333"),
                                    fontSize: 14.sp),
                              )
                            ]),
                      )
                    : Text(
                        title,
                        style: TextStyle(
                            color: HexColor("#333333"), fontSize: 14.sp),
                      ),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.centerRight,
                  child: rightWidget,
                ),
              ),
            ],
          ),
        ),
        subtitle ?? Container(),
        Container(
          height: 0.48.w,
          width: double.infinity,
          color: HexColor("#F1F1F1"),
        )
      ],
    );
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = Colors.black45,
      String hitText = "",
      Color hitTextColor = Colors.black45,
      void Function(String? str)? onChanged,
      TextInputAction textInputAction = TextInputAction.next,
      int maxLength = 24,
      int? maxLines,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
      ),
      child: TextField(
        textAlign: TextAlign.right,
        controller: TextEditingController(text: initText),
        maxLines: maxLines, //or null
        style: TextStyle(
          color: textColor,
          fontSize: 12.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: textInputAction,
        inputFormatters: inputFormats,
        decoration: getInputDecoration(hitText, hitTextColor: hitTextColor),
        onChanged: (str) {
          if (onChanged != null) {
            onChanged(str);
          }
        },
      ),
    );
  }

  InputDecoration getInputDecoration(String hintText,
      {Color hitTextColor = Colors.black45}) {
    return InputDecoration(
      isCollapsed: true,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.only(
        top: 8.w,
        bottom: 8.w,
        left: 8.w,
      ),
      hintText: hintText,
      hintStyle: TextStyle(color: hitTextColor, fontSize: 12.sp),
    );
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
          "代理合作",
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
                maxHeight: 3000.w,
              ),
              child: Image.asset(
                "代理合作.png".imgAssts,
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
              child: Stack(
            children: [
              Container(
                margin: EdgeInsets.only(top: 18.h),
                child: Column(
                  children: <Widget>[
                    getItemWidget(
                      title: "姓名",
                      isMust: true,
                      rightWidget: Container(
                        padding: EdgeInsets.only(
                          left: 8.w,
                        ),
                        child: getInPutWidget("", onChanged: (str) {
                          agent.realName = str;
                        }),
                      ),
                    ),
                    getItemWidget(
                      title: "微信号",
                      isMust: true,
                      rightWidget: Container(
                        padding: EdgeInsets.only(
                          left: 8.w,
                        ),
                        child: getInPutWidget("", onChanged: (str) {
                          agent.wechat = str;
                        }),
                      ),
                    ),
                    getItemWidget(
                      title: "代理区域",
                      isMust: true,
                      rightWidget: Container(
                        padding: EdgeInsets.only(
                          left: 8.w,
                        ),
                        child: getInPutWidget("", onChanged: (str) {
                          agent.region = str;
                        }),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 10.w, bottom: 20.w),
                      child: Button(
                        onPressed: _onSave,
                        color: aFFBB937A,
                        border: Border.all(color: aFFBB937A, width: 0.5),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(3)),
                        gradient: const LinearGradient(
                          //渐变位置
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                          //渐变颜色[始点颜色, 结束颜色]
                          colors: [aFFCDB4A0, aFFBB937A],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(bottom: 2.w),
                          width: 100.w,
                          height: 35.w,
                          child: Text(
                            "提交申请",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Center(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.w),
                  decoration: BoxDecoration(
                    color: aFFBB937A,
                    gradient: const LinearGradient(
                      //渐变位置
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                      //渐变颜色[始点颜色, 结束颜色]
                      colors: [aFFCDB4A0, aFFBB937A],
                    ),
                    borderRadius: BorderRadius.all(
                      Radius.circular(30.w),
                    ),
                  ),
                  child: Text(
                    "代理申请",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              )
            ],
          )),
        ],
      ),
    );
  }
}
