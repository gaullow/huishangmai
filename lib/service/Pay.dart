import 'dart:async';

import 'package:alipay_kit/alipay_kit.dart';
import 'package:fluwx/fluwx.dart';
import 'package:get/get.dart';
import 'package:oktoast/oktoast.dart';
import 'NetWork.dart';

class PayService extends GetxService {
  PayService._internal();
  static final PayService _instance = PayService._internal();
  factory PayService() {
    return _instance;
  }

  static Future<void> init() async {
    await registerWxApi(
        appId: "wx431806ad430f178f",
        universalLink: 'https://www.huishangmai.cn');
  }

  // 交易支付
  static Future<void> TradePay(String payment, String no) async {
    if (payment == "alipay") {
      var response =
          await NetWork.postWithTokenHttp(Api.tradeAlipayApp, {"no": no});
      if (response["code"] == 1) {
        AlipayKitPlatform.instance.pay(
          orderInfo: response["data"]["payURL"],
        );
      }
    } else if (payment == "wechat") {
      var response =
          await NetWork.postWithTokenHttp(Api.tradePayApp, {"no": no});
      if (response["code"] == 1) {
        Map payData = response["data"];
        payWithWeChat(
            appId: payData["appId"],
            partnerId: payData["partnerid"],
            prepayId: payData["prepayid"],
            packageValue: payData["package"],
            nonceStr: payData["nonceStr"],
            timeStamp: payData["timeStamp"],
            signType: payData["signType"],
            sign: payData["paySign"]);
      }
    }
  }

  static alipayListen(AlipayResp resp) {
    if (resp.resultStatus == 9000) {
      showToast('支付成功');
      Get.back();
    } else if (resp.resultStatus == 8000) {
      showToast('正在处理中');
    } else if (resp.resultStatus == 4000) {
      showToast('支付失败：${resp.result}');
    } else if (resp.resultStatus == 5000) {
      showToast('重复请求');
    } else if (resp.resultStatus == 6001) {
      showToast('取消支付');
    } else if (resp.resultStatus == 6002) {
      showToast('网络连接出错');
    }
  }

  static wechatpayListen(event) async {
    // 支付成功
    if (event.errCode == 0) {
      showToast('支付成功');
      Get.back();
    } else if (event.errCode == -2) {
      showToast('取消支付');
    } else {
      showToast('支付失败：${event.errStr}');
    }
  }
}
