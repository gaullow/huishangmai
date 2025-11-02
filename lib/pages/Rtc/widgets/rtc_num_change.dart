import 'package:flutter/material.dart';

class RtcNumChangeWidget extends StatefulWidget {
  final double height;
  final ValueChanged<int> onValueChanged;
  final int num;

  const RtcNumChangeWidget(
      {Key? key,
      this.height = 36.0,
      this.num = 0,
      required this.onValueChanged})
      : super(key: key);

  @override
  RtcNumChangeWidgetState createState() {
    return RtcNumChangeWidgetState();
  }
}

class RtcNumChangeWidgetState extends State<RtcNumChangeWidget> {
  late int num;
  @override
  void initState() {
    num = widget.num;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(2.0)),
        border: Border.all(color: Colors.white, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            onTap: _minusNum,
            child: Container(
              width: 32.0,
              alignment: Alignment.center,
              child: const Icon(
                Icons.remove,
                color: Colors.white,
              ), // 设计图
            ),
          ),
          Container(
            width: 0.5,
            color: Colors.grey,
          ),
          Container(
            width: 62.0,
            alignment: Alignment.center,
            child: Text(
              num.toString(),
              maxLines: 1,
              style: const TextStyle(fontSize: 20.0, color: Colors.white),
            ),
          ),
          Container(
            width: 0.5,
            color: Colors.grey,
          ),
          GestureDetector(
            onTap: _addNum,
            child: Container(
              width: 32.0,
              alignment: Alignment.center,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ), // 设计图
            ),
          ),
        ],
      ),
    );
  }

  void _minusNum() {
    if (num == 1) {
      return;
    }

    setState(() {
      num -= 1;
      widget.onValueChanged(num);
    });
  }

  void _addNum() {
    setState(() {
      num += 1;

      widget.onValueChanged(num);
    });
  }
}
