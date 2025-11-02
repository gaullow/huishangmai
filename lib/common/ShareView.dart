import 'package:fluwx/fluwx.dart';
import 'package:hsm/common/BaseState.dart';

class ShareView extends StatefulWidget {
  final String title;
  final String content;
  final String url;
  final String? image;
  const ShareView(
      {Key? key,
      required this.title,
      required this.content,
      required this.url,
      this.image})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  ShareViewState createState() {
    ShareViewState state = ShareViewState();
    state.isShowLoading = false;
    return state;
  }
}

class ShareViewState extends BaseState<ShareView> {
  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return Container(
      height: 278.w,
      decoration: BoxDecoration(
        color: "#FFF0F0F0".toColor,
        borderRadius: BorderRadius.only(
          topLeft: 16.w.rdus,
          topRight: 16.w.rdus,
        ),
      ),
      padding: EdgeInsets.only(left: 20.w, top: 26.w, right: 20.w),
      child: Column(
        children: <Widget>[
          Container(
            child: Text(
              "分享",
              style: TextStyle(fontSize: 16.sp),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 25.w),
            child: Row(
              children: [
                Container(
                  child: Button(
                      onPressed: () async {
                        popWidget();
                        await registerWxApi(
                            appId: "wx431806ad430f178f",
                            universalLink: 'https://www.huishangmai.cn');
                        // await registerWxApi(appId: Utils.appId, universalLink: 'https://www.jslt.cn/');
                        var model = WeChatShareWebPageModel(
                          widget.url,
                          title: widget.title,
                          description: widget.content,
                          thumbnail: WeChatImage.network(
                              widget.image == null || widget.image!.isEmpty
                                  ? 'https://img.huishangmai.cn/icon/custom.png'
                                  : widget.image!),
                          scene: WeChatScene.SESSION,
                        );
                        shareToWeChat(model)
                            .then((value) => {print('shareRes, $value')});
                      },
                      child: Column(
                        children: <Widget>[
                          Image.asset("weixin.png".imgAssts,
                              width: 50.w, height: 50.w),
                          Container(
                            margin: EdgeInsets.only(top: 5.w),
                            child:
                                Text("微信好友", style: TextStyle(fontSize: 10.sp)),
                          ),
                        ],
                      )),
                ),
                Container(
                  margin: EdgeInsets.only(left: 16.sp),
                  child: Button(
                      onPressed: () async {
                        popWidget();
                        await registerWxApi(
                            appId: "wx431806ad430f178f",
                            universalLink: 'https://www.huishangmai.cn');

                        var model = WeChatShareWebPageModel(
                          widget.url,
                          title: widget.title,
                          description: widget.content,
                          thumbnail: WeChatImage.network(
                              widget.image == null || widget.image!.isEmpty
                                  ? 'https://img.huishangmai.cn/icon/custom.png'
                                  : widget.image!),
                          scene: WeChatScene.TIMELINE,
                        );
                        shareToWeChat(model)
                            .then((value) => {print('shareRes, $value')});
                      },
                      child: Column(
                        children: <Widget>[
                          Image.asset("pengyouquan.png".imgAssts,
                              width: 50.w, height: 50.w),
                          Container(
                            margin: EdgeInsets.only(top: 5.w),
                            child: Text("微信朋友圈",
                                style: TextStyle(fontSize: 10.sp)),
                          ),
                        ],
                      )),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
