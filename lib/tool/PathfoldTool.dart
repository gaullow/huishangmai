import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// 本地存储
class PathFoldUtil {
  static final PathFoldUtil _instance = PathFoldUtil._internal();
  factory PathFoldUtil() => _instance;

  PathFoldUtil._internal(); // 工厂函数单例

  late final Directory tempFold;
  late final Directory appFold;

  Future<void> init() async {
    tempFold = await getTemporaryDirectory();

    if (Platform.isAndroid) {
      // List<Directory>? extDir = await getExternalStorageDirectories();
      // appFold = extDir![0];
      appFold = (await getExternalStorageDirectory())!;
    } else {
      // 安卓用户看不到数据
      appFold = await getApplicationDocumentsDirectory();
    }
  }

  String getTempFold() {
    return tempFold.path;
  }

  String getAppFold() {
    Directory directory = Directory(appFold.path);
    if (!directory.existsSync()) {
      directory.createSync();
    }

    return appFold.path;
  }
}
