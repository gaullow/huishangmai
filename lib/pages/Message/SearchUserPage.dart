import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/UserAvatarWidget.dart';
import 'package:hsm/model/UserSearchPhoneResponse.dart';

class SearchUserPage extends StatefulWidget {
  const SearchUserPage({Key? key}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  SearchUserPageState createState() {
    SearchUserPageState state = SearchUserPageState();
    state.isShowLoading = false;
    return state;
  }
}

class SearchUserPageState extends BaseState<SearchUserPage> {
  late TextEditingController searchTextController = TextEditingController();
  RxList<UserSearchPhone> userSearchPhones = RxList<UserSearchPhone>();

  searchUser() async {
    userSearchPhones.clear();
    String search = searchTextController.text;
    var response = await NetWork.getWithTokenHttp(
        Api.userSearchGlobal, {"search": search});
    if (response["code"] == 1) {
      UserSearchPhone data = UserSearchPhone.fromMap(response["data"]);
      userSearchPhones.add(data);
    }
    setState(() {});
  }

  @override
  void initData() {}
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
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                popWidget();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        title: Text(
          "添加好友",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Container(
            alignment: Alignment.center,
            height: 44.w,
            color: Colors.white,
            margin: EdgeInsets.only(
              left: 8.w,
            ),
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
                    hintText: "请输入手机号/ID号添加好友",
                    hintStyle: TextStyle(color: aFF666666, fontSize: 12.sp),
                    prefixIconConstraints: const BoxConstraints(maxHeight: 11),
                    suffixIcon: Button(
                      onPressed: () {
                        searchUser();
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 8.w),
                        child: Image.asset("search.png".imgAssts,
                            width: 14.w, height: 14.w),
                      ),
                    ),
                    suffixIconConstraints:
                        BoxConstraints(maxWidth: 22.w, maxHeight: 14.w)),
                onSubmitted: (text) {
                  searchUser();
                }),
          ),
          Expanded(
            child: ListView.separated(
                itemBuilder: itemBuilder,
                separatorBuilder: separatorBuilder,
                itemCount: userSearchPhones.length),
          )
        ],
      ),
    );
  }

  Widget? itemBuilder(BuildContext context, int index) {
    UserSearchPhone item = userSearchPhones[index];
    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.all(8.w.rdus)),
      child: Row(
        children: [
          Container(
            child: ClipOval(
              child: UserAvatarWidget(
                size: Size(36.w, 36.w),
                avatar: item.avatar.imgURL,
                userId: item.id,
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: 8.w),
              child: Text(
                item.username,
                style: TextStyle(fontSize: 15.sp, color: aFF333333),
              ),
            ),
          ),
          item.isFriend
              ? Text("已添加", style: TextStyle(color: aFF333333, fontSize: 12.sp))
              : Container(
                  margin: EdgeInsets.only(),
                  child: Button(
                    onPressed: () async {
                      var response = await NetWork.postWithTokenHttp(
                          Api.friendApprove, {"friendId": item.id});
                      if (response["code"] == 1) {
                        showToast("已申请请等待对方审核");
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
                      child: Text("添加好友",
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
      height: 12.w,
    );
  }
}
