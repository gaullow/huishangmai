// ignore: file_names
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/TXIM/init_step.dart';
import 'package:hsm/model/BalanceInfoResponse.dart';
import 'package:hsm/model/GetXBalanceModel.dart';
import 'package:hsm/pages/My/MySecurityFuwuxieyiPage.dart';
import 'package:hsm/pages/My/MySecurityYinsibaohuPage.dart';
import 'package:hsm/pages/Opportunity/ConsultationDetailPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityAdDetailPage.dart';
import 'package:hsm/pages/Org/OrgDetailPage.dart';
import 'package:hsm/pages/Org/OrgListPage.dart';
import 'package:hsm/pages/Message/MsssagePage.dart';
import 'package:hsm/pages/My/MyPage.dart';
import 'package:hsm/pages/Opportunity/OpportunityPage.dart';
import 'package:hsm/pages/VisitingCard/VisitingCardPage.dart';
import 'package:hsm/service/Pay.dart';
import 'package:tencent_chat_push_for_china/tencent_chat_push_for_china.dart';
import 'package:tencent_cloud_chat_uikit/data_services/core/core_services.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:badges/badges.dart' as badges;
import 'package:url_launcher/url_launcher.dart';

// import 'package:moblink/moblink.dart';
///主页
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  @override
  // ignore: no_logic_in_create_state
  HomePageState createState() {
    HomePageState state = HomePageState();
    state.isShowLoading = false;
    return state;
  }
}

class HomePageState extends BaseState<HomePage> with WidgetsBindingObserver {
  bool returnConfirm = false;
  // int currentIndex = 0;
  late List<Widget> bodyPageList;
  final CoreServicesImpl _coreInstance = TIMUIKitCore.getInstance();
  final V2TIMManager _sdkInstance = TIMUIKitCore.getSDKInstance();

  GetXHomePageController getXHomePageController =
      Get.put(GetXHomePageController());
  GetXBalanceController getXBalanceController =
      Get.put(GetXBalanceController());
  GetXImMsgController getXImMsgController = Get.put(GetXImMsgController());

  late V2TimAdvancedMsgListener timAdvancedMsgListener;
  final timNewMessage = false.obs;

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  StreamSubscription<Uri>? _linkAllUriLinkStream;
  // late SVGAAnimationController animationController;

  void dispose() {
    _linkSubscription?.cancel();
    _linkAllUriLinkStream?.cancel();
    TencentImSDKPlugin.v2TIMManager
        .getMessageManager()
        .removeAdvancedMsgListener(listener: timAdvancedMsgListener);

    // this.animationController.dispose();
    super.dispose();
  }

  void handleClickNotification(Map<String, dynamic> msg) async {
    String ext = msg['ext'] ?? "";
    Map<String, dynamic> extMsp = jsonDecode(ext);
    String convId = extMsp["conversationID"] ?? "";
    // Here, you can jump to target conversation via `convId`. Example below:

    // V2TimConversation? targetConversation =
    //    await _conversationService.getConversation(conversationID: convId);
    // print("TUIKitPush | onclickonflutter: $msg");
    // if(targetConversation != null){
    //   Future.delayed(const Duration(milliseconds: 100),(){
    //     Navigator.push(
    //         context,
    //         MaterialPageRoute(
    //           builder: (context) => Chat(
    //             selectedConversation: targetConversation,
    //           ),
    //         ));
    //   });
    // }
  }

