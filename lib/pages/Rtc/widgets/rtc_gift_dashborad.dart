import 'dart:async';

import 'package:alipay_kit/alipay_kit.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluwx/fluwx.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/RtcGift.dart';
import 'package:hsm/service/Pay.dart';

import 'rtc_base.dart';
import 'rtc_num_change.dart';

class RtcGiftDashboradView extends StatefulWidget {
  final String channelId;
  final ValueChanged<RtcMetaDataGift> onChanged;

  const RtcGiftDashboradView({
    Key? key,
    required this.channelId,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcGiftDashboradState();
}

class RtcGiftDashboradState extends State<RtcGiftDashboradView> {
  List<RtcGiftItem> giftList = [];
  RtcGiftItem selectItem = RtcGiftItem();
  int quantity = 1;
  int gold = 0;
  TextEditingController rechargeController = TextEditingController();
  Rx<String> rechargePayment = "wechat".obs;

  late final StreamSubscription<AlipayResp> _alipaySubs;
  late final StreamSubscription<BaseWeChatResponse> _weChatPaySubs;

  @override
  void initState() {
    super.initState();
    _alipaySubs =
        AlipayKitPlatform.instance.payResp().listen(PayService.alipayListen);
    _weChatPaySubs =
        weChatResponseEventHandler.listen(PayService.wechatpayListen);
    // 延迟请求,否则会有(重复提交)报错
    Future.delayed(const Duration(milliseconds: 500), () {
      _loadGift();
    });
  }

  @override
  void dispose() {
    super.dispose();
    _alipaySubs.cancel();
    _weChatPaySubs.cancel();
  }

  Future<void> _loadGift() async {
    final result = await NetWork.getWithTokenHttp(Api.rtcGiftList);
    RtcGiftListResponseEntity res = RtcGiftListResponseEntity.fromMap(result);
    // showToast("请求礼物,${res.msg}");
    if (res.code == 1) {
      setState(() {
        giftList = res.data!;
      });
    }
  }

  Future<void> _onGiftSend() async {
    var result = await NetWork.postWithTokenHttp(Api.rtcGiftSend, {
      "channelId": widget.channelId,
      "giftId": selectItem.id!,
      "quantity": quantity
    });

    if (result["code"] == 1) {
      if (result["data"] == "NoEnough") {
        showToast("金币不足,请充值");
        await _onRecharge();
        return;
      }
      var current =
          RtcMetaDataGift(username: globalUserData?.username, gift: selectItem);
      widget.onChanged(current);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  rechargeConfirm() async {
    int amt = int.parse(rechargeController.text) * 100;
    if (amt == 0) {
      return;
    }
    var response =
        await NetWork.postWithTokenHttp(Api.rechargeGold, {"amt": amt});
    if (response["code"] == 1) {
      Get.back();
      PayService.TradePay(rechargePayment.value, response["data"]!["no"]);
    }
  }

  _onRecharge() async {
    await Get.defaultDialog(
      title: "充值(1元=10金币)",
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: rechargeController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: "请输入充值金额",
              border: InputBorder.none,
            ),
            maxLines: 1, //or null
            style: TextStyle(
              fontSize: 14.sp,
            ),
            autocorrect: false,
            enableSuggestions: false,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              rechargePayment.value = "wechat";
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              child: Row(
                children: [
                  Image.asset("wechatPay.png".imgAssts, height: 20.w),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 4.w),
                      child: Text("微信支付",
                          style: TextStyle(color: aFF333333, fontSize: 15.sp)),
                    ),
                  ),
                  Container(
                    child: Obx(
                      () => Image.asset(
                        rechargePayment.value == "wechat"
                            ? "didselect.png".imgAssts
                            : "disselect.png".imgAssts,
                        width: 20.w,
                        height: 20.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 0.48.w,
            width: double.infinity,
            color: aFFF1F1F1,
          ),
          Button(
            debouncedOn: false,
            onPressed: () {
              rechargePayment.value = "alipay";
            },
            child: Container(
              padding: EdgeInsets.only(top: 18.w, bottom: 18.w),
              child: Row(
                children: [
                  Image.asset("alipay.png".imgAssts, width: 24.w, height: 20.w),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 4.w),
                      child: Text("支付宝支付",
                          style: TextStyle(color: aFF333333, fontSize: 15.sp)),
                    ),
                  ),
                  Container(
                    child: Obx(
                      () => Image.asset(
                        rechargePayment.value == "alipay"
                            ? "didselect.png".imgAssts
                            : "disselect.png".imgAssts,
                        width: 20.w,
                        height: 20.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      cancel: TextButton(
        child: const Text(
          '取消',
          style: TextStyle(color: Colors.black12),
        ),
        onPressed: () => Get.back(),
      ),
      confirm: TextButton(
        child: const Text(
          '确定',
        ),
        onPressed: rechargeConfirm,
      ),
    );
  }

  Widget _buildGiftItem(
      void Function(void Function()) setState, RtcGiftItem item) {
    return Container(
      padding: EdgeInsets.all(1.w),
      margin: EdgeInsets.all(1.w),
      decoration: selectItem.id == item.id
          ? BoxDecoration(
              border: Border.all(color: HexColor('#ff5e25'), width: 2),
              borderRadius: const BorderRadius.all(
                Radius.circular(5.0),
              ),
            )
          : const BoxDecoration(),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() {
                  selectItem = item;
                  gold = selectItem.gold! * quantity;
                });
              },
              child: CachedNetworkImage(
                width: 50.w,
                height: 50.w,
                imageUrl: "$imageURL${item.image}",
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CupertinoActivityIndicator(),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
          Text(
            item.name!,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 10.sp,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 4.0),
            child: Text(
              "金币: ${item.gold}",
              style: TextStyle(
                color: HexColor("#FFF8E5"),
                fontWeight: FontWeight.w500,
                fontSize: 8.sp,
              ),
            ),
          )
        ],
      ),
    );
  }

  _showGiftDashborad() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(builder:
            (BuildContext context, void Function(void Function()) setState) {
          return Container(
            height: 440.h,
            padding: EdgeInsets.only(top: 10.w, left: 10.w, right: 10.w),
            decoration: BoxDecoration(
              color: HexColor("#333333"),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(
              children: [
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.end,
                //   children: [
                //     InkWell(
                //       onTap: () => {Navigator.of(context).pop()},
                //       child: Container(
                //         height: 30.h,
                //         alignment: Alignment.center,
                //         child: const Icon(
                //           Icons.close,
                //           color: Colors.white,
                //         ),
                //       ),
                //     )
                //   ],
                // ),
                Container(
                  margin: EdgeInsets.only(bottom: 4.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "赠送礼物",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontSize: 16.sp,
                        ),
                      ),
                      InkWell(
                        onTap: () => {Navigator.of(context).pop()},
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4, //每行四列
                      childAspectRatio: 1, //显示区域宽高相等
                      mainAxisSpacing: 2.0,
                    ),
                    itemCount: giftList.length,
                    itemBuilder: (context, index) {
                      return _buildGiftItem(setState, giftList[index]);
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RtcNumChangeWidget(
                      num: 1,
                      onValueChanged: (int value) {
                        setState(() {
                          quantity = value;
                          gold = selectItem.gold! * quantity;
                        });
                      },
                    ),
                    Text(
                      "金币: $gold",
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                    ElevatedButton(
                      onPressed: _onGiftSend,
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                            HexColor("#BC947B")), //背景颜色
                        foregroundColor:
                            MaterialStateProperty.all(Colors.white),
                        textStyle: MaterialStateProperty.all(
                            TextStyle(fontSize: 12.sp)), //字体
                        shape: MaterialStateProperty.all(
                          BeveledRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ), // 四边形弧度
                      ),
                      child: const Text('赠送'),
                    ),
                  ],
                )
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _showGiftDashborad,
      child: Container(
        width: 35,
        height: 35,
        margin: const EdgeInsets.only(left: 4.0, right: 4.0),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.all(
            Radius.circular(20.0),
          ),
        ),
        child: const Icon(
          Icons.card_giftcard,
          color: Colors.white,
          size: 22.0,
        ),
      ),
    );
  }
}
