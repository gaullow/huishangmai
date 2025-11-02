import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:hsm/model/CreatNotificationModel.dart';
import 'package:hsm/model/OldNotificationResponse.dart';
import 'package:hsm/pages/MyPublish/SelectBusinessOrgLisPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CreatNotificationPage extends StatefulWidget {
  const CreatNotificationPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CreatNotificationPageState createState() {
    CreatNotificationPageState state = CreatNotificationPageState();
    state.isShowLoading = false;
    return state;
  }
}

class CreatNotificationPageState extends BaseState<CreatNotificationPage> {
  var tabIndex = 0.obs;
  var creatNotificationModel = CreatNotificationModel().obs;

  RxList<BusinessOrg> didSelectBusinessOrgList = RxList<BusinessOrg>();
  // List<OldNotification> data =
  RxList<OldNotification> oldNotificationList = RxList<OldNotification>();

  var agreement = false.obs;
  var convention = false.obs;

  int current = 1;
  int pageSize = 20;
  final RefreshController refreshController = RefreshController();

  @override
  void initData() {}

  getNotificationData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      oldNotificationList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.publishNoticeList, {"current": current, "pageSize": pageSize});
    if (response["code"] == 1) {
      OldNotificationResponse res = OldNotificationResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        oldNotificationList.addAll(res.data);
        current++;
        refreshController.loadComplete();
        if (res.data.length < pageSize) {
          refreshController.loadNoData();
        }
      } else {
        refreshController.loadNoData();
      }
      refreshController.refreshCompleted();
    }
    dismissLoading();
  }

  sendNotificationData([bool isPublishAdvertiseDraft = true]) async {
    if (creatNotificationModel.value.content == null) {
      showToast("请添加通知内容");
      return;
    }
    if (didSelectBusinessOrgList.isEmpty) {
      showToast("请选择要发布的社群");
      return;
    }
    creatNotificationModel.value.orgIds = didSelectBusinessOrgList
        .map((element) => element.id)
        .toList()
        .join(",");

    var response = await NetWork.postWithTokenHttp(
        Api.publishNoticeCreate, creatNotificationModel.value.toMap());
    if (response["code"] == 1) {
      showToast("通知已发出");
      popWidget();
    }
  }

  @override
  Widget initView(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: tabIndex.value == 0 ? Colors.white : aFFF7F6FB,
        body: SmartRefresher(
          controller: refreshController,
          header: WaterDropMaterialHeader(
            distance: 60.w,
          ),
          enablePullDown: tabIndex.value == 1,
          enablePullUp: tabIndex.value == 1,
          onRefresh: () {
            getNotificationData(true);
          },
          onLoading: () {
            getNotificationData();
          },
          child: CustomScrollView(
            slivers: [
              getTitleBar(),
              tabIndex.value == 1
                  ? getOldNotificatonList()
                  : getEditNewsWidget(),
            ],
          ),
        ),
      ),
    );
  }

  deleteNews(OldNotification item) async {
    var response = await NetWork.deleteWithTokenHttp(
      "${Api.publishNoticeDelete}/${item.id}",
    );
    if (response["code"] == 1) {
      showToast("删除成功");
      oldNotificationList.remove(item);
      Get.back();
      setState(() {});
    }
  }

  getOldNotificatonList() {
    return SliverPadding(
      padding: EdgeInsets.all(
        12.w,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          OldNotification oldNotification = oldNotificationList[index];
          return Container(
            margin: EdgeInsets.only(bottom: 8.w),
            padding: EdgeInsets.only(
                top: 20.w, bottom: 18.w, left: 12.w, right: 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(12.w.rdus),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "接收社群: ${oldNotification.orgName}",
                        style: TextStyle(fontSize: 10.sp, color: aFF333333),
                      ),
                    ),
                    Text(
                      "发布时间:",
                      style: TextStyle(fontSize: 10.sp, color: aFFADADAD),
                    ),
                    Text(
                      oldNotification.createdAt.utcYmdhm,
                      style: TextStyle(fontSize: 10.sp, color: aFFADADAD),
                    )
                  ],
                ),
                Container(
                  margin: EdgeInsets.only(top: 8.w, bottom: 8.w),
                  alignment: Alignment.topLeft,
                  child: Text(
                    oldNotification.content,
                    style: TextStyle(fontSize: 13.sp, color: aFF333333),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Expanded(
                    //   child: Text(
                    //     "查看人数：999",
                    //     style: TextStyle(fontSize: 10.sp, color: aFF333333),
                    //   ),
                    // ),

                    Button(
                      onPressed: () {
                        Get.defaultDialog(
                          confirmTextColor: Colors.white,
                          title: "提示",
                          middleText: "确定删除该通知么?",
                          textConfirm: "确定",
                          textCancel: "取消",
                          onConfirm: () {
                            deleteNews(oldNotification);
                          },
                        );
                      },
                      child: Container(
                        width: 74.w,
                        height: 25.w,
                        margin: EdgeInsets.only(right: 8.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            border: Border.all(color: aFFBFBFBF, width: 0.5),
                            borderRadius: BorderRadius.all(3.rdus)),
                        child: Text(
                          "删除",
                          style:
                              TextStyle(fontSize: 13.sp, color: Colors.black26),
                        ),
                      ),
                    ),
                    Button(
                      onPressed: () {
                        creatNotificationModel.value.content =
                            oldNotification.content;
                        tabIndex.value = 0;
                      },
                      child: Container(
                        width: 74.w,
                        height: 25.w,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            border: Border.all(color: aFFBFBFBF, width: 0.5),
                            borderRadius: BorderRadius.all(3.rdus)),
                        child: Text(
                          "编辑重发",
                          style: TextStyle(fontSize: 13.sp, color: aFF333333),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }, childCount: oldNotificationList.length),
      ),
    );
  }

  getTitleBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: MySliverDelegate(
        minHeight: 44.w,
        maxHeight: 44,
        child: Container(
          decoration: BoxDecoration(
              border: Border.all(color: aFFBB937A, width: 0.5),
              borderRadius: BorderRadius.all(2.rdus)),
          child: Obx(
            () => Row(
              children: [
                Expanded(
                  child: Button(
                      debouncedOn: false,
                      onPressed: () {
                        tabIndex.value = 0;
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: double.infinity,
                        height: double.infinity,
                        color: tabIndex.value == 0 ? aFFBB937A : Colors.white,
                        child: Text(
                          "发布通知",
                          style: TextStyle(
                              fontSize: 13.sp,
                              color: tabIndex.value == 0
                                  ? Colors.white
                                  : aFFBB937A),
                        ),
                      )),
                ),
                Expanded(
                  child: Button(
                    debouncedOn: false,
                    onPressed: () {
                      tabIndex.value = 1;
                      getNotificationData(true);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      width: double.infinity,
                      height: double.infinity,
                      color: tabIndex.value == 1 ? aFFBB937A : Colors.white,
                      child: Text(
                        "已发通知",
                        style: TextStyle(
                            fontSize: 13.sp,
                            color:
                                tabIndex.value == 1 ? Colors.white : aFFBB937A),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  getEditNewsWidget() {
    return SliverToBoxAdapter(
      child: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
                top: 12.w, left: 12.w, right: 18.w, bottom: 12.w),
            color: aFFEEEEEE,
            child: Text.rich(TextSpan(
              style: TextStyle(
                fontSize: 10.sp,
                color: aFF7D563E,
              ),
              children: const [
                TextSpan(
                    text: "只有社群创建者或管理员可发布群组通知，\n你组建的圈层成员将从消息里的群组通知里收到信息。\n"),
                TextSpan(
                  text: "普通会员1条/天，认证会员3条/天，官方和贵宾6条/天",
                  style: TextStyle(
                    color: aFFFF6600,
                  ),
                ),
              ],
            )),
          ),
          Container(
            margin: EdgeInsets.only(top: 24.w, bottom: 20.w),
            padding: EdgeInsets.only(
              left: 12.w,
              right: 18.w,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    "选择社群",
                    style: TextStyle(fontSize: 15.sp, color: aFF333333),
                  ),
                ),
                Button(
                  onPressed: () {
                    pushWidget(SelectBusinessOrgLisPage(
                            maxSelect: 1,
                            didSelectBusinessOrgList: didSelectBusinessOrgList))
                        .then((value) {
                      if (value != null) {
                        // ignore: invalid_use_of_protected_member
                        didSelectBusinessOrgList.value.clear();
                        didSelectBusinessOrgList.addAll(value);
                      }
                    });
                  },
                  child: Container(
                    child: Row(
                      children: [
                        Obx(
                          () => Text(
                              didSelectBusinessOrgList.isEmpty
                                  ? "请选择"
                                  : didSelectBusinessOrgList.first.orgName,
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  color: didSelectBusinessOrgList.isEmpty
                                      ? aFF999999
                                      : aFF333333)),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13.w,
                          color: aFF999999,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: aFFF7F6FB,
            height: 1.w,
            width: double.infinity,
          ),
          Container(
            margin: EdgeInsets.only(top: 20.w),
            child: getInPutWidget(creatNotificationModel.value.content,
                maxLength: 9999, onChanged: (value) {
              creatNotificationModel.value.content = value;
            },
                hitText: "填写通知内容...",
                textAlign: TextAlign.left,
                maxLines: 20,
                minLines: 10,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.text),
          ),
          Container(
            padding: EdgeInsets.only(left: 15.w, top: 8.w, bottom: 8.w),
            color: aFFFFF8F0,
            width: double.infinity,
            child: Text("温馨提示：通知一旦发出，无法撤回",
                style: TextStyle(color: aFFA85E31, fontSize: 10.sp)),
          ),

          //确定按钮
          Container(
            margin: EdgeInsets.only(top: 25.w, bottom: 10.w),
            child: Button(
              onPressed: () {
                sendNotificationData(false);
              },
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 1.0],
                colors: [aFFCDB4A0, aFFBB937A],
              ),
              padding: EdgeInsets.only(
                  left: 18.w, right: 18.w, top: 10.w, bottom: 10.w),
              border: Border.all(color: aFF9C7A64, width: 0.5),
              borderRadius: BorderRadius.all(8.rdus),
              child: Text(
                "直接发布",
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
              ),
            ),
          ),
          SizedBox(
            height: 40.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CheckboxTheme(
                  data: CheckboxThemeData(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100)),
                  ),
                  child: Obx(() => Checkbox(
                      value: agreement.value,
                      onChanged: (value) {
                        agreement.value = value!;
                      })),
                ),
                Button(
                  child: Text(
                    "同意《互联网公告发布公约》",
                    style: TextStyle(fontSize: 11.w, color: aFF333333),
                  ),
                )
              ],
            ),
          ),
          SizedBox(
            child: Text(
              "请严格遵守国家对互联网信息发布的法律法规之要求",
              style: TextStyle(fontSize: 10.w, color: aFF999999),
            ),
          ),

          SizedBox(
            height: 120.w,
          )
        ],
      ),
    );
  }

  Widget getInPutWidget(String? initText,
      {Color textColor = aFF666666,
      String hitText = "请填写",
      Color hitTextColor = aFF666666,
      double edgeRight = 0,
      int maxLength = 24,
      int maxLines = 1,
      int minLines = 1,
      void Function(String? str)? onChanged,
      TextAlign textAlign = TextAlign.right,
      TextInputAction? textInputAction = TextInputAction.next,
      TextInputType? keyboardType = TextInputType.number,
      TextInputFormatter? inputFormatter}) {
    List<TextInputFormatter> inputFormats = (inputFormatter == null
        ? [LengthLimitingTextInputFormatter(maxLength)]
        : [inputFormatter, LengthLimitingTextInputFormatter(maxLength)]);
    return Container(
      alignment: Alignment.center,
      // constraints: BoxConstraints(maxWidth: 120.w, minWidth: 50.w),
      color: Colors.white,
      margin: EdgeInsets.only(
        left: 8.w,
        right: edgeRight,
      ),
      child: TextField(
        maxLines: maxLines,
        minLines: minLines,
        textAlign: textAlign,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        controller: TextEditingController(text: initText),
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
        ),
        autocorrect: false,
        enableSuggestions: false,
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
      CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
      double top = 20,
      double bottom = 12,
      Widget? subtitle,
      AlignmentGeometry? rightWidgetAlignment = Alignment.centerRight,
      double edgeRight = 8}) {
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
            crossAxisAlignment: crossAxisAlignment,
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
                  margin: EdgeInsets.only(right: edgeRight),
                  alignment: rightWidgetAlignment,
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
          color: aFFF1F1F1,
        )
      ],
    );
  }
}
