import 'package:hsm/common/BaseState.dart';
import 'svga_view.dart';

class RtcAnimationView extends StatefulWidget {
  const RtcAnimationView({
    Key? key,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => RtcAnimationState();
}

class RtcAnimationState extends State<RtcAnimationView> {
  GlobalKey<SvgaViewState> keySvgaViewLow = GlobalKey();
  GlobalKey<SvgaViewState> keySvgaViewHigh = GlobalKey();
  List<String> aniHigh = [];
  String currentHigh = "";

  @override
  void initState() {
    super.initState();
  }

  addAniLow(String uri) {
    keySvgaViewLow.currentState?.loadAnimation(uri);
  }

  addAniHigh(String uri) async {
    if (aniHigh.length < 50) {
      aniHigh.add(uri);
      if (currentHigh == "") {
        await startAniHigh(uri);
      }
    }
  }

  removeAniHigh() async {
    // showToast("remove: ${aniHigh.length}");
    await aniHigh.removeAt(0);
    if (aniHigh.isEmpty) {
      currentHigh = "";
    } else {
      await startAniHigh(aniHigh[0]);
    }
  }

  startAniHigh(String uri) async {
    currentHigh = uri;
    await keySvgaViewHigh.currentState?.loadAnimation(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox.expand(
          child: SvgaView(
            key: keySvgaViewLow,
            period: 3,
            over: 3,
            onChanged: (value) {},
          ),
        ),
        SizedBox.expand(
          child: SvgaView(
            key: keySvgaViewHigh,
            over: 5,
            onChanged: (value) async {
              if (value) {
                await removeAniHigh();
              }
            },
          ),
        ),
      ],
    );
  }
}
