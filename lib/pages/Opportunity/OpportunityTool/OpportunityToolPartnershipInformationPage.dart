import 'dart:convert';

import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/common/flutter_quill_extensions.dart';
import 'package:hsm/model/BusinessTypeResponse.dart';
import 'package:hsm/model/ChinaArea.dart';
import 'package:hsm/model/ToolPartnershipListResponse.dart';
import 'package:hsm/model/ToolPlaceAcreageResponse.dart';
import 'package:hsm/model/ToolPlaceTypeResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:flutter_quill/flutter_quill.dart' as quillprefix;

import 'OpportunityToolPartnershipInformationDetailPage.dart';
import 'OpportunityToolSendPartnershipInformationPage.dart';

class OpportunityToolPartnershipInformationPage extends StatefulWidget {
  const OpportunityToolPartnershipInformationPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  OpportunityToolPartnershipInformationPageState createState() {
    OpportunityToolPartnershipInformationPageState state =
        OpportunityToolPartnershipInformationPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class OpportunityToolPartnershipInformationPageState
    extends BaseState<OpportunityToolPartnershipInformationPage> {
  final RefreshController refreshController = RefreshController();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();
  var siteInformationType = 0.obs;

  int current = 1;
  int pageSize = 20;
  List<ToolPartnership> toolPartnershipList = [];

  List<ToolPlaceAcreage> toolPlaceAcreageList = [];
  List<ToolPlaceType> toolPlaceTypeList = [];
  List<BusinessTypeModel> businessTypeModelList = [];

  var toolPlaceType = ToolPlaceType(code: "00", name: "全部").obs;
  var toolPlaceAcreage = ToolPlaceAcreage(code: "00", name: "优势").obs;
  var businessTypeModel = BusinessTypeModel(code: "00", name: "全部").obs;
  late TextEditingController searchTextController = TextEditingController();

  late List chinaAreaList;

  String province = "全国", city = "", area = "";

  getClassification() async {
    var response = await NetWork.getWithTokenHttp(Api.toolPartnershipAdvantage);
    if (response["code"] == 1) {
      toolPlaceAcreageList.clear();
      ToolPlaceAcreageResponse res = ToolPlaceAcreageResponse.fromMap(response);
      toolPlaceAcreageList.add(ToolPlaceAcreage(code: "00", name: "优势"));

      toolPlaceAcreageList.addAll(res.data);
    }
    response = await NetWork.getWithTokenHttp(Api.toolPartnershipType);
    if (response["code"] == 1) {
      toolPlaceTypeList.clear();
      ToolPlaceTypeResponse res = ToolPlaceTypeResponse.fromMap(response);
      toolPlaceTypeList.add(ToolPlaceType(code: "00", name: "全部"));
      toolPlaceTypeList.addAll(res.data);
    }
    response = await NetWork.getHttp(Api.businessList);
    businessTypeModelList.clear();
    if (response["code"] == 1) {
      BusinessTypeResponse res = BusinessTypeResponse.fromMap(response);
      businessTypeModelList.add(BusinessTypeModel(code: "00", name: "全部"));
      businessTypeModelList.addAll(res.data);
    }
    setState(() {});
  }

  getToolPlaceAcreage([bool isNew = false]) async {
    if (isNew) {
      current = 1;
      toolPartnershipList.clear();
    }

    var response = await NetWork.getWithTokenHttp(Api.toolPartnershipList, {
      "current": current,
      "pageSize": pageSize,
      "search": searchTextController.text,
      "province": province == "全国" ? "" : province,
      "city": city,
      "area": area,
      "section": siteInformationType.value == 1 ? "project" : "partner",
    });
    if (response["code"] == 1) {
      ToolPartnershipListResponse res =
          ToolPartnershipListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        toolPartnershipList.addAll(res.data);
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

  @override
  void initData() async {
    String chinaAreaString = await DefaultAssetBundle.of(context)
        .loadString("china_area.json".jsonAssts);
    List<ChinaArea> temoData = [ChinaArea(name: "全国", code: "00")];
    temoData.addAll(chinaAreaFromMap(chinaAreaString));

    chinaAreaList = temoData.map((e) {
      return {
        e.name: e.children == null || e.children!.isEmpty
            ? ["无"]
            : e.children
                    ?.map((e1) => {
                          e1.name: e1.children == null || e1.children!.isEmpty
                              ? ["无"]
                              : e1.children?.map((e2) => e2.name).toList()
                        })
                    .toList() ??
                []
      };
    }).toList();
    await getClassification();
    getToolPlaceAcreage(true);
  }

  Widget initView(BuildContext context) {
    String citNmae = "";
    if (city.isEmpty) {
      citNmae = province;
    } else if (area.isEmpty) {
      citNmae = province + city;
    } else {
      citNmae = city + area;
    }
    final double topPadding = MediaQuery.of(context).padding.top;
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: "#DAF0EA".toColor,
      body: SmartRefresher(
        controller: refreshController,
        header: WaterDropMaterialHeader(
          color: Colors.white,
          backgroundColor: "#FF36C9C2".toColor,
          distance: 60.w,
        ),
        enablePullDown: true,
        enablePullUp: false,
        onRefresh: () {
          getToolPlaceAcreage(true);
        },
        onLoading: () {
          getToolPlaceAcreage();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: "#DAF0EA".toColor,
              elevation: 0,
              expandedHeight: 208.0.w,
              centerTitle: true,
              pinned: true,
              floating: true,
              snap: false,
              primary: true,
              title: Text(
                "合伙信息",
                style: TextStyle(
                    fontSize: 18.w,
                    color: aFF333333,
                    fontWeight: FontWeight.w600),
              ),
              leading: Container(
                margin: EdgeInsets.only(
                  left: 8.w,
                ),
                child: Button(
                  onPressed: () => popWidget(),
                  child: Text(
                    "< 退出",
                    style: TextStyle(fontSize: 12.w, color: aFF333333),
                  ),
                ),
              ),
              actions: [
                Button(
                  onPressed: () {
                    pushWidget(OpportunityToolSendPartnershipInformationPage(
                      toolPlaceAcreageList: toolPlaceAcreageList,
                      toolPlaceTypeList: toolPlaceTypeList,
                      businessTypeModelList: businessTypeModelList,
                    ));
                  },
                  child: Row(
                    children: [
                      Container(
                        child: Image.asset(
                          "fabuxinxi.png".imgAssts,
                          width: 16.w,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 5.w, right: 12.w),
                        child: Text(
                          "发布",
                          style: TextStyle(fontSize: 12.w, color: aFF333333),
                        ),
                      )
                    ],
                  ),
                )
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1,
                      colors: [
                        "#FF36C9C2".toColor,
                        "#FFDAF0EA".toColor,
                      ],
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        margin: EdgeInsets.only(top: 44.w),
                        padding: EdgeInsets.only(
                          left: 16.w,
                          top: topPadding.w,
                          right: 16.w,
                        ),
                        child: Image.asset("changdiicon.png".imgAssts),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
                pinned: true,
                delegate: MySliverDelegate(
                  minHeight: 150.w,
                  maxHeight: 150.w,
                  child: Container(
                      color: "#DAF0EA".toColor,
                      // margin: EdgeInsets.only(top: 8.w),
                      padding: EdgeInsets.only(
                          left: 12.w, top: 8.w, right: 12.w, bottom: 8.w),
                      child: Column(
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Button(
                                onPressed: () {
                                  siteInformationType.value = 0;
                                  getToolPlaceAcreage(true);
                                },
                                child: Obx(
                                  () => Column(
                                    children: <Widget>[
                                      Container(
                                        child: Text(
                                          "有项目找合伙",
                                          style: TextStyle(
                                              color:
                                                  siteInformationType.value == 0
                                                      ? "#FF01BEB6".toColor
                                                      : aFF666666,
                                              fontSize: 18.sp),
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(
                                            top: 10.w, bottom: 20.w),
                                        width: 68.w,
                                        height: 3.5.w,
                                        decoration: BoxDecoration(
                                          color: siteInformationType.value == 0
                                              ? "#FF34C1BB".toColor
                                              : Colors.transparent,
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4)),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(
                                    top: 4.w, left: 35.w, right: 35.w),
                                width: 1.w,
                                height: 15.w,
                                color: "#FF01BEB6".toColor,
                              ),
                              Button(
                                onPressed: () {
                                  siteInformationType.value = 1;
                                  getToolPlaceAcreage(true);
                                },
                                child: Obx(
                                  () => Column(
                                    children: <Widget>[
                                      Container(
                                        child: Text(
                                          "有优势寻项目",
                                          style: TextStyle(
                                              color:
                                                  siteInformationType.value == 1
                                                      ? "#FF01BEB6".toColor
                                                      : aFF666666,
                                              fontSize: 18.sp),
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(
                                            top: 10.w, bottom: 20.w),
                                        width: 68.w,
                                        height: 3.5.w,
                                        decoration: BoxDecoration(
                                          color: siteInformationType.value == 1
                                              ? "#FF34C1BB".toColor
                                              : Colors.transparent,
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4)),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.only(
                                  left: 8.w,
                                ),
                                // width: 64.w,
                                height: 26.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(5)),
                                  border: Border.all(
                                      color: const Color(0xFF33BFA3),
                                      width: 0.5),
                                  // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton(
                                      icon: Padding(
                                        padding: EdgeInsets.only(
                                          right: 8.w,
                                        ),
                                        child: Image.asset(
                                          "arrd.png".imgAssts,
                                          width: 8.w,
                                          height: 8.w,
                                          color: aFF333333,
                                        ),
                                      ),
                                      items: toolPlaceTypeList
                                          .map(
                                            (e) => DropdownMenuItem(
                                              value: e,
                                              child: SizedBox(
                                                child: Text(e.name,
                                                    style: TextStyle(
                                                        fontSize: 12.sp,
                                                        color: aFF333333)),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      hint: Obx(
                                        () => Text(
                                          toolPlaceType.value.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.clip,
                                          style: TextStyle(
                                              fontSize: 12.sp,
                                              color: aFF333333),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        toolPlaceType.value = value!;
                                        toolPlaceType.update((val) {
                                          val?.code = value.code;
                                          val?.name = value.name;
                                        });
                                        getToolPlaceAcreage(true);
                                      }),
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 8.w),
                                padding: EdgeInsets.only(
                                  left: 8.w,
                                ),
                                // width: 64.w,
                                height: 26.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(5)),
                                  border: Border.all(
                                      color: const Color(0xFF33BFA3),
                                      width: 0.5),
                                  // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton(
                                      icon: Padding(
                                        padding: EdgeInsets.only(
                                          right: 8.w,
                                        ),
                                        child: Image.asset(
                                          "arrd.png".imgAssts,
                                          width: 8.w,
                                          height: 8.w,
                                          color: aFF333333,
                                        ),
                                      ),
                                      items: toolPlaceAcreageList
                                          .map(
                                            (e) => DropdownMenuItem(
                                              value: e,
                                              child: SizedBox(
                                                child: Text(e.name,
                                                    style: TextStyle(
                                                        fontSize: 12.sp,
                                                        color: aFF333333)),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      hint: Obx(
                                        () => Text(
                                          toolPlaceAcreage.value.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.clip,
                                          style: TextStyle(
                                              fontSize: 12.sp,
                                              color: aFF333333),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        toolPlaceAcreage.value = value!;
                                        toolPlaceAcreage.update((val) {
                                          val?.code = value.code;
                                          val?.name = value.name;
                                        });
                                        getToolPlaceAcreage(true);
                                      }),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(left: 8.w),
                                  padding: EdgeInsets.only(
                                    left: 8.w,
                                  ),
                                  // width: 64.w,
                                  height: 26.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(5)),
                                    border: Border.all(
                                        color: const Color(0xFF33BFA3),
                                        width: 0.5),
                                    // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton(
                                        icon: Padding(
                                          padding: EdgeInsets.only(
                                            right: 8.w,
                                          ),
                                          child: Image.asset(
                                            "arrd.png".imgAssts,
                                            width: 8.w,
                                            height: 8.w,
                                            color: aFF333333,
                                          ),
                                        ),
                                        items: businessTypeModelList
                                            .map(
                                              (e) => DropdownMenuItem(
                                                value: e,
                                                child: SizedBox(
                                                  child: Text(e.name,
                                                      style: TextStyle(
                                                          fontSize: 12.sp,
                                                          color: aFF333333)),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        hint: Obx(
                                          () => Text(
                                            businessTypeModel.value.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.clip,
                                            style: TextStyle(
                                                fontSize: 12.sp,
                                                color: aFF333333),
                                          ),
                                        ),
                                        onChanged: (value) {
                                          businessTypeModel.value = value!;
                                          businessTypeModel.update((val) {
                                            val?.code = value.code;
                                            val?.name = value.name;
                                          });
                                          getToolPlaceAcreage(true);
                                        }),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 12.w,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: 8.w),
                                  padding: EdgeInsets.only(
                                    left: 8.w,
                                  ),
                                  // width: 64.w,
                                  height: 26.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(5)),
                                    border: Border.all(
                                        color: const Color(0xFF33BFA3),
                                        width: 0.5),
                                    // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                                  ),
                                  child: Button(
                                    onPressed: () {
                                      showPicker(context);
                                    },
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            child: Text(
                                              citNmae,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: true,
                                              style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: aFF333333),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              right: 8.w, left: 8.w),
                                          child: Image.asset(
                                            "arrd.png".imgAssts,
                                            width: 8.w,
                                            height: 8.w,
                                            color: aFF333333,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  alignment: Alignment.center,
                                  height: 28.w,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                        topLeft: 16.w.rdus,
                                        bottomLeft: 16.w.rdus,
                                        bottomRight: 16.w.rdus),
                                  ),
                                  child: TextField(
                                      controller: searchTextController,
                                      textInputAction: TextInputAction.search,
                                      keyboardType: TextInputType.text,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                      ),
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      decoration: InputDecoration(
                                          isCollapsed: true,
                                          border: const OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                          ),
                                          enabledBorder:
                                              const OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                          ),
                                          focusedBorder:
                                              const OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                          ),
                                          contentPadding: EdgeInsets.only(
                                            left: 8.w,
                                          ),
                                          hintText: "特长/行业/项目",
                                          hintStyle: TextStyle(
                                              color: aFF999999,
                                              fontSize: 14.sp),
                                          prefixIconConstraints:
                                              const BoxConstraints(
                                                  maxHeight: 11),
                                          suffixIcon: Button(
                                            onPressed: () {
                                              getToolPlaceAcreage(true);
                                            },
                                            child: Container(
                                              margin:
                                                  EdgeInsets.only(right: 8.w),
                                              child: Image.asset(
                                                  "sousuo.png".imgAssts,
                                                  width: 14.w,
                                                  height: 14.w),
                                            ),
                                          ),
                                          suffixIconConstraints: BoxConstraints(
                                              maxWidth: 22.w, maxHeight: 14.w)),
                                      onSubmitted: (text) {
                                        getToolPlaceAcreage(true);
                                      }),
                                ),
                              ),
                            ],
                          ),
                        ],
                      )),
                )),
            getToolPlaceListWidget(),
            SliverToBoxAdapter(
              child: SizedBox(
                height: bottomPadding,
              ),
            )
          ],
        ),
      ),
    );
  }

  getToolPlaceListWidget() {
    return SliverPadding(
      padding: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((BuildContext context, int index) {
          ToolPartnership item = toolPartnershipList[index];

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              pushWidget(OpportunityToolPartnershipInformationDetailPage(
                id: item.id,
              ));
            },
            child: Container(
              margin: EdgeInsets.only(top: 6.w, bottom: 6.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              padding: EdgeInsets.only(
                  left: 16.w, bottom: 12.w, top: 22.w, right: 10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.only(bottom: 12.w),
                    child: Text(
                      item.title,
                      style: TextStyle(
                          color: aFF333333,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  getContent(item),
                  Container(
                    margin: EdgeInsets.only(
                      top: 8.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(
                            right: 10.w,
                          ),
                          child: Column(
                            children: <Widget>[
                              Container(
                                child: ClipOval(
                                  child: UserAvatarWidget(
                                    size: Size(38.w, 38.w),
                                    avatar: item.avatar.imgURL,
                                    userId: item.userId,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Container(
                                    margin: EdgeInsets.only(right: 4.w),
                                    child: Text(item.username,
                                        style: TextStyle(
                                            fontSize: 13.sp, color: aFF333333)),
                                  ),
                                  Container(
                                    child: Text(item.zhiwei,
                                        style: TextStyle(
                                            fontSize: 10.sp, color: aFF999999)),
                                  ),
                                  Container(
                                    margin:
                                        EdgeInsets.only(right: 4.w, left: 4.w),
                                    child: ImageIcon(
                                      "renzheng.png".asstsImg,
                                      size: 10.w,
                                      color: item.isMember
                                          ? "#FF36C9C2".toColor
                                          : Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    item.isMember ? "已认证" : "未认证",
                                    style: TextStyle(
                                        fontSize: 10.sp,
                                        color: item.isMember
                                            ? "#FF36C9C2".toColor
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  Expanded(
                                      child: Text(item.updatedAt.utcYmd,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                              fontSize: 12.sp,
                                              color: aFF999999))),
                                ],
                              ),
                              Container(
                                margin: EdgeInsets.only(top: 8.w, bottom: 15.w),
                                child: Text(item.companyName,
                                    style: TextStyle(
                                        fontSize: 10.sp, color: aFF333333)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                      top: 21.w,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Container(
                          width: 80.w,
                          child: Button(
                            onPressed: () async {
                              if (!item.isLike) {
                                var response = await NetWork.postWithTokenHttp(
                                    Api.toolPartnershipLike,
                                    {"partnershipId": item.id});
                                if (response["code"] == 1) {
                                  item.isLike = true;
                                  item.likes++;
                                  setState(() {});
                                }
                              }
                            },
                            child: Row(
                              children: [
                                Image.asset(
                                  "ConsultingZan.png".imgAssts,
                                  width: 15.w,
                                  color: item.isLike ? null : Colors.grey,
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: 5.w),
                                  child: Text(
                                    item.likes.toString(),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: aFF333333,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 80.w,
                          child: Button(
                            child: Row(
                              children: [
                                Image.asset(
                                  "eye.png".imgAssts,
                                  width: 15.w,
                                  // color: Colors.black,
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: 5.w),
                                  child: Text(
                                    item.collect.toString(),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: aFF333333,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Container(
                          child: Button(
                            onPressed: () {
                              var params = json.encode({
                                "code": globalUserData!.code,
                                "pagetype": "card",
                                "id": item.userId
                              }).encodeBase64;
                              Get.bottomSheet(ShareView(
                                title: item.username,
                                content: item.companyName,
                                image: item.avatar.imgURL,
                                url:
                                    "https://m.huishangmai.cn/share.html?$params",
                              ));
                            },
                            child: Row(
                              children: [
                                Image.asset(
                                  "Consultingfenxiang.png".imgAssts,
                                  width: 15.w,
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: 5.w),
                                  child: Text(
                                    item.collect.toString(),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: aFF333333,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        }, childCount: toolPartnershipList.length),
      ),
    );
  }

  getContent(ToolPartnership item) {
    bool ishowImage = false;
    List<String> imagePaths = [];
    List contentList = [];
    try {
      var content = jsonDecode(item.content);
      contentList.addAll(content);
      content.forEach((element) {
        if (element is Map) {
          var insert = (element)["insert"];
          if (insert is Map) {
            String? imagePath = (insert)["image"];
            if (imagePath != null &&
                imagePath.isNotEmpty &&
                imagePaths.length < 3) {
              imagePaths.add(imagePath);
            }
          }
        }
      });
    } catch (e) {}

    if (imagePaths.isEmpty && contentList.isNotEmpty) {
      final doc = quillprefix.Document.fromJson(contentList);

      return Container(
        constraints: BoxConstraints(maxHeight: 120.w),
        color: Colors.white,
        child: quillprefix.QuillEditor(
          controller: quillprefix.QuillController(
              document: doc,
              selection: const TextSelection.collapsed(offset: 0)),
          scrollController: ScrollController(),
          scrollPhysics: NeverScrollableScrollPhysics(),
          scrollable: true,
          autoFocus: false,
          readOnly: true,
          expands: false,
          enableInteractiveSelection: false,
          enableSelectionToolbar: false,
          padding: EdgeInsets.zero,
          focusNode: FocusNode(),
          embedBuilders: [
            ...FlutterQuillEmbeds.builders(),
          ],
        ),
      );
    } else if (imagePaths.isEmpty) {
      return Container(
        child: Text(
          item.content,
          style: TextStyle(color: aFF666666, fontSize: 14.sp),
        ),
      );
    }

    List<Widget> rowList = [];
    double imageWidth = 320.w;
    double imageHeight = 180.w;

    if (imagePaths.length == 2) {
      imageWidth = 159.w;
      imageHeight = 89.w;
    } else if (imagePaths.length == 3) {
      imageWidth = 105.w;
      imageHeight = 60.w;
    }
    for (var element in imagePaths) {
      rowList.add(
        Expanded(
          child: Container(
            width: imageWidth,
            height: imageHeight,
            margin: EdgeInsets.all(4.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3.w),
              child: CachedNetworkImage(
                imageUrl: element.imgURL,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      constraints: BoxConstraints(maxHeight: 273.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: rowList,
      ),
    );
  }

  showPicker(BuildContext context) async {
    Picker picker = Picker(
        adapter: PickerDataAdapter<String>(pickerData: chinaAreaList),
        changeToFirst: false,
        textAlign: TextAlign.left,
        textStyle: const TextStyle(color: aFF333333),
        selectedTextStyle: TextStyle(
          color: "#FF36C9C2".toColor,
        ),
        columnPadding: const EdgeInsets.all(8.0),
        cancelTextStyle: TextStyle(
            color: "#FF36C9C2".toColor,
            fontWeight: FontWeight.w400,
            fontSize: 16.sp),
        confirmTextStyle: TextStyle(
            color: "#FF36C9C2".toColor,
            fontWeight: FontWeight.w400,
            fontSize: 16.sp),
        onConfirm: (Picker picker, List value) {
          List selectdValues = picker.getSelectedValues();
          province = city = area = "";
          if (selectdValues.length == 1) {
            province = selectdValues[0];
          }
          if (selectdValues.length == 2) {
            province = selectdValues[0];
            city = selectdValues[1] == "无" ? "" : selectdValues[1];
          }
          if (selectdValues.length == 3) {
            province = selectdValues[0];
            city = selectdValues[1] == "无" ? "" : selectdValues[1];
            area = selectdValues[2] == "无" ? "" : selectdValues[2];
          }
          setState(() {});
        });

    picker.showModal(context);
  }
}
