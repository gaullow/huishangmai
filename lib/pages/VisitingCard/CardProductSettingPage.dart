import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/CreatCardProductModel.dart';

import 'CreatCardProductPage.dart';

class CardProductSettingPage extends StatefulWidget {
  final String cardId;
  const CardProductSettingPage({Key? key, required this.cardId})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  CardProductSettingPageState createState() {
    CardProductSettingPageState state = CardProductSettingPageState();
    // state.isShowLoading = false;
    return state;
  }
}

class CardProductSettingPageState extends BaseState<CardProductSettingPage> {
  List<CreatCardProductModel> creatCardProductList = [];

  getCardProduct() async {
    creatCardProductList.clear();
    var response = await NetWork.getWithTokenHttp(
        Api.cardProductList, {"cardId": widget.cardId});
    if (response["code"] == 1) {
      CreatCardProductResponse res = CreatCardProductResponse.fromMap(response);
      creatCardProductList.addAll(res.data);
    }
    dismissLoading();
  }

  @override
  void initData() {
    getCardProduct();
  }

  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0.5.w,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                popWidget();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        title: Text(
          "商城设置",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
                left: 12.w, right: 12.w, top: 12.w, bottom: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "商品管理",
                    style: TextStyle(fontSize: 16.sp, color: aFFBB937A),
                  ),
                ),
                Button(
                  onPressed: () {
                    pushWidget(CreatCardProductPage()).then((value) {
                      getCardProduct();
                    });
                  },
                  borderRadius: BorderRadius.all(Radius.circular(4.w)),
                  gradient: const LinearGradient(
                    //渐变位置
                    begin: Alignment.topRight, //右上
                    end: Alignment.bottomLeft, //左下
                    stops: [0.0, 1.0], //[渐变起始点, 渐变结束点]
                    //渐变颜色[始点颜色, 结束颜色]
                    colors: [aFFCDB4A0, aFFBB937A],
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.only(
                        left: 12.w, right: 12.w, top: 4.w, bottom: 4.w),
                    // width: 38.w,
                    // height: 14.w,
                    child: Text(
                      "新增商品",
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.w),
              child: GridView.builder(
                  itemCount: creatCardProductList.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8.w,
                    crossAxisSpacing: 8.w,
                    childAspectRatio: 1 / 1.56,
                  ),
                  itemBuilder: itemBuilder),
            ),
          )
        ],
      ),
    );
  }

  Widget? itemBuilder(BuildContext context, int index) {
    CreatCardProductModel model = creatCardProductList[index];
    return Container(
      color: aFF8F8F8F,
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CachedNetworkImage(
                      imageUrl: model.image!.imgURL,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(top: 4.w),
                  child: Text(
                    model.name!,
                    maxLines: 1,
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 16.sp,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  height: 30.w,
                  child: Text(
                    model.style!,
                    maxLines: 2,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12.sp,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(top: 4.w),
                  child: Text(
                    "现价: " + model.retailPrice!.toStringAsFixed(2),
                    style: TextStyle(
                        color: Colors.red,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(top: 4.w),
                  child: Text(
                    "原价: " + model.originalPrice!.toStringAsFixed(2),
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 9.sp,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Colors.grey,
                    ),
                  ),
                )
              ],
            ),
          ),
          Positioned(
              top: 0,
              left: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    color: Colors.black.withOpacity(0.6),
                    child: IconButton(
                      icon: Icon(Icons.settings),
                      iconSize: 24.w,
                      onPressed: () {
                        pushWidget(CreatCardProductPage(
                          cardProductModel: model,
                        )).then((v) {
                          setState(() {});
                        });
                      },
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 12.w),
                    width: 44.w,
                    height: 44.w,
                    color: Colors.black.withOpacity(0.6),
                    child: IconButton(
                      icon: Icon(Icons.delete_rounded),
                      iconSize: 24.w,
                      onPressed: () {
                        Get.defaultDialog(
                          confirmTextColor: Colors.white,
                          title: "提示",
                          middleText: "确定删除该商品吗?",
                          textConfirm: "确定",
                          textCancel: "取消",
                          onConfirm: () async {
                            Get.back();
                            var response = await NetWork.deleteWithTokenHttp(
                              Api.cardProductDelete + "/${model.id}",
                            );
                            if (response["code"] == 1) {
                              creatCardProductList.remove(model);
                              setState(() {});
                            }
                            // deleteAd(creatAdModel);
                          },
                        );
                      },
                      color: Colors.white,
                    ),
                  )
                ],
              ))
        ],
      ),
    );
  }
}