  loginTim() async {
    if (globalUserData?.token != null) {
      var response = await NetWork.postWithTokenHttp(Api.timUserSig);
      if (response["code"] == 1) {
        _coreInstance
            .login(
                userID: globalUserData!.code, userSig: response["data"]["sig"])
            .then((value) async {
          if (value.code == 0) {
            // // 创建文本消息
            // V2TimValueCallback<V2TimMsgCreateInfoResult> createTextMessageRes =
            //     await TencentImSDKPlugin.v2TIMManager
            //         .getMessageManager()
            //         .createTextMessage(
            //           text: "ok", // 文本信息
            //         );
            // if (createTextMessageRes.code == 0) {
            //   // 文本信息创建成功
            //   String? id = createTextMessageRes.data?.id;
            //   // 发送文本消息
            //   // 在sendMessage时，若只填写receiver则发个人用户单聊消息
            //   //                 若只填写groupID则发群组消息
            //   //                 若填写了receiver与groupID则发群内的个人用户，消息在群聊中显示，只有指定receiver能看见
            //   V2TimValueCallback<V2TimMessage> sendMessageRes =
            //       await TencentImSDKPlugin.v2TIMManager
            //           .getMessageManager()
            //           .sendMessage(
            //               id: id!, receiver: "administrator", groupID: "");
            //   if (sendMessageRes.code == 0) {
            //     // 发送成功
            //   }
            // }
            getConversationListByConversaionIds(
                ["c2c_system", "c2c_org", "c2c_shop"]);
          }

          print("IM登录结果" + value.code.toString() + value.desc);
        });
      }
    }
  }

  initImAndPush() async {
    await FlutterDownloader.initialize(debug: false, ignoreSsl: true);
    await PayService.init();
    InitStep.setCustomSticker(context);
    final CoreServicesImpl _coreInstance = TIMUIKitCore.getInstance();
    _coreInstance.setTheme(
        theme: TUITheme(
      primaryColor: aFFBB937A,
      secondaryColor: aFFCA9124,
      lightPrimaryColor: aFFCDB4A0,
    ));

    await _coreInstance.init(
        sdkAppID:
            1400812295, // Replace 0 with the SDKAppID of your IM application when integrating
        language: LanguageEnum.zhHans, // 界面语言配置，若不配置，则跟随系统语言
        loglevel: LogLevelEnum.V2TIM_LOG_DEBUG,
        onTUIKitCallbackListener: (TIMCallback
            callbackValue) {}, // [建议配置，详见此部分](https://cloud.tencent.com/document/product/269/70746#callback)
        listener: V2TimSDKListener());
    initImListener();

    await loginTim();

    ChannelPush.init(handleClickNotification);
    if (Platform.isIOS) {
      await TencentImSDKPlugin.v2TIMManager.setAPNSListener();
    }
    await uploadBuzIDAndToken();
    Future.delayed(const Duration(seconds: 5), () async {
      final bool isUploadSuccess =
          await ChannelPush.uploadToken(PushConfig.appInfo);
      print("Push token upload result: $isUploadSuccess");
    });
  }

