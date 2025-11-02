import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/BusinessOrgListResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class SelectBusinessOrgLisPage extends StatefulWidget {
  final List<BusinessOrg>? didSelectBusinessOrgList;
  final int maxSelect;

  const SelectBusinessOrgLisPage(
      {Key? key, this.didSelectBusinessOrgList, this.maxSelect = 0})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  SelectBusinessOrgLisPageState createState() {
    SelectBusinessOrgLisPageState state =
        SelectBusinessOrgLisPageState(didSelectBusinessOrgList, maxSelect);
// state.isShowLoading = false;
    return state;
  }
}

class SelectBusinessOrgLisPageState
    extends BaseState<SelectBusinessOrgLisPage> {
  final List<BusinessOrg>? didSelectBusinessOrgList;
  List<BusinessOrg> businessOrgList = [];
  final RefreshController refreshController = RefreshController();
  final int maxSelect;

  int current = 1;
  int pageSize = 20;

  SelectBusinessOrgLisPageState(this.didSelectBusinessOrgList, this.maxSelect);

  ///获取社群列表
  getCommunityData([bool upDate = false]) async {
    if (upDate) {
      current = 1;
      businessOrgList.clear();
    }
    var response = await NetWork.getHttp(
        Api.businessOrgMycreate, {"current": current, "pageSize": pageSize});
    if (response["code"] == 1) {
      BusinessOrgListResponse res = BusinessOrgListResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        if (didSelectBusinessOrgList != null &&
            didSelectBusinessOrgList!.isNotEmpty) {
          for (var element in res.data) {
            if (didSelectBusinessOrgList!
                .any((anelement) => anelement.id.contains(element.id))) {
              element.didSelect?.value = true;
            }
          }
        }

        businessOrgList.addAll(res.data);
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
  void initData() {
    getCommunityData(true);
  }

  @override
  Widget initView(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          title: Text(
            "选择社群",
            style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600),
          ),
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
          actions: [
            Button(
              onPressed: () {
                popWidget(
                    obj: businessOrgList
                        .where((element) => element.didSelect!.value)
                        .toList());
              },
              child: Container(
                margin: EdgeInsets.only(right: 12.w),
                child: Text(
                  "确定",
                  style: TextStyle(
                      color: aFFBB937A,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600),
                ),
              ),
            )
          ],
        ),
        body: SafeArea(
            child: Container(
                child: SmartRefresher(
                    controller: refreshController,
                    header: WaterDropMaterialHeader(
                      distance: 60.w,
                    ),
                    enablePullUp: true,
                    onRefresh: () {
                      getCommunityData(true);
                    },
                    onLoading: () {
                      getCommunityData();
                    },
                    child: ListView.separated(
                        itemBuilder: itemBuilder,
                        separatorBuilder: separatorBuilder,
                        itemCount: businessOrgList.length)))));
  }

  Widget itemBuilder(BuildContext context, int index) {
    BusinessOrg org = businessOrgList[index];
    return Container(
      padding: EdgeInsets.only(top: 15.w, left: 19.w, right: 14.5.w),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
              top: index == 0 ? 13.rdus : Radius.zero,
              bottom:
                  index == businessOrgList.length - 1 ? 13.rdus : Radius.zero)),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                color: Colors.white,
                child: Column(
                  children: <Widget>[
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: org.logo.imgURL,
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
                    Container(
                      margin: EdgeInsets.only(top: 4.w),
                      child: Text(
                        org.city,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                            color: aFF333333,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                  child: Container(
                margin: EdgeInsets.only(left: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 20.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              org.orgName,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                  color: aFF333333,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          Container(
                            child: Obx(
                              () => Checkbox(
                                value: org.didSelect?.value,
                                onChanged: (value) {
                                  if (maxSelect == 0 || !value!) {
                                    org.didSelect?.value = value!;
                                  } else {
                                    var didSelectS = businessOrgList.where(
                                        (element) => element.didSelect!.value);
                                    if (didSelectS.length < maxSelect) {
                                      org.didSelect?.value = value;
                                    } else {
                                      org.didSelect?.value = false;
                                      showToast("只允许选择$maxSelect个");
                                    }
                                  }
                                },
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(bottom: 2.w),
                      margin: EdgeInsets.only(top: 8.w, bottom: 10.w),
                      child: Text(
                        org.keyword,
                        maxLines: 1,
                        style: TextStyle(
                          color: aFFADADAD,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          width: 26.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(1)),
                            border: Border.all(color: aFFBB937A, width: 0.5),
                            // boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                          ),
                          child: Text(
                            org.orgKind.value,
                            maxLines: 1,
                            style: TextStyle(
                              color: aFFBB937A,
                              fontSize: 10.sp,
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(
                            left: 14.w,
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: "入会费：",
                              style: TextStyle(
                                  fontSize: 11.sp,
                                  color: aFF666666,
                                  fontWeight: FontWeight.w600),
                              children: [
                                TextSpan(
                                    text: org.fee == 0
                                        ? "免 费"
                                        : "${org.fee.toStringAsFixed(0)}元 起",
                                    style: const TextStyle(color: aFFBB937A))
                              ],
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 14.w),
                          child: Text(
                            "成员数：${org.member}人",
                            style: TextStyle(
                                fontSize: 11.sp,
                                color: aFF666666,
                                fontWeight: FontWeight.w600),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ))
            ],
          ),
          index == businessOrgList.length - 1
              ? Container(
                  margin: EdgeInsets.only(top: 16.w),
                )
              : Container(
                  margin: EdgeInsets.only(top: 16.w),
                  color: aFFF7F7F7,
                  height: 1.w,
                  width: double.infinity,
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
