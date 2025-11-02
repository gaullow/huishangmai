import 'package:hsm/common/BaseState.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'custom_sticker_package.dart';

///下拉刷新头部设置
ClassicHeader refreshHeader(
    {Axis scrollDirection = Axis.vertical,
    double paddingTop = 0.0,
    double height = 60.0}) {
  return ClassicHeader(
    height: height,
    textStyle: TextStyle(color: aFF515362, fontSize: 12.sp),
    releaseText: '松开开始加载数据',
    refreshingText: '刷新数据中',
    completeText: '刷新完成',
    idleText: '下滑刷新',
  );
}

ClassicHeader refreshDyHeader(
    {Axis scrollDirection = Axis.vertical,
    double paddingTop = 0.0,
    double height = 60.0}) {
  return ClassicHeader(
    height: height,
    textStyle: TextStyle(color: aFF515362, fontSize: 12.sp),
    releaseText: '松开开始加载数据',
    refreshingText: '刷新数据中',
    completeText: '刷新完成',
    idleText: '下滑刷新',
    outerBuilder: (child) {
      return Container(
        padding: EdgeInsets.only(top: paddingTop),
        // color: Colors.red,
        child: child,
      );
    },
  );
}

///下拉刷新底部设置
ClassicFooter refreshFooter(
    {Axis scrollDirection = Axis.vertical, String? noDataText}) {
  return ClassicFooter(
    loadStyle: LoadStyle.ShowAlways,
    textStyle: TextStyle(color: aFF515362, fontSize: 12.sp),
    loadingText: '刷新数据中',
    noDataText: "-没有更多啦-".fixAutoLines(),
    idleText: '上滑刷新',
    canLoadingText: "松开开始加载数据",
    completeDuration: const Duration(milliseconds: 500),
  );
}

ClassicFooter refreshNoDataTextFooter(
    {Axis scrollDirection = Axis.vertical, String? noDataText}) {
  return ClassicFooter(
    loadStyle: LoadStyle.ShowWhenLoading,
    textStyle: TextStyle(color: aFF515362, fontSize: 12.sp),
    loadingText: '刷新数据中',
    noDataText: "",
    idleText: '上滑刷新',
    canLoadingText: "松开开始加载数据",
    completeDuration: const Duration(milliseconds: 500),
  );
}

Future<dynamic> showConfirmDialog(
    {BuildContext? context,
    String? title,
    Widget? content,
    required Widget leftBtn,
    required Widget rightBtn,
    double? width,
    required Function leftBtnCallback,
    required Function rightBtnCallback,
    Color backgroundColor = aFF1A1C24,
    TextAlign textAlign = TextAlign.start,
    TextStyle? titleStyle}) async {
  context ??= Get.context;
  var fi = await showDialog(
      context: context!,
      builder: (context) {
        return AlertDialog(
          title: title != null
              ? Text(
                  title,
                  style: titleStyle,
                  textAlign: textAlign,
                )
              : null,
          elevation: 0,
          backgroundColor: backgroundColor,
          content: content,
          contentPadding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
          actionsPadding: const EdgeInsets.all(0),
          buttonPadding: const EdgeInsets.all(0),
          insetPadding: const EdgeInsets.all(0),
          actions: <Widget>[
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8 / 2,
                  height: 60,
                  child: Center(
                    child: TextButton(
                      child: leftBtn,
                      onPressed: () {
                        leftBtnCallback();
                      },
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: a12FFFFFF,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8 / 2,
                  height: 60,
                  child: Center(
                    child: TextButton(
                      child: rightBtn,
                      onPressed: () {
                        rightBtnCallback();
                      },
                    ),
                  ),
                ),
              ],
            )
          ],
        );
      });
  return fi;
}

Widget renderCustomStickerPanel({
  sendTextMessage,
  sendFaceMessage,
  deleteText,
  addCustomEmojiText,
  addText,
  List<CustomEmojiFaceData> defaultCustomEmojiStickerList = const [],
  double? width,
  double? height,
}) {
  final theme = Get.context?.theme;
  final customStickerPackageList =
      Provider.of<CustomStickerPackageData>(Get.context!)
          .customStickerPackageList;

  final defaultEmojiList =
      defaultCustomEmojiStickerList.map((customEmojiPackage) {
    return CustomStickerPackage(
        name: customEmojiPackage.name,
        baseUrl: "assets/custom_face_resource/${customEmojiPackage.name}",
        isEmoji: customEmojiPackage.isEmoji,
        isDefaultEmoji: true,
        stickerList: customEmojiPackage.list
            .asMap()
            .keys
            .map((idx) =>
                CustomSticker(index: idx, name: customEmojiPackage.list[idx]))
            .toList(),
        menuItem: CustomSticker(
          index: 0,
          name: customEmojiPackage.icon,
        ));
  }).toList();

  return StickerPanel(
      height: height,
      sendTextMsg: sendTextMessage,
      sendFaceMsg: (index, data) =>
          sendFaceMessage(index + 1, (data.split("/")[3]).split("@")[0]),
      deleteText: deleteText,
      addText: addText,
      addCustomEmojiText: addCustomEmojiText,
      customStickerPackageList: [
        ...defaultEmojiList,
        ...customStickerPackageList
      ],
      backgroundColor: Colors.white,
      lightPrimaryColor: createMaterialColor(aFFCDB4A0));
}