  initImListener() {
    // 创建消息监听器
    timAdvancedMsgListener = V2TimAdvancedMsgListener(
      onRecvC2CReadReceipt: (List<V2TimMessageReceipt> receiptList) {
        //单聊已读回调
      },
      onRecvMessageModified: (V2TimMessage message) {
        // msg 为被修改之后的消息对象
      },
      onRecvMessageReadReceipts: (List<V2TimMessageReceipt> receiptList) {
        //群聊已读回调
        receiptList.forEach((element) {
          element.groupID; // 群id
          element.msgID; // 已读回执消息 ID
          element.readCount; // 群消息最新已读数
          element.unreadCount; // 群消息最新未读数
          element.userID; //  C2C 消息对方 ID
        });
      },
      onRecvMessageRevoked: (String messageid) {
        // 在本地维护的消息中处理被对方撤回的消息
      },
      onRecvNewMessage: (V2TimMessage message) async {
        timNewMessage.value = true;
        // 处理文本消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_TEXT) {
          if (message.sender == "system") {
            getXImMsgController.systemMsgNew.value = true;
            getXImMsgController.systemMsg.value = message.textElem!.text!;
          }
          if (message.sender == "org") {
            getXImMsgController.orgMsgNew.value = true;
            getXImMsgController.orgMsg.value = message.textElem!.text!;
          }
          if (message.sender == "shop") {
            getXImMsgController.productMsgNew.value = true;
            getXImMsgController.productMsg.value = message.textElem!.text!;
          }
          message.textElem?.text;
        }
        // 使用自定义消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_CUSTOM) {
          message.customElem?.data;
          message.customElem?.desc;
          message.customElem?.extension;
        }
        // 使用图片消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_IMAGE) {
          message.imageElem
              ?.path; // 图片上传时的路径，消息发送者才会有这个字段，消息发送者可用这个字段将图片预先上屏，优化上屏体验。
          message.imageElem?.imageList?.forEach((element) {
            // 遍历大图、原图、缩略图
            // 解析图片属性
            element?.height;
            element?.localUrl;
            element?.size;
            element?.type; // 大图 缩略图 原图
            element?.url;
            element?.uuid;
            element?.width;
          });
        }
        // 处理视频消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_VIDEO) {
          // 解析视频消息属性，封面、播放地址、宽高、大小等。
          message.videoElem?.UUID;
          message.videoElem?.duration;
          message.videoElem?.localSnapshotUrl;
          message.videoElem?.localVideoUrl;
          message.videoElem?.snapshotHeight;
          message.videoElem?.snapshotPath;
          // ...
        }
        // 处理音频消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_SOUND) {
          // 解析语音消息 播放地址，本地地址，大小，时长等。
          message.soundElem?.UUID;
          message.soundElem?.dataSize;
          message.soundElem?.duration;
          message.soundElem?.localUrl;
          message.soundElem?.url;
          // ...
        }
        // 处理文件消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_FILE) {
          // 解析文件消息 文件名、文件大小、url等
          message.fileElem?.UUID;
          message.fileElem?.fileName;
          message.fileElem?.fileSize;
          message.fileElem?.localUrl;
          message.fileElem?.path;
          message.fileElem?.url;
        }
        // 处理位置消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_LOCATION) {
          // 解析地理位置消息，经纬度、描述等
          message.locationElem?.desc;
          message.locationElem?.latitude;
          message.locationElem?.longitude;
        }
        // 处理表情消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_FACE) {
          message.faceElem?.data;
          message.faceElem?.index;
        }
        // 处理群组tips文本消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_GROUP_TIPS) {
          message.groupTipsElem?.groupID; // 所属群组
          message.groupTipsElem?.type; // 群Tips类型
          message.groupTipsElem?.opMember; // 操作人资料
          message.groupTipsElem?.memberList; // 被操作人资料
          message.groupTipsElem?.groupChangeInfoList; // 群信息变更详情
          message.groupTipsElem?.memberChangeInfoList; // 群成员变更信息
          message.groupTipsElem?.memberCount; // 当前群在线人数
        }
        // 处理合并消息消息
        if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_MERGER) {
          message.mergerElem?.abstractList;
          message.mergerElem?.isLayersOverLimit;
          message.mergerElem?.title;
          V2TimValueCallback<List<V2TimMessage>> download =
              await TencentImSDKPlugin.v2TIMManager
                  .getMessageManager()
                  .downloadMergerMessage(
                    msgID: message.msgID!,
                  );
          if (download.code == 0) {
            List<V2TimMessage>? messageList = download.data;
          }
        }
        if (message.textElem?.nextElem != null) {
          //通过第一个 Elem 对象的 nextElem 方法获取下一个 Elem 对象，如果下一个 Elem 对象存在，会返回 Elem 对象实例，如果不存在，会返回 null。
        }
      },
      onSendMessageProgress: (V2TimMessage message, int progress) {
        //文件上传进度回调
      },
    );
    // 添加高级消息的事件监听器
    TencentImSDKPlugin.v2TIMManager
        .getMessageManager()
        .addAdvancedMsgListener(listener: timAdvancedMsgListener);
  }

  linkJumpToPage(Uri uri) {
    List<String> paramsList = uri.query.decodeUri.split("?");

    Map params = jsonDecode(paramsList.last.decodeBase64);
    if (params["pagetype"] == "card") {
      pushWidget(VisitingCardPage(
        userId: params["id"],
      ));
    } else if (params["pagetype"] == "org") {
      pushWidget(OrgDetailPage(
        orgId: params["id"],
      ));
    } else if (params["pagetype"] == "AdDetail") {
      pushWidget(OpportunityAdDetailPage(
        mediaAdvertiseId: params["id"],
      ));
    } else if (params["pagetype"] == "consultation") {
      pushWidget(ConsultationDetailPage(
        consultationID: params["id"],
      ));
    }
  }

  @override
  void initState() {
    bodyPageList = [
      const OrgListPage(),
      const VisitingCardPage(),
      const OpportunityPage(),
      if (globa_isShow) const MsssagePage(),
      const MyPage(),
      const OrgDetailPage(),
    ];
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  Future<int?> _getTotalUnreadCount() async {
    final res = await _sdkInstance
        .getConversationManager()
        .getTotalUnreadMessageCount();
    if (res.code == 0) {
      return res.data ?? 0;
    }
    return null;
  }

  getConversationListByConversaionIds(List<String> conversationIDList) async {
    final res = await _sdkInstance
        .getConversationManager()
        .getConversationListByConversaionIds(
            conversationIDList: conversationIDList);
    if (res.code == 0) {
      List<V2TimConversation>? conversation = res.data;
      if (conversation != null) {
        for (var element in conversation) {
          if (element.userID == "system") {
            getXImMsgController.systemMsgNew.value = true;
            getXImMsgController.systemMsg.value =
                element.lastMessage!.textElem!.text!;
          }
          if (element.userID == "org") {
            getXImMsgController.orgMsgNew.value = true;
            getXImMsgController.orgMsg.value =
                element.lastMessage!.textElem!.text!;
          }
          if (element.userID == "shop") {
            getXImMsgController.productMsgNew.value = true;
            getXImMsgController.productMsg.value =
                element.lastMessage!.textElem!.text!;
          }
        }
      }
    }
    return null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    print("--" + state.toString());
    int? unreadCount = await _getTotalUnreadCount();
    switch (state) {
      case AppLifecycleState.inactive:
        if (Platform.isAndroid) {
          _coreInstance.setOfflinePushStatus(
              status: AppStatus.background, totalCount: unreadCount);
        }

        if (unreadCount != null) {
          ChannelPush.setBadgeNum(unreadCount);
        }
        break;
      case AppLifecycleState.resumed:
        if (Platform.isAndroid) {
          _coreInstance.setOfflinePushStatus(status: AppStatus.foreground);
        }
        break;
      case AppLifecycleState.paused:
        if (Platform.isAndroid) {
          _coreInstance.setOfflinePushStatus(
              status: AppStatus.background, totalCount: unreadCount);
        }
        if (unreadCount != null) {
          ChannelPush.setBadgeNum(unreadCount);
        }
        break;
    }
  }

  uploadBuzIDAndToken() async {
    int? businessID = await TimUiKitPushPlugin.getBuzId(PushConfig.appInfo);
    String token = await ChannelPush.getDeviceToken();
    if (token != "") {
      // Send token and businessID to Tencent Cloud IM Server. Example below:

      V2TimCallback v2TimCallback = await _coreInstance.setOfflinePushConfig(
          token: token, businessID: businessID);
      print(v2TimCallback);
    }
  }

  @override
  void initData() async {
    if (globa_isNeedUpdate) {
      WidgetsBinding.instance.addPostFrameCallback((callback) {
        Get.defaultDialog(
          confirmTextColor: Colors.white,
          title: "版本更新提示",
          content: Container(
            padding: EdgeInsets.all(16.w),
            height: 120.w,
            child: Text.rich(
              TextSpan(
                  style: TextStyle(
                    color: aFF333333,
                    fontSize: 16.sp,
                  ),
                  children: [
                    TextSpan(
                      text: "尊敬的用户您好为了能为您服务，需要更新到最新版本",
                    ),
                  ]),
            ),
          ),
          textConfirm: "更新",
          textCancel: "取消",
          onCancel: () {
            if (Platform.isAndroid) {
              SystemNavigator.pop();
            } else if (Platform.isIOS) {
              exit(0);
            }
          },
          onConfirm: () {
            if (Platform.isAndroid) {
              launchURL("https://img.huishangmai.cn/apk/huishangmai.apk");
            } else if (Platform.isIOS) {
              launchURL("https://apps.apple.com/cn/app/id1633654370");
            }
          },
        );
      });

      return;
    }
    // this.animationController = SVGAAnimationController(vsync: this);
    // Get the initial/first link.
// This is useful when app was terminated (i.e. not started)
    getBalanceInfo();
    final initurl = await _appLinks.getInitialAppLink();
    print("收到的initurl： ${initurl?.fragment}");
    print("收到的initurl： ${initurl?.path}");
    if (initurl != null) {
      Future.delayed(Duration(microseconds: 500), linkJumpToPage(initurl));
    }
// Do something (navigation, ...)

// Subscribe to further events when app is started.
// (Use stringLinkStream to get it as [String])
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      print("收到的uri： ${uri.fragment}");
    });

