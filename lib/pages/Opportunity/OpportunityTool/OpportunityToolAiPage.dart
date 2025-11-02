import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/UserAvatarWidget.dart';

class AiQA {
  final bool isSelf;
  String content;
  bool isLoding;
  bool isShowAnimation;
  AiQA(this.isSelf, this.content,
      [this.isLoding = false, this.isShowAnimation = false]);
}

class TextTween extends Tween<String> {
  TextTween({String end = ''}) : super(begin: '', end: end);

  @override
  String lerp(double t) {
    // 在动画过程中 t 的值是从 0 到 1
    var cutoff = (end!.length * t).round();
    // 返回动画时钟t时刻 对应的文字。
    return end!.substring(0, cutoff);
  }
}

class OpportunityToolAiPage extends StatefulWidget {
  const OpportunityToolAiPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolAiPageState createState() {
    OpportunityToolAiPageState state = OpportunityToolAiPageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolAiPageState extends BaseState<OpportunityToolAiPage> {
  RxList<AiQA> aiQAList = RxList<AiQA>();
  late String prompt = "";
  TextEditingController textEditingController = TextEditingController();
  ScrollController scrollController = ScrollController();
  bool didSend = false;

  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return Scaffold(
        backgroundColor: "#FFF8F8F8".toColor,
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          leading: Builder(
            builder: (BuildContext context) {
              return IconButton(
                icon:
                    Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
                onPressed: () {
                  popWidget();
                },
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              );
            },
          ),
          elevation: 0.0,
          title: Text(
            "AI 智能",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: Container(
          child: Column(
            children: <Widget>[
              Expanded(
                child: Obx(() => ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.only(
                        top: 24.w, left: 12.w, right: 12.w, bottom: 44.w),
                    itemBuilder: itemBuilder,
                    separatorBuilder: separatorBuilder,
                    itemCount: aiQAList.length)),
              ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          child: getInPutWidget("", onChanged: (str) {
                            prompt = str!;
                          }),
                        ),
                      ),
                      Button(
                        onPressed: () async {
                          if (prompt.isEmpty || didSend) {
                            return;
                          }
                          didSend = true;

                          FocusScope.of(context).unfocus();
                          textEditingController.clear();
                          aiQAList.add(AiQA(true, prompt));
                          AiQA aiA = AiQA(false, "思考中请稍等...", true);
                          aiQAList.add(aiA);
                          var options = BaseOptions(
                              connectTimeout: const Duration(seconds: 240),
                              receiveTimeout: const Duration(seconds: 240),
                              headers: {
                                'token': globalUserData?.token,
                              },
                              // contentType: 'application/json',
                              responseType: ResponseType.json);
                          try {
                            var result = await Dio(options).post(
                              Api.barPprompt,
                              data: {'prompt': prompt},
                            );
                            if (result.data["code"] == 1) {
                              prompt = "";
                              aiA.content = result.data["data"];
                              aiA.isLoding = false;
                              aiA.isShowAnimation = true;
                              didSend = false;
                              setState(() {});
                              scrollController.jumpTo(
                                  scrollController.position.maxScrollExtent);
                            }
                          } catch (e) {
                            print(e);
                            didSend = false;
                          }
                        },
                        borderRadius: BorderRadius.all(Radius.circular(4.w)),
                        gradient: const LinearGradient(
                          //渐变位置
                          begin: Alignment.topRight, //右上
                          end: Alignment.bottomLeft, //左下
                          stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                          //渐变颜色[始点颜色, 结束颜色]
                          colors: [aFFCDB4A0, aFFBB937A],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(
                              left: 8.w, right: 8.w, top: 2.w, bottom: 2.w),
                          child: Text(
                            "提问",
                            maxLines: 1,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ));
  }

  Widget getInPutWidget(
    String? initText, {
    Color textColor = aFF666666,
    String hitText = "请填写您的问题",
    Color hitTextColor = aFF666666,
    double edgeRight = 0,
    int maxLength = 24,
    int maxLines = 1,
    int minLines = 1,
    void Function(String? str)? onChanged,
    TextAlign textAlign = TextAlign.left,
    TextInputAction? textInputAction = TextInputAction.done,
    TextInputType? keyboardType = TextInputType.multiline,
  }) {
    return Container(
      alignment: Alignment.center,
      // constraints: BoxConstraints(maxWidth: 120.w, minWidth: 50.w),
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
        right: edgeRight,
      ),
      child: TextField(
        textAlign: textAlign,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        controller: textEditingController,
        style: TextStyle(
          color: textColor,
          fontSize: 14.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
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
      {Color hitTextColor = aFF666666}) {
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
        left: 8.w,
      ),
      hintText: hintText,
      hintStyle: TextStyle(color: hitTextColor, fontSize: 12.sp),
    );
  }

  Widget? itemBuilder(BuildContext context, int index) {
    AiQA aiQA = aiQAList[index];
    if (aiQA.isSelf) {
      return Container(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              margin: EdgeInsets.only(right: 4.w),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.all(6.rdus)),
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.6),
              child: Text(aiQA.content,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: aFF333333, fontSize: 14.sp)),
            ),
            ClipOval(
              child: UserAvatarWidget(
                size: Size(36.w, 36.w),
                avatar: globalUserData!.avatar.imgURL,
              ),
            ),
          ],
        ),
      );
    }

    Widget contentWidget;
    if (index == aiQAList.length - 1 && aiQA.isShowAnimation) {
      aiQA.isShowAnimation = false;
      late final AnimationController _animationController = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 80 * aiQA.content.length),
      )..forward();
      late final Animation<String> _animation =
          TextTween(end: aiQA.content).animate(_animationController);
      contentWidget = AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Text(
            _animation.value,
            style: TextStyle(color: aFF333333, fontSize: 14.sp),
          );
        },
      );
    } else {
      contentWidget = Text(aiQA.content,
          style: TextStyle(color: aFF333333, fontSize: 14.sp));
    }
    return Container(
      width: double.infinity,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: Image.asset(
              "头脑王者.png".imgAssts,
              width: 36.w,
              height: 36.w,
            ),
          ),
          Container(
            padding: EdgeInsets.all(10.w),
            margin: EdgeInsets.only(left: 4.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: aiQA.isLoding
                  ? BorderRadius.all(6.rdus)
                  : BorderRadius.only(
                      topLeft: 6.rdus, bottomRight: 6.rdus, bottomLeft: 6.rdus),
            ),
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.6),
            child: contentWidget,
          ),
          if (!aiQA.isLoding)
            Container(
              padding: EdgeInsets.only(top: 10.w, right: 10.w, bottom: 10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: 6.rdus,
                  bottomRight: 6.rdus,
                ),
              ),
              child: Button(
                onPressed: () async {
                  Clipboard.setData(ClipboardData(text: aiQA.content));
                  showToast("复制完成");
                },
                gradient: const LinearGradient(
                  //渐变位置
                  begin: Alignment.topRight, //右上
                  end: Alignment.bottomLeft, //左下
                  stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                  //渐变颜色[始点颜色, 结束颜色]
                  colors: [aFFCDB4A0, aFFBB937A],
                ),
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(
                      left: 4.w, right: 4.w, top: 2.w, bottom: 2.w),
                  child: Text(
                    "复\n制",
                    // maxLines: 1,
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
    );
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return Container(
      height: 8.w,
    );
  }
}
