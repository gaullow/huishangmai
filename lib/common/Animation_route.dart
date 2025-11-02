import 'package:flutter/material.dart';

// ignore: camel_case_types
class Animation_route extends PageRouteBuilder {
  final Widget widget;
  final RouteSettings setting;
  Animation_route(this.widget, this.setting)
      : super(
            transitionDuration: const Duration(milliseconds: 400), //设置动画时长500毫秒
            reverseTransitionDuration:
                const Duration(milliseconds: 400), //设置动画时长500毫秒
            settings: setting,
            pageBuilder: (BuildContext context, Animation<double> animation1,
                Animation<double> animation2) {
              return widget;
            },
            transitionsBuilder: (BuildContext context,
                Animation<double> animation1,
                Animation<double> animation2,
                Widget child) {
              // //渐变过渡
              return FadeTransition(
                //渐变过渡 0.0-1.0
                opacity: Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
                  parent: animation1, //动画样式
                  curve: Curves.fastOutSlowIn, //动画曲线
                )),
                child: child,
              );
            });
}
