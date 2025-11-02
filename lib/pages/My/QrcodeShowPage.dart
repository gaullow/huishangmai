import 'package:flutter/services.dart';
import 'package:hsm/common/BaseState.dart';

class QrcodeShowPage extends StatefulWidget {
  final String qrcode;
  const QrcodeShowPage({Key? key, required this.qrcode}) : super(key: key);
  @override
// ignore: no_logic_in_create_state
  QrcodeShowPageState createState() {
    QrcodeShowPageState state = QrcodeShowPageState();
    state.isShowLoading = false;
    return state;
  }
}

class QrcodeShowPageState extends BaseState<QrcodeShowPage> {
  @override
  void initData() {}
  Widget initView(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.only(left: 16.w, top: 16.w, right: 16.w),
          child: Column(
            children: <Widget>[
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      popWidget();
                    },
                    icon: Icon(
                      Icons.close_sharp,
                      size: 32.w,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.only(top: 80.w),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(12.w)),
                ),
                child: Column(
                  children: <Widget>[
                    Container(
                      child: Image.asset(
                        "Qrcode.png".imgAssts,
                        width: 150.w,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(
                        top: 18.w,
                      ),
                      child: Text(
                        widget.qrcode,
                        style: TextStyle(color: aFF333333, fontSize: 16.w),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 32.w, bottom: 100.w),
                      child: Button(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: widget.qrcode));
                          showToast("复制完成");
                        },
                        borderRadius:
                            const BorderRadius.all(Radius.circular(3)),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: [0.0, 1.0],
                          colors: [aFFCDB4A0, aFFBB937A],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(bottom: 2.w),
                          width: 120.w,
                          height: 44.w,
                          child: Text(
                            "复 制",
                            maxLines: 1,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    // Container(
                    //   margin: EdgeInsets.only(top: 32.w, bottom: 100.w),
                    //   child: Button(
                    //     onPressed: () {
                    //       popWidget();
                    //     },
                    //     child: Container(
                    //       alignment: Alignment.center,
                    //       padding: EdgeInsets.only(bottom: 2.w),
                    //       width: 120.w,
                    //       height: 44.w,
                    //       child: Text(
                    //         "返回",
                    //         maxLines: 1,
                    //         style: TextStyle(
                    //             color: Colors.grey,
                    //             fontSize: 18.sp,
                    //             fontWeight: FontWeight.w600),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
