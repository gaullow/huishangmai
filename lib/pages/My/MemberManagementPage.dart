import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgMemberResponse.dart';
import 'package:hsm/model/CardVisitorResponse.dart';
import 'package:hsm/pages/MyPublish/SelectBusinessOrgLisPage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'AddFriendToOrgPage.dart';

class MemberManagementPage extends StatefulWidget {
  final String? orgId;
  final String? orgName;
  final bool isShowSelectOrg;
  const MemberManagementPage(
      {Key? key, this.orgId, this.orgName, this.isShowSelectOrg = true})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  MemberManagementPageState createState() {
    MemberManagementPageState state = MemberManagementPageState(
      orgId,
      orgName,
    );
// state.isShowLoading = false;
    return state;
  }
}

class MemberManagementPageState extends BaseState<MemberManagementPage> {
  final RefreshController refreshController = RefreshController();
  final List<BusinessOrgMember> businessOrgMemberList = [];

  int current = 1;
  int pageSize = 20;
  late TextEditingController searchTextController = TextEditingController();
  String? orgId;
  String? orgName;

  MemberManagementPageState(this.orgId, this.orgName);
  late TextEditingController textController = TextEditingController();

  ///获取成员列表
  getOrgMemberData([bool upDate = false]) async {
    if (orgId == null) {
      refreshController.refreshCompleted();

      dismissLoading();
      return;
    }
    if (upDate) {
      current = 1;
      businessOrgMemberList.clear();
    }
    var response = await NetWork.getWithTokenHttp(
        Api.businessOrgMember, {"orgId": orgId, "current": 1, "pageSize": 20});
    if (response["code"] == 1) {
      BusinessOrgMemberResponse res =
          BusinessOrgMemberResponse.fromMap(response);
      businessOrgMemberList.clear();
      businessOrgMemberList.addAll(res.data);

      current++;
      refreshController.loadComplete();
      if (res.data.length < pageSize) {
        refreshController.loadNoData();
      }
    } else {
      refreshController.loadNoData();
    }
    refreshController.refreshCompleted();

    dismissLoading();
  }

