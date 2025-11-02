import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';

class ImageUpload {
  static ImageUpload get instance => _;
  static final ImageUpload _ = ImageUpload._internal();
  factory ImageUpload() {
    return _;
  }
  ImageUpload._internal();

  Storage storage = Storage();
  StorageStatus? statusValue;
  PutController? putController;
  var progressValue = 0.0.obs;

  void onStatus(StorageStatus status) {
    // printToConsole('状态变化: 当前任务状态：${status.toString()}');
    statusValue = status;
  }

  void onProgress(double percent) {
    progressValue.value = percent;

    // printToConsole('任务进度变化：进度：${percent.toStringAsFixed(4)}');
  }

  void onSendProgress(double percent) {
    // setState(() => progressValue = percent);

    // printToConsole('实际发送变化：进度：${percent.toStringAsFixed(4)}');
  }

  void printToConsole(String? message) {
    if (message == null || message == '') {
      return;
    }

    showToast(message);

    if (kDebugMode) {
      print(message);
    }
  }

  Future<String?> fetchToken() async {
    var now = DateTime.now().millisecondsSinceEpoch;
    Map<String, dynamic>? qiniuToken = Serialization.readQiniuToken();
    if (qiniuToken == null || now > qiniuToken['expire']) {
      var response = await NetWork.getWithTokenHttp(Api.qiniuToken);
      if (response["code"] == 1) {
        qiniuToken = {
          'token': response["data"],
          'expire': DateTime.now().millisecondsSinceEpoch + 3600 * 1000 * 9
        };
        Serialization.writeQiniuToken(qiniuToken);
        return qiniuToken['token'];
      }
      return null;
    } else {
      return qiniuToken['token'];
    }
  }

  Future<PutResponse?> uploadFile(File file, [String directory = "img"]) async {
    String? token = await fetchToken();
    if (token == null) {
      showToast("七牛云Token获取失败");
      return null;
    }
    var now = DateTime.now();
    String imageName = "${file.path.md5}.${file.path.split(".").last}";
    //  await fileMD5(file);
    String key =
        "$directory/${now.year}${now.month.toString().padLeft(2, "0")}${now.day.toString().padLeft(2, "0")}/$imageName";

    PutOptions putOptions = PutOptions(
      key: key,
      controller: putController,
    );

    // printToConsole('创建 PutController');
    putController = PutController();

    // printToConsole('添加实际发送进度订阅');
    putController!.addSendProgressListener(onSendProgress);

    // printToConsole('添加任务进度订阅');
    putController!.addProgressListener(onProgress);

    // printToConsole('添加状态订阅');
    putController!.addStatusListener(onStatus);
    try {
      showToastWidget(Container(
        width: 120.w,
        height: 120.w,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(color: aFF333333.withOpacity(0.6)),
        child: Obx(
          () => Column(
            children: <Widget>[
              CircularProgressIndicator(
                color: aFFBB937A,
                value: progressValue.value,
              ),
              Container(
                margin: EdgeInsets.only(top: 8.w),
                child: Text(
                  "上传中\n${(progressValue.value * 100).toStringAsFixed(3)}%",
                  textAlign: TextAlign.center,
                ),
              )
            ],
          ),
        ),
      ));
      PutResponse response = await storage.putFile(
        file,
        token,
        options: putOptions,
      );

      dismissAllToast();
      return response;
    } on StorageError catch (error) {
      switch (error.type) {
        case StorageErrorType.CONNECT_TIMEOUT:
          printToConsole('发生错误: 连接超时');
          break;
        case StorageErrorType.SEND_TIMEOUT:
          printToConsole('发生错误: 发送数据超时');
          break;
        case StorageErrorType.RECEIVE_TIMEOUT:
          printToConsole('发生错误: 响应数据超时');
          break;
        case StorageErrorType.RESPONSE:
          printToConsole('发生错误: ${error.message}');
          break;
        case StorageErrorType.CANCEL:
          printToConsole('发生错误: 请求取消');
          break;
        case StorageErrorType.UNKNOWN:
          printToConsole('发生错误: 未知错误');
          break;
        case StorageErrorType.NO_AVAILABLE_HOST:
          printToConsole('发生错误: 无可用 Host');
          break;
        case StorageErrorType.IN_PROGRESS:
          printToConsole('发生错误: 已在队列中');
          break;
      }
    }
    return null;
  }
}
