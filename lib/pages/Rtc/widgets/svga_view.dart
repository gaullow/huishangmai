import 'package:flutter/material.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:svgaplayer_flutter/svgaplayer_flutter.dart';

class SvgaView extends StatefulWidget {
  final int period;
  final int? over;
  final ValueChanged<bool> onChanged;

  const SvgaView(
      {Key? key, this.period = 5, this.over, required this.onChanged})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => SvgaViewState();
}

class SvgaViewState extends State<SvgaView>
    with SingleTickerProviderStateMixin {
  late SVGAAnimationController animationController;
  int onLine = 0; //计数

  @override
  void initState() {
    animationController = SVGAAnimationController(vsync: this);
    // loadAnimation();
    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  Future<void> loadAnimation(String image) async {
    Future Function(String) decoder;
    if (image.startsWith(RegExp(r'https?://'))) {
      decoder = SVGAParser.shared.decodeFromURL;
    } else {
      decoder = SVGAParser.shared.decodeFromAssets;
    }

    final videoItem = await decoder(image);
    animationController.videoItem = videoItem;
    animationController.repeat(period: Duration(seconds: widget.period));

    if (widget.over! > 0) {
      onLine++;
      Future.delayed(Duration(seconds: widget.over!), () {
        onLine--;
        widget.onChanged(true);
        // showToast("onLine: $onLine");
        if (onLine == 0) {
          animationController.videoItem = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: .6,
      child: SVGAImage(animationController),
    );
  }
}
