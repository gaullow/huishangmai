import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/UserSearchPhoneResponse.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneAddressBookItem {
  Contact contact;
  UserSearchPhone? userSearchPhone;
  PhoneAddressBookItem(this.contact, this.userSearchPhone);
}

class PhoneAddressBookPage extends StatefulWidget {
  const PhoneAddressBookPage({Key? key}) : super(key: key);

  @override
// ignore: no_logic_in_create_state
  PhoneAddressBookPageState createState() {
    PhoneAddressBookPageState state = PhoneAddressBookPageState();
// state.isShowLoading = false;
    return state;
  }
}

class PhoneAddressBookPageState extends BaseState<PhoneAddressBookPage> {
  List<Contact> phoneContacts = [];
  List<PhoneAddressBookItem> phoneAddressBookItemList = [];
  final RefreshController refreshController = RefreshController();
  int current = 0;
  int pageSize = 20;

  @override
  void initData() async {
    if (await FlutterContacts.requestPermission(readonly: true)) {
      // Get all contacts (lightly fetched)
      phoneContacts = await FlutterContacts.getContacts(withProperties: true);

      phoneContacts.removeWhere((element) {
        if (element.phones.isEmpty) {
          return true;
        }

        return !element.phones.first.number.isPhoneNumber;
      });
    }
    // dismissLoading();
    getUserSearchPhone();
  }

  getUserSearchPhone([bool upDate = false]) async {
    if (upDate) {
      current = 1;
    }
    int start = current * pageSize;
    int end = current * pageSize + pageSize;
    List<Contact> phoneContactsTemp = phoneContacts.sublist(current * pageSize,
        end > phoneContacts.length ? phoneContacts.length : end);
    List<String> phoneList =
        phoneContactsTemp.map((e) => e.phones.first.number).toList();
    var response = await NetWork.postWithTokenHttp(
        Api.userSearchPhone, {"phones": phoneList});
    if (response["code"] == 1) {
      UserSearchPhoneResponse res = UserSearchPhoneResponse.fromMap(response);
      if (res.data.isNotEmpty) {
        for (var item in phoneContactsTemp) {
          UserSearchPhone? userSearchPhone;
          for (var element in res.data) {
            if (item.phones.first.number.contains(element.phone)) {
              userSearchPhone = element;
              break;
            }
          }
          phoneAddressBookItemList
              .add(PhoneAddressBookItem(item, userSearchPhone));
        }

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

  Widget initView(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0.5.w,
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
          title: Text(
            "查看手机通讯录",
            style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
            ),
          ),
        ),
        body: SmartRefresher(
            controller: refreshController,
            header: WaterDropMaterialHeader(
              distance: 60.w,
            ),
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: () {
              getUserSearchPhone(true);
            },
            onLoading: () {
              getUserSearchPhone();
            },
            child: ListView.separated(
                itemBuilder: itemBuilder,
                separatorBuilder: separatorBuilder,
                itemCount: phoneAddressBookItemList.length)));
  }

  Widget? itemBuilder(BuildContext context, int index) {
    PhoneAddressBookItem item = phoneAddressBookItemList[index];
    return Container(
      margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 20.w, bottom: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.contact.displayName,
                  style: TextStyle(color: aFF333333, fontSize: 18.sp),
                ),
                Text(
                  "会商脉用户名：" + (item.userSearchPhone?.username ?? ""),
                  style: TextStyle(color: aFF333333, fontSize: 12.sp),
                ),
              ],
            ),
          ),
          item.userSearchPhone!.isFriend
              ? Text("已添加", style: TextStyle(color: aFF333333, fontSize: 12.sp))
              : Container(
                  margin: EdgeInsets.only(),
                  child: Button(
                    onPressed: () async {
                      if (item.userSearchPhone!.id.isEmpty) {
                        final Uri smsLaunchUri = Uri(
                          scheme: 'sms',
                          path: '${item.contact.phones.first.number}',
                          queryParameters: <String, String>{
                            'body':
                                '【会商脉】我正在使用会商脉商业社交工具，邀请你加入商业社群~拓展市场渠道、获取商业信息、谋求共同发展，网址：https://www.huishangmai.cn/',
                          },
                        );
                        launchUrl(smsLaunchUri);
                      } else {
                        var response = await NetWork.postWithTokenHttp(
                            Api.friendApprove,
                            {"friendId": item.userSearchPhone?.id});
                        if (response["code"] == 1) {
                          showToast("已申请请等待对方审核");
                        }
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.only(
                          left: 16.w, top: 8.w, right: 16.w, bottom: 8.w),
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: [0.0, 1.0],
                            colors: [aFFCDB4A0, aFFBB937A],
                          ),
                          borderRadius: BorderRadius.all(3.w.rdus)),
                      child: Text(
                          item.userSearchPhone!.id.isEmpty ? "邀  请" : "添加好友",
                          style:
                              TextStyle(color: Colors.white, fontSize: 12.sp)),
                    ),
                  ),
                )
        ],
      ),
    );
  }

  Widget separatorBuilder(BuildContext context, int index) {
    return Container(
      height: 0.5.w,
      color: aFFBFBFBF,
    );
  }
}
