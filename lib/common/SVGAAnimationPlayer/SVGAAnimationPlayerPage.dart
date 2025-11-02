import 'package:audioplayers/audioplayers.dart';
import 'package:hsm/common/AudioPlayer/CommonAudioPlayer.dart';
import 'package:hsm/common/BaseState.dart';
import 'package:svgaplayer_flutter/svgaplayer_flutter.dart';

class SVGAAnimationPlayerPage extends StatefulWidget {
  final String svgaFilePath;
  final String? sondeFilePath;
  const SVGAAnimationPlayerPage(
      {Key? key, required this.svgaFilePath, this.sondeFilePath})
      : super(key: key);
  @override
// ignore: no_logic_in_create_state
  SVGAAnimationPlayerPageState createState() {
    SVGAAnimationPlayerPageState state = SVGAAnimationPlayerPageState();
    state.isShowLoading = false;
    return state;
  }
}

class SVGAAnimationPlayerPageState extends BaseState<SVGAAnimationPlayerPage> {
  late SVGAAnimationController animationController;

  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  void initData() async {
    if (widget.sondeFilePath != null) {
      CommonAudioPlayer.play(AssetSource(widget.sondeFilePath!));
    }
    animationController = SVGAAnimationController(vsync: this);
    animationController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        popWidget();
      }
    });
    final videoItem =
        await SVGAParser.shared.decodeFromAssets(widget.svgaFilePath);

    animationController.videoItem = videoItem;
    animationController.reset();
    animationController
        .forward()
        .whenComplete(() => this.animationController.videoItem = null);
    // animationController
    //     .repeat() // Try to use .forward() .reverse()
    //     .whenComplete(() => );
  }

  Widget initView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        padding: EdgeInsets.only(bottom: 30.w),
        child: Transform.scale(
          scale: 1.8,
          child: SVGAImage(
            this.animationController,
          ),
        ),
      ),
    );
  }
}