// consultation AdDetail card org
    _linkAllUriLinkStream = _appLinks.allUriLinkStream.listen((uri) {
      print("收到的fragment： ${uri.query.decodeUri}");

      print("收到的uri： ${uri.path}");
      if (initurl.toString() != uri.toString()) {
        linkJumpToPage(uri);
      }

      // Do something (navigation, ...)
    });

    // _coreInstance.login(userID: userID, userSig: userSig);

    // final videoItem =
    //     await SVGAParser.shared.decodeFromAssets("assets/svga/虚拟主播.svga");
    // this.animationController.videoItem = videoItem;
    // this
    //     .animationController
    //     .repeat() // Try to use .forward() .reverse()
    //     .whenComplete(() => this.animationController.videoItem = null);
    // dismissLoading();
    if (globalFirstRun) {
      Future.delayed(Duration(seconds: 1), () {
        Get.defaultDialog(
          confirmTextColor: Colors.white,
          title: "用户协议与隐私政策",
          content: Container(
            padding: EdgeInsets.all(16.w),
            height: 120.w,
            child: Text.rich(TextSpan(
                style: TextStyle(
                  color: aFF333333,
                  fontSize: 16.sp,
                ),
                children: [
                  TextSpan(
                    text: "尊敬的用户您好为了能为您服务，需要您确认同意",
                  ),
                  TextSpan(
                    text: "《用户协议》",
                    style: TextStyle(
                      color: aFFB77B2A,
                      fontSize: 16.sp,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        pushWidget(MySecurityFuwuxieyiPage());
                      },
                  ),
                  TextSpan(
                    text: "和",
                  ),
                  TextSpan(
                    text: "《隐私政策》",
                    style: TextStyle(
                      color: aFFB77B2A,
                      fontSize: 16.sp,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        pushWidget(MySecurityYinsibaohuPage());
                      },
                  )
                ])),
          ),
          textConfirm: "同意",
          textCancel: "不同意",
          onCancel: () {
            if (Platform.isAndroid) {
              SystemNavigator.pop();
            } else if (Platform.isIOS) {
              exit(0);
            }
          },
          onConfirm: () {
            initImAndPush();
            popWidget();
            Serialization.writeFirstRun();
          },
        );
      });
    } else {
      initImAndPush();
    }
  }

  getBalanceInfo() async {
    if (!(globalUserData?.isLogin ?? false)) {
      return;
    }
    var response = await NetWork.getWithTokenHttp(Api.balanceInfo);
    if (response["code"] == 1) {
      BalanceInfoResponse res = BalanceInfoResponse.fromMap(response);
      getXBalanceController.balanceInfo.value = res.data;
    }
  }

  @override
  Widget initView(BuildContext context) {
    // return Scaffold(body: SVGAImage(this.animationController));
    return WillPopScope(
        child: Obx(
          () => Scaffold(
            body: PageView(
              controller: getXHomePageController.pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: bodyPageList,
            ),
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              unselectedItemColor: aFFCDCDCD,
              selectedItemColor: aFFBB937A,
              selectedLabelStyle: TextStyle(color: aFFBB937A, fontSize: 12.sp),
              unselectedLabelStyle:
                  TextStyle(color: aFFCDCDCD, fontSize: 11.sp),
              selectedIconTheme: IconThemeData(
                // 图标颜色
                color: aFFBB937A,
                // 图标大小
                size: 26.w,
              ),
              // 未选中图标主题
              unselectedIconTheme: IconThemeData(
                color: aFFCDCDCD,
                size: 22.w,
              ),
              currentIndex: getXHomePageController.currentIndex.value,
              onTap: (int index) {
                print(index);
                if (index == 1 &&
                    !getXHomePageController.isShowOrgDetail.value &&
                    !(globalUserData?.isLogin ?? false)) {
                  showToast("您尚未登录无法查看名片");
                  return;
                }
                if (index == 2 && !(globalUserData?.isLogin ?? false)) {
                  showToast("您尚未登录无法查看商机");
                  return;
                }

                if (index == 3) {
                  timNewMessage.value = false;
                }
                if (globa_isShow &&
                    index == 3 &&
                    !(globalUserData?.isCard ?? false)) {
                  showToast("您尚未创建名片无法查看消息");
                  return;
                }
                if (globa_isShow &&
                    index == 3 &&
                    !(globalUserData?.isLogin ?? false)) {
                  showToast("您尚未登录无法查看消息");
                  return;
                }
                if (index == 4) {
                  // 重新取账户信息
                  getBalanceInfo();
                }
                if (getXHomePageController.isShowOrgDetail.value &&
                    index == 0) {
                  getXHomePageController.isShowOrgDetail.value = false;
                }

                if (getXHomePageController.isShowOrgDetail.value &&
                    index == 1) {
                  getXHomePageController.pageController
                      .jumpToPage(globa_isShow ? 5 : 4);
                } else {
                  getXHomePageController.pageController.jumpToPage(index);
                }
                if (getXHomePageController.currentIndex.value == index) {
                  getXHomePageController.currentIndex.refresh();
                } else {
                  getXHomePageController.currentIndex.value = index;
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: 1.w),
                    child: ImageIcon("sq.png".asstsImg),
                  ),
                  label: "首页",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: 1.w),
                    child: getXHomePageController.isShowOrgDetail.value
                        ? ImageIcon("org.png".asstsImg)
                        : ImageIcon("mp.png".asstsImg),
                  ),
                  label: getXHomePageController.isShowOrgDetail.value
                      ? "社群"
                      : "名片",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: 1.w),
                    child: ImageIcon("sj.png".asstsImg),
                  ),
                  label: "商机",
                ),
                if (globa_isShow)
                  BottomNavigationBarItem(
                    icon: Obx(
                      () => badges.Badge(
                        position:
                            badges.BadgePosition.topEnd(top: -6.w, end: -6.w),
                        showBadge: timNewMessage.value,
                        badgeContent: Text(
                          "",
                          style: TextStyle(color: Colors.white, fontSize: 8.w),
                        ),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 1.w),
                          child: ImageIcon("msg.png".asstsImg),
                        ),
                      ),
                    ),
                    label: "消息",
                  ),
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: 1.w),
                    child: ImageIcon("my.png".asstsImg),
                  ),
                  label: "我的",
                ),
              ],
            ),
          ),
        ),
        onWillPop: () async {
          if (returnConfirm) {
            return true;
          } else {
            returnConfirm = true;
            showToast("再次点击退出程序呦~");
            Timer(const Duration(seconds: 3), () {
              returnConfirm = false;
            });
            return false;
          }
        });
  }
}
