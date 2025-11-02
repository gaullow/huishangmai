import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class GetXHomePageController extends GetxController {
  var currentIndex = 0.obs;
  var isShowOrgDetail = false.obs;
  PageController pageController = PageController(initialPage: 0);

  String? orgId;
  String? code;
}

class GetXImMsgController extends GetxController {
  var systemMsgNew = false.obs;
  var orgMsgNew = false.obs;
  var productMsgNew = false.obs;

  var systemMsg = "".obs;
  var orgMsg = "".obs;
  var productMsg = "".obs;
}

class GetXMyResourcesController extends GetxController {
  Rx<String> search = "".obs;
}

class GetXMyNetWorkController extends GetxController {
  Rx<String> search = "".obs;
}
