import 'dart:async';

import 'package:hsm/common/BaseState.dart';
import 'package:hsm/model/ToolDownload.dart';

import 'widgets/download_view.dart';

Tab _tabBarItem(String title) {
  return Tab(
    child: SizedBox(
      width: 75.w,
      child: Center(
        child: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.sp,
          ),
        ),
      ),
    ),
  );
}

class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);
  @override
  DownloadPageState createState() => DownloadPageState();
}

class DownloadPageState extends State<DownloadPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<Tab> _tabs = <Tab>[];
  List<Widget> _tabViews = <Widget>[];

  @override
  void initState() {
    super.initState();
    getDownloadCategory();
  }

  ///获取下载分类
  getDownloadCategory() async {
    var response = await NetWork.getHttp(Api.downloadCategory);
    if (response["code"] == 1) {
      ToolDownloadCategoryResponseEntity res =
          ToolDownloadCategoryResponseEntity.fromMap(response);
      if (res.data!.isNotEmpty) {
        _tabs = res.data!.map((e) => _tabBarItem(e.name)).toList();
        _tabViews = res.data!
            .map((e) => DownloadView(
                  category: e.code,
                ))
            .toList();
        _tabController = TabController(length: _tabs.length, vsync: this);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        title: Text(
          "免费商业文件",
          style: TextStyle(
              color: Colors.black,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600),
        ),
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildTab()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 250.h,
      margin: EdgeInsets.only(bottom: 10.w),
      child: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              "downloadpage.png".imgAssts,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
              top: 80.w,
              left: 30.w,
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "商业资料下载",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w600),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 10.w),
                      child: Text(
                        "应有尽有，一应俱全",
                        style: TextStyle(color: Colors.white, fontSize: 12.sp),
                      ),
                    ),
                  ],
                ),
              ))
        ],
      ),
    );
  }

  Widget _buildTab() {
    return _tabs.length > 0
        ? Column(
            children: [
              SizedBox(
                height: 30.h,
                child: TabBar(
                  controller: _tabController,
                  tabs: _tabs,
                  isScrollable: true,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorColor: aFFBB937A,
                  labelColor: aFFBB937A,
                  unselectedLabelColor: aFFADADAD,
                  indicatorWeight: 2.w,
                  labelPadding: EdgeInsets.zero,
                  indicatorPadding: EdgeInsets.symmetric(horizontal: 10.w),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: _tabViews,
                ),
              ),
            ],
          )
        : Container();
  }
}
