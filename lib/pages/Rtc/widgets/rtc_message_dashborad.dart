// import 'package:flutter/cupertino.dart';
import 'dart:async';

import 'package:hsm/common/BaseState.dart';

class RtcMessageDashboradView extends StatefulWidget {
  const RtcMessageDashboradView({
    Key? key,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcMessageDashboradState();
}

class RtcMessageDashboradState extends State<RtcMessageDashboradView> {
  List<dynamic> messageList = [];
  final messageListController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  addMessage(dynamic message) {
    // 插入列首,jumpTo会有抖动
    messageList.insert(0, message);
    if (messageList.length >= 60) {
      messageList.removeAt(0);
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (messageListController.hasClients) {
      messageListController.animateTo(0.0,
          duration: Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      Timer(Duration(milliseconds: 400), () => _scrollToBottom());

      /// jumpTo会有抖动
      // Future.delayed(const Duration(seconds: 1), () {
      //   messageListController
      //       .jumpTo(messageListController.position.maxScrollExtent + 2);
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: Container(
        height: 240.w,
        margin: EdgeInsets.only(bottom: 50.0),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        padding: const EdgeInsets.all(5),
        child: Row(
          children: [
            Expanded(
              child: ListView.builder(
                // physics: const NeverScrollableScrollPhysics(),
                controller: messageListController,
                reverse: true, // 需要反转下,jumpTo会有抖动
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 5.h),
                    child: messageList[index].runtimeType == String
                        ? Text(
                            messageList[index],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color.fromARGB(255, 249, 196, 4),
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : messageList[index],
                  );
                },
                itemCount: messageList.length,
              ),
            ),
            // SizedBox(
            //   width: 155.w,
            //   child: InkWell(
            //     onTap: () {},
            //     child: CachedNetworkImage(
            //       width: 150.w,
            //       height: 150.w,
            //       imageUrl: "${imageURL}image/rc-upload-1679309813625-2",
            //       fit: BoxFit.cover,
            //       placeholder: (context, url) => const Center(
            //         child: CupertinoActivityIndicator(),
            //       ),
            //       errorWidget: (context, url, error) => const Icon(Icons.error),
            //     ),
            //   ),
            // )
          ],
        ),
      ),
    );
  }
}
