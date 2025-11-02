import 'package:flutter_picker/flutter_picker.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:hsm/common/CommonWidget.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hsm/common/TXIM/theme.dart';
import 'package:hsm/pages/Home/HomePage.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:intl/intl.dart';
import 'package:tencent_cloud_chat_uikit/tencent_cloud_chat_uikit.dart';

import 'common/custom_sticker_package.dart';

void main() async {
  Intl.defaultLocale = "zh-CN";
  await GetStorage.init();

  await getAppVersion();
  runApp(
    TranslationProvider(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DefaultThemeData()),
          ChangeNotifierProvider(create: (_) => CustomStickerPackageData()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return OKToast(
        child: ScreenUtilInit(
      useInheritedMediaQuery: true,
      designSize: const Size(375, 980),
      builder: (_, child) {
        return RefreshConfiguration(
          //配置默认头部指示器
          // header: refreshHeader(),
          //     footer: refreshFooter(),
          headerBuilder: () => refreshHeader(),
          //配置默认底部指示器
          footerBuilder: () => refreshFooter(),
          //头部触发刷新的越界距离
          headerTriggerDistance: 80.0,
          springDescription:
              SpringDescription(stiffness: 170.w, damping: 16.w, mass: 1.9.w),
          //头部最大可以拖动的范围,如果发生冲出视图范围区域,请设置这个属性
          //maxOverScrollExtent :100,
          //底部最大可以拖动的范围
          //maxUnderScrollExtent:100,
          //这个属性不兼容PageView和TabBarView,如果你特别需要TabBarView左右滑动,你需要把它设置为true
          enableScrollWhenRefreshCompleted: true,
          //在加载失败的状态下,用户仍然可以通过手势上拉来触发加载更多
          enableLoadingWhenFailed: true,
          //Viewport不满一屏时,禁用上拉加载更多功能
          hideFooterWhenNotFull: false,
          enableBallisticLoad: true,

          child: GetMaterialApp(
            localizationsDelegates: const [
              PickerLocalizationsDelegate.delegate, // 如果要使用本地化，请添加此行，则可以显示中文按钮
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate
            ],
            supportedLocales: const [
              Locale('zh', 'CN'),
              Locale('en', 'US'),
            ],
            debugShowCheckedModeBanner: false,
            title: '会商脉',
            // You can use the library anywhere in the app even in theme
            theme: ThemeData(
              primaryColor: aFFBB937A,
              primarySwatch: createMaterialColor(aFFBB937A),
              textTheme: TextTheme(bodyMedium: TextStyle(fontSize: 30.sp)),
            ),
            home: child,
            builder: (context, widget) {
              return MediaQuery(
                //设置文字大小不随系统设置改变
                data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                child: widget!,
              );
            },
          ),
        );
      },
      child: HomePage(),
    ));
  }
}