  @override
  void initData() {
    getOrgMemberData();
  }

  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        title: Text(
          "成员管理",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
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
      ),
      body: Column(
        children: <Widget>[
          widget.isShowSelectOrg
              ? Container(
                  padding: EdgeInsets.only(
                      left: 12.w, right: 12.w, top: 12.w, bottom: 16.w),
                  child: Row(
                    children: [
                      Text("选择社群",
                          style: TextStyle(fontSize: 14.sp, color: aFF333333)),
                      Expanded(
                        child: Button(
                            onPressed: () {
                              pushWidget(SelectBusinessOrgLisPage(
                                maxSelect: 1,
                              )).then((value) async {
                                if (value != null && value.isNotEmpty) {
                                  orgId = value.first.id;
                                  orgName = value.first.orgName;
                                  setState(() {});
                                  getOrgMemberData(true);
                                }
                              });
                            },
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  orgName == null ? "点击选择社群 >" : orgName!,
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      color: orgName == null
                                          ? aFF8D8C8C
                                          : aFF333333)),
                            )),
                      )
                    ],
                  ),
                )
              : SizedBox(),
          Container(
            width: double.infinity,
            color: aFFBFBFBF,
            height: 0.5.w,
          ),
          Container(
            padding:
                EdgeInsets.only(left: 12.w, right: 12.w, top: 4.w, bottom: 4.w),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(top: 8.w),
                    alignment: Alignment.center,
                    color: Colors.white,
                    padding: EdgeInsets.only(right: 8.w),
                    child: TextField(
                        controller: searchTextController,
                        textInputAction: TextInputAction.search,
                        keyboardType: TextInputType.text,
                        style: TextStyle(
                          fontSize: 12.sp,
                        ),
                        autocorrect: false,
                        enableSuggestions: false,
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
                            contentPadding: EdgeInsets.only(
                                top: 10.w,
                                left: 16.w,
                                bottom: 10.w,
                                right: 16.w),
                            hintText: "请输入搜索词",
                            hintStyle:
                                TextStyle(color: aFF666666, fontSize: 12.sp),
                            prefixIconConstraints:
                                BoxConstraints(maxWidth: 30.w, maxHeight: 14.w),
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
                              )),
                            ),
                            suffixIconConstraints: BoxConstraints(
                                maxWidth: 60.w, maxHeight: 32.w)),
                        onSubmitted: (text) {}),
                  ),
                ),
                Button(
                  debouncedOn: false,
                  onPressed: () {
                    if (orgId == null) {
                      pushWidget(SelectBusinessOrgLisPage(
                        maxSelect: 1,
                      )).then((value) async {
                        if (value != null && value.isNotEmpty) {
                          orgId = value.first.id;
                          orgName = value.first.orgName;
                          setState(() {});
                          getOrgMemberData(true);
                        }
                      });
                    } else {
                      pushWidget(AddFriendToOrgPage()).then((value) async {
                        if (value != null) {
                          List<CardVisitor> friendList = value;
                          String inviteId =
                              friendList.map((e) => e.id).toList().join("|");
                          var response = await NetWork.postWithTokenHttp(
                              Api.orgInviteCreate, {
                            "orgId": orgId,
                            "inviteId": inviteId,
                          });
                          if (response["code"] == 1) {
                            showToast("邀请成功");

                            setState(() {});
                          }
                        }
                      });
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.only(
                      left: 12.w,
                    ),
                    padding: EdgeInsets.only(
                        left: 12.w, top: 4.w, right: 12.w, bottom: 4.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: aFFB19689, width: 1.w),
                    ),
                    child: Text(
                      "邀请好友",
                      style: TextStyle(fontSize: 13.sp, color: aFFBB937A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SmartRefresher(
              controller: refreshController,
              header: WaterDropMaterialHeader(
                distance: 60.w,
              ),
              enablePullUp: true,
              onRefresh: () {
                getOrgMemberData(true);
              },
              onLoading: () {
                getOrgMemberData();
              },
              child: ListView.separated(
                itemCount: businessOrgMemberList.length,
                separatorBuilder: (BuildContext context, int index) {
                  return Container();
                },
                itemBuilder: (BuildContext context, int index) {
                  BusinessOrgMember orgMember = businessOrgMemberList[index];
                  return Container(
                    padding: EdgeInsets.only(left: 12.w, top: 8.w, bottom: 8.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          margin: EdgeInsets.only(right: 4.w),
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: orgMember.avatar.imgURL,
                              fit: BoxFit.cover,
                              width: 50.w,
                              height: 50.w,
                              // placeholder: (context, url) => const Center(
                              //   child: CircularProgressIndicator(),
                              // ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: [
                                            Text(
                                              orgMember.username,
                                              style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: aFF333333),
                                            ),
                                            Container(
                                              margin: EdgeInsets.only(
                                                  left: 4.w, top: 2.w),
                                              child: Text(
                                                "/${orgMember.zhiwei}",
                                                style: TextStyle(
                                                    color: aFF666666,
                                                    fontSize: 11.sp),
                                              ),
                                            ),
                                            Container(
                                              margin: EdgeInsets.only(
                                                right: 4.w,
                                              ),
                                              child: ImageIcon(
                                                "renzheng.png".asstsImg,
                                                size: 12.w,
                                                color: orgMember.isMember
                                                    ? aFFBB937A
                                                    : Colors.grey,
                                              ),
                                            ),
                                            Text(
                                              orgMember.isMember
                                                  ? "已认证"
                                                  : "未认证",
                                              style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color: orgMember.isMember
                                                      ? aFFBB937A
                                                      : Colors.grey,
                                                  fontWeight: FontWeight.w600),
                                            )
                                          ],
                                        ),
                                        Text(
                                          orgMember.companyName,
                                          style: TextStyle(
                                              fontSize: 12.sp,
                                              color: aFF8D8C8C),
                                        )
                                      ],
                                    ),
                                  ),
                                  if (orgMember.zhiwu.isNotEmpty)
                                    Container(
                                      padding: EdgeInsets.only(
                                          left: 18.w,
                                          top: 6.w,
                                          right: 12.w,
                                          bottom: 6.w),
                                      decoration: BoxDecoration(
                                          color: "#FFF8F3F0".toColor,
                                          borderRadius: BorderRadius.horizontal(
                                              left: 16.w.rdus)),
                                      child: Text(
                                        orgMember.zhiwu,
                                        style: TextStyle(
                                            fontSize: 13.sp, color: aFFBC947B),
                                      ),
                                    )
                                ],
                              ),
                              Container(
                                margin: EdgeInsets.only(top: 12.w),
                                child: Row(
                                  children: <Widget>[
                                    if (orgMember.level != 9)
                                      Button(
                                        debouncedOn: false,
                                        onPressed: () async {
                                          var response =
                                              await NetWork.putWithTokenHttp(
                                                  Api.businessOrgManager, {
                                            "orgId": orgId,
                                            "userId": orgMember.userId,
                                            "isManager": orgMember.level != 8
                                          });
                                          if (response["code"] == 1) {
                                            showToast("设置成功");
                                            orgMember.level =
                                                orgMember.level == 8 ? 1 : 8;
                                            setState(() {});
                                          }
                                        },
                                        child: Container(
                                          padding: EdgeInsets.only(
                                              left: 12.w,
                                              top: 4.w,
                                              right: 12.w,
                                              bottom: 4.w),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(
                                                color: aFFB19689, width: 1.w),
                                          ),
                                          child: Text(
                                            orgMember.level == 8
                                                ? "取消管理"
                                                : "设为管理",
                                            style: TextStyle(
                                                fontSize: 13.sp,
                                                color: aFFBB937A),
                                          ),
                                        ),
                                      ),
                                    if (orgMember.level != 9)
                                      Button(
                                        onPressed: () async {
                                          var response =
                                              await NetWork.putWithTokenHttp(
                                                  Api.businessOrgDelmember, {
                                            "orgId": orgId,
                                            "userId": orgMember.userId,
                                          });
                                          if (response["code"] == 1) {
                                            businessOrgMemberList
                                                .remove(orgMember);
                                            setState(() {});
                                            showToast("删除成功");
                                          }
                                        },
                                        child: Container(
                                          margin: EdgeInsets.only(
                                              left: 12.w, right: 12.w),
                                          padding: EdgeInsets.only(
                                              left: 12.w,
                                              top: 4.w,
                                              right: 12.w,
                                              bottom: 4.w),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(
                                                color: aFFB19689, width: 1.w),
                                          ),
                                          child: Text(
                                            "踢出社群",
                                            style: TextStyle(
                                                fontSize: 13.sp,
                                                color: aFFBB937A),
                                          ),
                                        ),
                                      ),
                                    Button(
                                      onPressed: () {
                                        textController.text = "";
                                        Get.defaultDialog(
                                          title: "请填职务",
                                          textConfirm: "确定",
                                          textCancel: "取消",
                                          onConfirm: () async {
                                            popWidget();
                                            var response =
                                                await NetWork.putWithTokenHttp(
                                                    Api.businessOrgZhiwu, {
                                              "orgId": orgId,
                                              "userId": orgMember.userId,
                                              "zhiwu": textController.text,
                                            });
                                            if (response["code"] == 1) {
                                              orgMember.zhiwu =
                                                  textController.text;
                                              setState(() {});
                                              showToast("添加成功");
                                            }
                                          },
                                          content: TextField(
                                              controller: textController,
                                              textInputAction:
                                                  TextInputAction.search,
                                              keyboardType: TextInputType.text,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                              ),
                                              autocorrect: false,
                                              enableSuggestions: false,
                                              decoration: InputDecoration(
                                                fillColor:
                                                    aFFF7F6FB, // 设置输入框背景色为灰色
                                                filled: true,
                                                isCollapsed: true,
                                                border: OutlineInputBorder(
                                                  borderSide: BorderSide.none,
                                                  borderRadius:
                                                      BorderRadius.all(3.rdus),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide.none,
                                                  borderRadius:
                                                      BorderRadius.all(3.rdus),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide.none,
                                                  borderRadius:
                                                      BorderRadius.all(3.rdus),
                                                ),
                                                contentPadding: EdgeInsets.only(
                                                    top: 10.w,
                                                    left: 16.w,
                                                    bottom: 10.w,
                                                    right: 16.w),
                                                hintText: "请填写职务",
                                                hintStyle: TextStyle(
                                                    color: aFF666666,
                                                    fontSize: 12.sp),
                                              ),
                                              onSubmitted: (text) {}),
                                        );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.only(
                                            left: 12.w,
                                            top: 4.w,
                                            right: 12.w,
                                            bottom: 4.w),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                              color: aFFB19689, width: 1.w),
                                        ),
                                        child: Text(
                                          "编辑职务",
                                          style: TextStyle(
                                              fontSize: 13.sp,
                                              color: aFFBB937A),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
