import 'package:hsm/model/LoginResponse.dart';
import 'package:hsm/tool/SerializationTool.dart';

bool noNetWork = false;
bool isGuestLogin = false;
bool isWebLocalDebug = false;
int equityTypeIndex = 1;
int errorNum = 0;
int colorTypeIndex = 0;
String apkFlavor = '';
String appVersion = '';
double globalVolumn = 0;

///主题颜色
int colorType = 0;

///图片路径
const String imgPath = "assets/images/";

///json路径
const String jsonPath = "assets/json/";

///图片域名
const String imageURL = "https://img.huishangmai.cn/";

/// 登录用户对象
UserData? globalUserData = Serialization.readUser();
bool globalFirstRun = Serialization.readFirstRun();

/// 声网appId
const rtcAppId = '03131af38dd14aa286566c6ec47311a4';
