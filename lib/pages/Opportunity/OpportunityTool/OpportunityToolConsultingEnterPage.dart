import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ToolConsultListResponse.dart';

class OpportunityToolConsultingEnterPage extends StatefulWidget {
  const OpportunityToolConsultingEnterPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolConsultingEnterPageState createState() {
    OpportunityToolConsultingEnterPageState state =
        OpportunityToolConsultingEnterPageState();
    state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolConsultingEnterPageState
    extends BaseState<OpportunityToolConsultingEnterPage> {
  List<BusinessTypeModel> didSelectbusinessTypeModelList = [];
  var speciality1 = "";
  var speciality2 = "";
  double fee = 0;
  var isFree = true.obs;

  ToolConsultDetail? detail;
  getToolConsultDetail() async {
    var result = await NetWork.getWithTokenHttp(Api.toolConsultDetail);
    if (result["code"] == 1 && result["data"].isNotEmpty) {
      ToolConsultDetailResponse res = ToolConsultDetailResponse.fromMap(result);
      detail = res.data;
      speciality1 = detail!.speciality1;
      speciality2 = detail!.speciality2;
      setState(() {});
    }
  }

  @override
  void initData() {
    getToolConsultDetail();
  }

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
          "顾问入驻填写",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              color: Colors.white,
              margin: EdgeInsets.only(top: 12.w),
              padding: EdgeInsets.only(right: 12.w),
              child: getItemWidget(
                title: "填写特长一",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                    speciality1,
                    onChanged: (str) {
                      speciality1 = str!;
                    },
                  ),
                ),
              ),
            ),
            Container(
              color: Colors.white,
              margin: EdgeInsets.only(top: 12.w),
              padding: EdgeInsets.only(right: 12.w),
              child: getItemWidget(
                title: "填写特长二",
                rightWidget: Container(
                  padding: EdgeInsets.only(
                    left: 8.w,
                  ),
                  child: getInPutWidget(
                    speciality2,
                    onChanged: (str) {
                      speciality2 = str!;
                    },
                  ),
                ),
              ),
            ),
            Container(
              color: Colors.white,
              margin: EdgeInsets.only(top: 12.w),
              padding: EdgeInsets.all(14.w),
              child: Row(
                children: [
                  Obx(
                    () => Button(
                      onPressed: () {
                        isFree.value = true;
                      },
                      child: Row(
                        children: [
                          Image.asset(
                            isFree.value
                                ? "selectG.png".imgAssts
                                : "selectW.png".imgAssts,
                            width: 16.w,
                          ),
                          Container(
                            margin: EdgeInsets.only(left: 6.w),
                            child: Text("免费",
                                style: TextStyle(
                                    color: aFF333333, fontSize: 14.sp)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Obx(
                    () => Container(
                      margin: EdgeInsets.only(left: 46.w),
                      child: Button(
                          onPressed: () {
                            isFree.value = false;
                          },
                          child: Row(
                            children: [
                              Image.asset(
                                !isFree.value
                                    ? "selectG.png".imgAssts
                                    : "selectW.png".imgAssts,
                                width: 16.w,
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 6.w),
                                child: Text("收费",
                                    style: TextStyle(
                                        color: aFF333333, fontSize: 14.sp)),
                              ),
                            ],
                          )),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 20.w),
                    child: Text("填写金额：",
                        style: TextStyle(color: aFF333333, fontSize: 14.sp)),
                  ),
                  Expanded(
                    child: getInPutWidget(fee.toStringAsFixed(0),
                        hitTextColor: aFFBB937A,
                        inputFormatter:
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        onChanged: (str) {
                      if (str != null) {}
                      fee = double.tryParse(str!) ?? 0;
                    }),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 60.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    child: Button(
                      onPressed: () async {
                        if (speciality1.isEmpty) {
                          showToast("请填写特长一");
                          return;
                        }
                        if (speciality2.isEmpty) {
                          showToast("请填写特长二");
                          return;
                        }

                        var response = detail == null
                            ? await NetWork.postWithTokenHttp(
                                Api.toolConsultCreate, {
                                "speciality1": speciality1,
                                "speciality2": speciality2,
                                "fee": isFree.value ? 0 : (fee * 100).toInt(),
                              })
                            : await NetWork.putWithTokenHttp(
                                Api.toolConsultUpdate, {
                                "consultId": detail!.id,
                                "speciality1": speciality1,
                                "speciality2": speciality2,
                                "fee": isFree.value ? 0 : (fee * 100).toInt(),
                              });
                        if (response["code"] == 1) {
                          detail == null
                              ? showToast("创建完成")
                              : showToast("更新完成");
                          popWidget();
                        }
                      },
                      borderRadius: const BorderRadius.all(Radius.circular(44)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 1.0],
                        colors: ["#FF37CCC5".toColor, "#FF2EAFAA".toColor],
                      ),
                      child: Container(
                        padding: EdgeInsets.only(
                            left: 42.w, right: 42.w, top: 14.w, bottom: 14.w),
                        alignment: Alignment.center,
                        child: Text(
                          "发布席位",
                          maxLines: 1,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 24.w),
                    child: Button(
                      onPressed: () async {
                        var response = await NetWork.deleteWithTokenHttp(
                          Api.toolConsultDelete,
                        );
                        if (response["code"] == 1) {
                          showToast("删除成功");
                          popWidget();
                        }

                        // toolConsultDelete
                      },
                      borderRadius: const BorderRadius.all(Radius.circular(44)),
                      color: "#FFC4F2F0".toColor,
                      child: Container(
                        padding: EdgeInsets.only(
                            left: 42.w, right: 42.w, top: 14.w, bottom: 14.w),
                        alignment: Alignment.center,
                        child: Text(
                          "删除席位",
                          maxLines: 1,
                          style: TextStyle(
                            color: "#FF31B8B2".toColor,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                  left: 28.w, right: 28.w, top: 44.w, bottom: 158.w),
              padding: EdgeInsets.only(
                  left: 16.w, right: 16.w, top: 25.w, bottom: 48.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Column(
                children: <Widget>[
                  Container(
                    child: Text(
                      "免责声明",
                      style: TextStyle(
                          fontSize: 12.sp,
                          color: aFF333333,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  Container(
                    child: Text(
                      "1、会商脉仅是一款类似微信的社交工具，致力于提升用户商业认知、避坑、促进学习交流与发展效率，不会对用户之间的任何交易纠纷与结果负责，对未实名认证用户发生交易时更要提高警惕与防范。\n\n2、塑造诚信的营商环境是每个中国商务人的责任，对欺诈用户坚持零容忍，除了封号拉黑外，也会考虑成立欺诈版块对全社会进行公告",
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: aFF666666,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = aFF666666,
      String hitText = "请输入(不超10字)",
      Color hitTextColor = aFF666666,
      void Function(String? str)? onChanged,
      TextInputAction textInputAction = TextInputAction.next,
      int maxLength = 24,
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
        cursorColor: "#FF36C9C2".toColor,
        textAlign: TextAlign.right,
        controller: TextEditingController(text: initText),
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: textInputAction,
        keyboardType: TextInputType.text,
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

  Widget getItemWidget(
      {required String title,
      required Widget rightWidget,
      double top = 20,
      double bottom = 12,
      Widget? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: EdgeInsets.only(top: top.w),
          margin: EdgeInsets.only(
            bottom: bottom.w,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(
                  left: 12.w,
                ),
                child: Text.rich(TextSpan(
                  text: title,
                  style: TextStyle(color: aFF333333, fontSize: 14.sp),
                )),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.centerRight,
                  child: rightWidget,
                ),
              )
            ],
          ),
        ),
        subtitle ?? Container(),
        Container(
          height: 0.48.w,
          width: double.infinity,
          color: aFFF1F1F1,
        )
      ],
    );
  }
}
