import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/RtcProduct.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';
import 'package:hsm/tool/ImageUpload.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

class MyRtcProduct extends StatefulWidget {
  const MyRtcProduct({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<MyRtcProduct> {
  List<RtcProductItem> productList = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();

    _loadShop();
  }

  void _loadShop() async {
    final result = await NetWork.getWithTokenHttp(Api.rtcProductList);
    RtcProductListResponseEntity res =
        RtcProductListResponseEntity.fromMap(result);

    if (res.code == 1) {
      setState(() {
        productList = res.data!;
      });
    }
  }

  _onEdit(RtcProductItem item) {
    var index = productList.indexOf(item);
    item.isEdit = true;
    setState(() {
      productList[index] = item;
    });
  }

  Future<void> _onSave(RtcProductItem item) async {
    if (loading) return;
    loading = true;
    if (item.id != "") {
      final result =
          await NetWork.putWithTokenHttp(Api.rtcProductUpdate, item.toMap());

      if (result["code"] == 1) {
        showToast("保存成功");
        _loadShop();
      } else {
        showToast(result["msg"]);
      }
    } else {
      final result =
          await NetWork.postWithTokenHttp(Api.rtcProductCreate, item.toMap());

      if (result["code"] == 1) {
        showToast("更新成功");
        _loadShop();
      } else {
        showToast(result["msg"]);
      }
    }
    loading = false;
  }

  Future<void> _onDelete(String id) async {
    if (loading) return;
    loading = true;
    final result =
        await NetWork.deleteWithTokenHttp("${Api.rtcProductDelete}/$id");

    if (result["code"] == 1) {
      showToast("更新成功");
      _loadShop();
    } else {
      showToast(result["msg"]);
    }
    loading = false;
  }

  _onAdd() {
    if (productList.where((e) => e.isEdit == true).isNotEmpty) {
      showToast("请先保存商品");
      return;
    }

    setState(() {
      productList.add(RtcProductItem(
          id: '',
          name: '',
          image: '',
          retailPrice: 100,
          taobao: '',
          isEdit: true));
    });
  }

  Future<void> _handleDelete(RtcProductItem item) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("提示"),
          content: const Text("确定删除商品吗?"),
          actions: <Widget>[
            TextButton(
              child: const Text("取消"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("确定"),
              onPressed: () {
                Navigator.of(context).pop(true);
                _onDelete(item.id!);
              },
            ),
          ],
        );
      },
    );
  }

  getImageFile(void Function(PutResponse? response) fn) {
    Get.bottomSheet(
        Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.panorama),
                title: const Text('相册'),
                onTap: () async {
                  Get.back();
                  List<String>? photosPaths =
                      await getPicture(Permission.photos, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('相机'),
                onTap: () async {
                  Get.back();

                  List<String>? photosPaths =
                      await getPicture(Permission.camera, 1);
                  if (photosPaths != null && photosPaths.isNotEmpty) {
                    PutResponse? response = await ImageUpload.instance
                        .uploadFile(File(photosPaths.first));
                    if (response != null) {
                      fn(response);
                    }
                  }
                },
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white);
  }

  Widget _buildItem(BuildContext context, int index) {
    var item = productList[index];
    return item.isEdit == true
        ? Container(
            padding: EdgeInsets.all(5.w),
            decoration: const BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: Colors.black12, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 80.w,
                  height: 80.w,
                  color: Colors.black12,
                  child: Stack(
                    children: [
                      SizedBox.expand(
                        child: Button(
                          onPressed: () {
                            getImageFile((response) {
                              setState(() {
                                item.image = response!.key!;
                                productList[index] = item;
                              });
                            });
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset("addimg.png".imgAssts,
                                  width: 35.w, height: 35.w),
                              Container(
                                margin: EdgeInsets.only(top: 2.w, bottom: 5.w),
                                child: Text(
                                  "拍照/上传",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: aFFAAAAAA,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      item.image != null && item.image!.isNotEmpty
                          ? IgnorePointer(
                              child: Align(
                                alignment: Alignment.center,
                                child: CachedNetworkImage(
                                  width: 80.w,
                                  height: 80.w,
                                  imageUrl: "$imageURL${item.image}",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CupertinoActivityIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            )
                          : Container(),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        TextFormField(
                          initialValue: item.name,
                          maxLines: 2,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 14.sp,
                          ),
                          decoration:
                              const InputDecoration.collapsed(hintText: "商品名称"),
                          onChanged: (value) {
                            item.name = value;
                            productList[index] = item;
                          },
                        ),
                        TextFormField(
                          initialValue: item.taobao,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 14.sp,
                          ),
                          decoration: const InputDecoration.collapsed(
                              hintText: "粘贴商品淘宝链接"),
                          onChanged: (value) {
                            item.taobao = value;
                            productList[index] = item;
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: (item.retailPrice! / 100)
                                    .toStringAsFixed(2),
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14.sp,
                                ),
                                decoration: const InputDecoration.collapsed(
                                    hintText: "商品价格"),
                                onChanged: (value) {
                                  item.retailPrice = int.parse(value) * 100;
                                  productList[index] = item;
                                },
                              ),
                            ),
                            SizedBox(
                              width: 100.w,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () => {_onSave(item)},
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 5.0),
                                      decoration: BoxDecoration(
                                        color: HexColor('#BC947B'),
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(4.0),
                                        ),
                                      ),
                                      child: Text(
                                        "保存",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        : Container(
            padding: EdgeInsets.all(5.w),
            decoration: const BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: Colors.black12, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                CachedNetworkImage(
                  width: 80.w,
                  height: 80.w,
                  imageUrl: "$imageURL${item.image}",
                  fit: BoxFit.cover,
                  // placeholder: (context, url) => const Center(
                  //   child: CircularProgressIndicator(),
                  // ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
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
                        Text(
                          item.taobao ?? "",
                          softWrap: true,
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                            fontSize: 12.sp,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "¥${(item.retailPrice! / 100).toStringAsFixed(2)}",
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: HexColor('#BC947B'),
                                  fontSize: 12.sp,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100.w,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () => {_handleDelete(item)},
                                    child: Container(
                                      margin:
                                          const EdgeInsets.only(right: 10.0),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 5.0),
                                      decoration: BoxDecoration(
                                        color: HexColor('#ff5e25'),
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(4.0),
                                        ),
                                      ),
                                      child: Text(
                                        "删除",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _onEdit(item),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 5.0),
                                      decoration: BoxDecoration(
                                        color: HexColor('#BC947B'),
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(4.0),
                                        ),
                                      ),
                                      child: Text(
                                        "编辑",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Image.asset("back.png".imgAssts, width: 9.w, height: 15.w),
              onPressed: () {
                Get.back();
              },
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        elevation: 0.0,
        title: Text(
          "直播间商品",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.all(10.0),
            sliver: SliverFixedExtentList(
              itemExtent: 90.w,
              delegate: SliverChildBuilderDelegate(
                _buildItem,
                childCount: productList.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
              child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20.w,
            ),
            child: ElevatedButton.icon(
              onPressed: _onAdd,
              icon: const Icon(Icons.add),
              style: ButtonStyle(
                backgroundColor:
                    MaterialStateProperty.all(const Color(0xffFFF8E5)), //背景颜色
                foregroundColor:
                    MaterialStateProperty.all(const Color(0xffB85F23)), //字体颜色
                overlayColor:
                    MaterialStateProperty.all(const Color(0xffFFF8E5)), // 高亮色
                shadowColor:
                    MaterialStateProperty.all(const Color(0xffffffff)), //阴影颜色
                elevation: MaterialStateProperty.all(0), //阴影值
                textStyle: MaterialStateProperty.all(
                    const TextStyle(fontSize: 12)), //字体
                side: MaterialStateProperty.all(
                    const BorderSide(width: 1, color: Color(0xffffffff))), //边框
                shape: MaterialStateProperty.all(
                  const StadiumBorder(
                      side: BorderSide(
                    //设置 界面效果
                    style: BorderStyle.solid,
                    color: Color(0xffFF7F24),
                  )),
                ),
                //圆角弧度/圆形弧度
              ),
              label: const Text('添加商品'),
            ),
          ))
        ],
      ),
    );
  }
}
