import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/AppVersionResponse.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';
import 'package:tencent_cloud_chat_uikit/ui/utils/platform.dart';
import 'package:url_launcher/url_launcher.dart';
// ignore: depend_on_referenced_packages
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';

import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import 'CommonWidget.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'ImageBrowser.dart';

int imageMaxLength = 9;
int maxCompressLength = 10 * 1024 * 1024;
DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

Future<bool> getPhotosPermission(
    {Permission type = Permission.photos, String title = '相册'}) async {
  var status = await type.status;
  print('开启状态=>$status');
  if (status.isDenied || status.isPermanentlyDenied) {
    Map<Permission, PermissionStatus> statuses = await [
      type,
    ].request();

    if (Platform.isIOS && title != '定位' && !statuses[type]!.isGranted) {
      await showConfirmDialog(
          context: Get.context,
          content: Container(
            // color: FXColor.a1e,
            width: double.infinity,
            height: 62,
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              children: [
                Text('未开启$title权限',
                    style: TextStyle(
                        color: aE6FFFFFF,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          leftBtn: Text('取消',
              style: TextStyle(
                  color: aFF515362,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500)),
          rightBtn: Text('去设置',
              style: TextStyle(
                  color: aFFBB937A,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500)),
          leftBtnCallback: () {
            Get.back();
          },
          rightBtnCallback: () async {
            bool fi = await openAppSettings();
            Get.back();
          });
      var status = await type.status;
      return status.isGranted;
//      return fi == null ? false:fi;
    }
    return statuses[type]!.isGranted;
  } else {
    Map<Permission, PermissionStatus> statuses = await [
      type,
    ].request();
    return statuses[type]!.isGranted;
  }

  //万般无奈的终极方案
  // final PermissionState ps = await PhotoManager.requestPermissionExtend();
  // if (ps != PermissionState.authorized && ps != PermissionState.limited) {
  //   return false;
  // }
  // return true;
}

Future<List<String>?>? getPicture(Permission type, int maxAssets) async {
  final bool isAndroid = PlatformUtils().isAndroid;
  if (isAndroid && type == Permission.photos) {
    var androidInfo = await deviceInfo.androidInfo;

    if (androidInfo.version.sdkInt < 33) {
      type = Permission.storage;
    }
  }
  if (await getPhotosPermission(
      type: type, title: type == Permission.camera ? '相机' : '相册')) {
    final dir = await path_provider.getTemporaryDirectory();
    final targetPath = dir.absolute.path;
    if (type == Permission.camera) {
      final AssetEntity? entity = await CameraPicker.pickFromCamera(
        Get.context!,
        pickerConfig: const CameraPickerConfig(
          enableRecording: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        ),
      );
      File? entityFile = await entity?.file;
      String tempPath = (await getTemporaryDirectory()).path;

      if (entityFile != null) {
        String path = entityFile.path;
        String name = entity!.id;

        int fileLength = await entityFile.length();
        if (fileLength > maxCompressLength) {
          try {
            final result = await FlutterImageCompress.compressAndGetFile(
              path,
              "$targetPath/Temp_$name",
              minWidth: 1080,
              minHeight: 1080,
              quality: 80,
            );
            path = result!.path;
          } catch (e) {}
        }
        return [path];
      }
    } else {
      Map selectImage = {};
      final FilterOptionGroup filterOption = FilterOptionGroup(
        imageOption: const FilterOption(
          sizeConstraint: SizeConstraint(
            minWidth: 100,
            minHeight: 100,
            ignoreSize: false,
          ),
        ),
      );

      final List<AssetEntity>? assets = await AssetPicker.pickAssets(
        Get.context!,
        pickerConfig: AssetPickerConfig(
            filterOptions: isAndroid ? filterOption : null,
            requestType: RequestType.image,
            themeColor: const Color(0xFFBB937A),
            maxAssets: maxAssets,
            selectPredicate: (buildContext, assetEntity, cancelSelect) async {
              if (!cancelSelect) {
                assetEntity.file.then((assetFile) async {
                  String path = assetFile!.path;
                  List pathArray = path.split('.');
                  String imgType = pathArray.last;
                  if (!imgType.contains(RegExp(r"(GIF|gif)$"))) {
                    CompressFormat format = CompressFormat.jpeg;
                    if (imgType.contains(RegExp(r"(PNG|png)$"))) {
                      format = CompressFormat.png;
                    }

                    try {
                      final result =
                          await FlutterImageCompress.compressAndGetFile(
                        path,
                        "$targetPath/temp_${assetEntity.title}.$imgType",
                        minWidth: 1080,
                        minHeight: 1080,
                        quality: 80,
                        format: format,
                        numberOfRetries: 1,
                      );
                      path = result!.path;
                    } catch (e) {}
                  }
                  selectImage[assetEntity.title] = path;
                });
              } else {
                selectImage.remove(assetEntity.title);
              }
              return true;
            }),
      );
      List<String> imagePaths = [];
      if (assets == null) {
        return imagePaths;
      }

      for (int i = 0; i < assets.length; i++) {
        AssetEntity assetEntity = assets[i];
        String? path = selectImage[assetEntity.title];
        if (path != null) {
          imagePaths.add(path);
        } else {
          File? assetFile = await assets[i].file;
          int fileLength = await assetFile!.length();
          path = assetFile.path;
          if (fileLength > maxCompressLength) {
            List pathArray = path.split('.');
            String imgType = pathArray.last;
            if (!imgType.contains(RegExp(r"(GIF|gif)$"))) {
              CompressFormat format = CompressFormat.jpeg;
              if (imgType.contains(RegExp(r"(PNG|png)$"))) {
                format = CompressFormat.png;
              }

              try {
                final result = await FlutterImageCompress.compressAndGetFile(
                    path, "$targetPath/temp_${assetEntity.title}.$imgType",
                    minWidth: 1080,
                    minHeight: 1080,
                    quality: 80,
                    format: format,
                    numberOfRetries: 1);
                path = result!.path;
              } catch (e) {}
            }
          }
          imagePaths.add(path!);
        }
      }

      return imagePaths;
    }
  } else {
    showToast("您未开启${type == Permission.photos ? '相册' : '相机'}权限,无法使用插入图片");
    return null;
  }
  return null;
}

Future<Map?> getVideo(Permission type, int i,
    {int maximumRecordingDuration = 180}) async {
  final bool isAndroid = PlatformUtils().isAndroid;
  if (isAndroid && type == Permission.photos) {
    var androidInfo = await deviceInfo.androidInfo;

    if (androidInfo.version.sdkInt < 33) {
      type = Permission.storage;
    }
  }

  if (await getPhotosPermission(
      type: type, title: type == Permission.camera ? '相机' : '相册')) {
    if (type == Permission.photos || type == Permission.storage) {
      final List<AssetEntity>? assets = await AssetPicker.pickAssets(
        Get.context!,
        pickerConfig: AssetPickerConfig(
            requestType: RequestType.video,
            themeColor: const Color(0xFFBB937A),
            maxAssets: 1,
            filterOptions: FilterOptionGroup(
                containsLivePhotos: false,
                videoOption: FilterOption(
                    durationConstraint: DurationConstraint(
                        max: Duration(seconds: maximumRecordingDuration))))),
      );
      if (assets == null) {
        return null;
      }
      File? entityFile = await assets.first.file;
      String tempPath = (await getTemporaryDirectory()).path;
      Uint8List? thumbData;
      try {
        thumbData = await assets.first
            .thumbnailDataWithSize(const ThumbnailSize(500, 500), quality: 80);
      } catch (e) {
        thumbData = await assets.first.thumbnailData;
      }

      File thumbDataFile = File(
          "$tempPath/thumbData${DateTime.now().millisecondsSinceEpoch}.jpg");
      await thumbDataFile.writeAsBytes(thumbData!);

      return {
        "videoFilePath": entityFile?.path,
        "duration": assets.first.duration,
        "snapshotPath": thumbDataFile.path,
      };
    } else {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();
      if (!statuses[Permission.camera]!.isGranted) {
        showToast("您未开启相机权限,无法使用插入视频");
        return null;
      }

      final AssetEntity? entity = await CameraPicker.pickFromCamera(
        Get.context!,
        pickerConfig: CameraPickerConfig(
            enableRecording: true,
            onlyEnableRecording: true,
            maximumRecordingDuration:
                Duration(seconds: maximumRecordingDuration),
            resolutionPreset: ResolutionPreset.medium,
            enableAudio: true),
      );
      File? entityFile = await entity?.file;
      String tempPath = (await getTemporaryDirectory()).path;
      var thumbData = await entity
          ?.thumbnailDataWithSize(const ThumbnailSize(300, 300), quality: 80);

      File thumbDataFile = File(
          "$tempPath/thumbData${DateTime.now().millisecondsSinceEpoch}.jpg");
      await thumbDataFile.writeAsBytes(thumbData as List<int>);

      return {
        "videoFilePath": entityFile?.path,
        "duration": entity?.duration,
        "snapshotPath": thumbDataFile.path,
      };
    }
  } else {
    showToast("您未开启${type == Permission.photos ? '相册' : '相机'}权限,无法使用插入视频");
    return null;
  }
}

Future<void> getCameraPermission() async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    Map<Permission, PermissionStatus> mapStatus =
        await [Permission.microphone, Permission.camera].request();

    mapStatus.forEach((k, status) {
      if (status.isPermanentlyDenied) {
        showToast("请添加相机和麦克风权限");
        Future.delayed(const Duration(seconds: 2), () {
          openAppSettings();
        });
      }
    });
  }
}

TIMUIKitChatConfig chatConfig = TIMUIKitChatConfig(
  notificationIOSSound: "kIOSOfflinePushDefaultSound",
  faceURIPrefix: (String path) {
    if (path.contains("assets/custom_face_resource/")) {
      return "";
    }
    int? dirNumber;
    if (path.contains("yz")) {
      dirNumber = 4350;
    }
    if (path.contains("ys")) {
      dirNumber = 4351;
    }
    if (path.contains("gcs")) {
      dirNumber = 4352;
    }
    if (dirNumber != null) {
      return "assets/custom_face_resource/$dirNumber/";
    } else {
      return "";
    }
  },
  faceURISuffix: (String path) {
    return "@2x.png";
  },
);

bool globa_isShow = true;
bool globa_isNeedUpdate = false;
getAppVersion() async {
  try {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    var response = await NetWork.getHttp(
        Api.appVersion, {"platform": Platform.isIOS ? "IOS" : "ANDROID"});
    String packageVersion = packageInfo.version;
    if (response["code"] == 1) {
      AppVersionResponse res = AppVersionResponse.fromMap(response);
      var lastVersion = res.data.lastVersion;
      var minVersion = res.data.minVersion;
      List<int> packageVersionList =
          packageVersion.split(".").map((e) => int.parse(e)).toList();
      List<int> lastVersionList =
          lastVersion.split(".").map((e) => int.parse(e)).toList();

      List<int> minVersionVersionList =
          minVersion.split(".").map((e) => int.parse(e)).toList();

      for (var i = 0; i < packageVersionList.length; i++) {
        if (packageVersionList[i] > lastVersionList[i]) {
          globa_isShow = false;
          break;
        }
      }

      for (var i = 0; i < packageVersionList.length; i++) {
        if (packageVersionList[i] < minVersionVersionList[i]) {
          globa_isNeedUpdate = true;
          break;
        }
      }
    }
  } catch (e) {}

  return true;
}

Future<void> launchURL(String url) async {
  try {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(content: Text(TIM_t("无法打开URL"))), // Cannot launch the url
    );
  }
}

Future<void> previewPhoto(BuildContext context,
    {required List<String> data,
    required int index,
    bool isNetImage = true}) async {
  Navigator.push(context, PageRouteBuilder(pageBuilder: (BuildContext context,
      Animation animation, Animation secondaryAnimation) {
    return GalleryPhotoViewWrapper(
      isNetImage: isNetImage,
      galleryItems: data,
      backgroundDecoration: const BoxDecoration(
        color: Colors.black,
      ),
      initialIndex: index,
      scrollDirection: Axis.horizontal,
    );
  }));
}
