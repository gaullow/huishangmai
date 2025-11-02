import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/RtcProduct.dart';
import 'package:url_launcher/url_launcher.dart';

class RtcShopDashboradView extends StatefulWidget {
  final String channelId;
  final ClientRoleType? role;
  final ValueChanged<String?> onChanged;

  const RtcShopDashboradView({
    Key? key,
    required this.channelId,
    this.role,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcShopDashboradState();
}

class RtcShopDashboradState extends State<RtcShopDashboradView> {
  List<RtcProductItem> productList = [];
  String selectId = "";

  @override
  void initState() {
    super.initState();

    _loadShop();
  }

  Future<void> _loadShop() async {
    final result = await NetWork.getWithTokenHttp(
        Api.rtcProductList, {"channelId": widget.channelId});

    RtcProductListResponseEntity res =
        RtcProductListResponseEntity.fromMap(result);
    if (res.code == 1) {
      setState(() {
        productList = res.data!;
        if (widget.role == ClientRoleType.clientRoleBroadcaster) {
          selectId = productList[0].id!;
        }
      });
    }
  }

  Widget _buildShopItem(
      void Function(void Function()) setState, RtcProductItem item) {
    return Container(
      height: 80.w,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      child: InkWell(
        onTap: () async {
          if (widget.role == ClientRoleType.clientRoleBroadcaster) {
            widget.onChanged(item.id);
            setState(() {
              selectId = item.id!;
            });
          } else {
            var url = item.taobao?.replaceAll("https://", "taobao://");
            if (await canLaunchUrl(Uri.parse(url!))) {
              await launchUrl(Uri.parse(url));
            } else {
              throw 'Could not launch $url';
            }
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(5.0),
              ),
              child: Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                    // border: Border.all(color: HexColor('#ff5e25'), width: 1),
                    // borderRadius: BorderRadius.only(
                    //   topRight: Radius.circular(10.0),
                    //   bottomRight: Radius.circular(10.0),
                    // ),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.grey.withOpacity(0.15),
                    //     blurRadius: 8,
                    //     spreadRadius: 6,
                    //     offset: const Offset(0, 0),
                    //   ),
                    // ],
                    ),
                child: Stack(
                  children: [
                    SizedBox.expand(
                      child: CachedNetworkImage(
                        width: 80.w,
                        height: 80.w,
                        imageUrl: "$imageURL${item.image}",
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: CupertinoActivityIndicator(),
                        ),
                        // errorWidget: (context, url, error) =>
                        //     const Icon(Icons.error),
                      ),
                    ),
                    Visibility(
                      visible:
                          widget.role == ClientRoleType.clientRoleBroadcaster &&
                              selectId == item.id,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 80.w,
                          height: 20.h,
                          color: Colors.black26,
                          child: Center(
                            child: Text(
                              "当前商品",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.name ?? "",
                        softWrap: true,
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "¥${(item.retailPrice! / 100).toStringAsFixed(2)}",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: HexColor('#ff5e25'),
                            fontSize: 12.sp,
                            height: 1.5,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10.0, vertical: 5.0),
                          decoration: BoxDecoration(
                            color: HexColor('#ff5e25'),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10.0),
                            ),
                          ),
                          child: Text(
                            "去看看",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  _showShopDashborad() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(builder:
            (BuildContext context, void Function(void Function()) setState) {
          return Container(
            height: 400.h,
            padding: EdgeInsets.only(top: 10.w, left: 10.w, right: 10.w),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "主播推荐商品",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontSize: 16.sp,
                        ),
                      ),
                      InkWell(
                        onTap: () => {Navigator.of(context).pop()},
                        child: Icon(
                          Icons.close,
                          color: Colors.black54,
                          size: 16.sp,
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: productList.length,
                    itemBuilder: (context, index) {
                      return _buildShopItem(setState, productList[index]);
                    },
                  ),
                ),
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
      onTap: _showShopDashborad,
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
          Icons.local_mall,
          color: Colors.white,
          size: 22.0,
        ),
      ),
    );
  }
}
