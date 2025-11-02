import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:hsm/common/BaseState.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'VideoProgressIndicatorWidget.dart';

typedef PauseCallback = void Function(bool pause);

class VideoPlayerWidget extends StatefulWidget {
  final VideoPlayerController? controller;
  final bool looping;
  final String playPath;
  final Duration? seekPosition;
  final bool isAutoStop;
  final int visiblePercentage;
  final double videoProgressBottom;
  final double videoProgressLeft;
  final double videoProgressRight;
  final bool listenNet;
  final String initImageUrl;

  final bool showPlayBtn;
  final bool showPlayTime;

  final String playBtnIcon;
  final int playBtnIconWidth;
  final int playBtnIconHeight;
  final bool showBigProgressIcon;
  final bool isNetVideo;

  const VideoPlayerWidget({
    Key? key,
    required this.playPath,
    this.seekPosition,
    this.isAutoStop = false,
    this.visiblePercentage = 50,
    this.videoProgressBottom = 0,
    this.videoProgressLeft = 0,
    this.videoProgressRight = 0,
    this.controller,
    this.listenNet = false,
    this.initImageUrl = "",
    this.showPlayBtn = false,
    this.showPlayTime = false,
    this.playBtnIcon = "dy_play.png",
    this.playBtnIconWidth = 96,
    this.playBtnIconHeight = 96,
    this.showBigProgressIcon = false,
    this.looping = true,
    this.isNetVideo = true,
  }) : super(key: key);
  @override
  // ignore: no_logic_in_create_state
  VideoPlayerWidgetState createState() {
    VideoPlayerWidgetState state = VideoPlayerWidgetState();
    state.isShowLoading = false;
    return state;
  }
}

class VideoPlayerWidgetState extends BaseState<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  AnimationController? animationController;
  late Animation<double> animation;
  bool isUserPause = false;
  late ConnectivityResult connectivityResult;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    animationController?.stop();
    animationController?.dispose();
    animationController = null;
    _controller?.removeListener(videoPlayerControllerListener);
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  play() async {
    animationController?.reverse();
    _controller?.play();
  }

  videoPlayerControllerListener() async {
    if (_controller!.value.position == _controller!.value.duration &&
        _controller!.value.duration != const Duration() &&
        !widget.looping) {
      await _controller?.play();
      Future.delayed(const Duration(milliseconds: 100), () async {
        animationController?.forward();
        await _controller?.pause();
      });
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> initConnectivity() async {
    ConnectivityResult result = ConnectivityResult.none;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e.toString());
      }
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) {
      return Future.value(null);
    }

    return _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    switch (result) {
      case ConnectivityResult.mobile:
        {
          showToast("当前为非Wi-Fi环境，请注意流量消耗");
          break;
        }

      default:
        break;
    }
  }

  @override
  void initData() {
    if (widget.listenNet) {
      initConnectivity();
      _connectivitySubscription =
          _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    }

    animationController = AnimationController(
        duration: const Duration(milliseconds: 600), vsync: this);

    animation = Tween(begin: 4.0, end: 1.0).animate(animationController!)
      ..addListener(() {
        setState(() {
          // print(animation.value);
        });
      });
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      if (widget.isNetVideo) {
        _controller = VideoPlayerController.network(
          widget.playPath,
          // closedCaptionFile: _loadCaptions(),
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
        );
      } else {
        _controller = VideoPlayerController.file(File(widget.playPath),
            videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
      }
    }

    _controller?.addListener(videoPlayerControllerListener);
    _controller?.setLooping(widget.looping);
    _controller?.initialize();
    if (widget.seekPosition != null) {
      _controller?.seekTo(widget.seekPosition!);
    }
    animationController?.forward(from: 1.0);
  }

  @override
  Widget initView(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.playPath),
      onVisibilityChanged: onVisibilityChanged,
      child: Container(
        // height: 500,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            widget.initImageUrl.isEmpty || _controller!.value.isInitialized
                ? Container()
                : Container(
                    child: CachedNetworkImage(imageUrl: widget.initImageUrl),
                  ),
            Opacity(
              opacity: _controller!.value.isInitialized ? 1.0 : 0,
              child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!)),
            ),
            ClosedCaption(text: _controller!.value.caption.text),
            _ControlsOverlay(
              controller: _controller!,
              animation: animation,
              animationController: animationController!,
              playBtnIcon: widget.playBtnIcon,
              playBtnIconHeight: widget.playBtnIconHeight,
              playBtnIconWidth: widget.playBtnIconWidth,
              pauseCallback: (pause) {
                isUserPause = true;
              },
            ),
            Positioned(
              bottom: widget.videoProgressBottom,
              left: widget.videoProgressLeft,
              right: widget.videoProgressRight,
              child: VideoProgressIndicatorWidget(
                _controller!,
                allowScrubbing: true,
                showPlayBtn: widget.showPlayBtn,
                showPlayTime: widget.showPlayTime,
                showBigProgressIcon: widget.showBigProgressIcon,
                colors: VideoProgressColors(
                    backgroundColor: Colors.white.withOpacity(0.15),
                    bufferedColor: Colors.white.withOpacity(0.15),
                    playedColor: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }

  void onVisibilityChanged(VisibilityInfo info) {
    var visiblePercentage = info.visibleFraction * 100;

    if (visiblePercentage < widget.visiblePercentage) {
      animationController?.forward();

      _controller?.pause();
    } else {
      // if (!isUserPause && !_controller.value.isPlaying) {
      //   play();
      // }
    }
    debugPrint(visiblePercentage.toString());
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({
    Key? key,
    required this.controller,
    required this.animation,
    required this.animationController,
    required this.pauseCallback,
    this.playBtnIcon = "dy_play.png",
    this.playBtnIconWidth = 96,
    this.playBtnIconHeight = 96,
  }) : super(key: key);

  static const _examplePlaybackRates = [
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
    3.0,
    5.0,
    10.0,
  ];

  final VideoPlayerController controller;
  final Animation<double> animation;
  final AnimationController animationController;
  final PauseCallback pauseCallback;
  final String playBtnIcon;
  final int playBtnIconWidth;
  final int playBtnIconHeight;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Align(
          alignment: Alignment.center,
          child: AnimatedOpacity(
            opacity: controller.value.isPlaying ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            child: ScaleTransition(
              scale: animation,
              child: Container(
                child: Image.asset(
                  playBtnIcon.imgAssts,
                  width: playBtnIconWidth.w,
                  height: playBtnIconHeight.w,
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            if (controller.value.isPlaying) {
              animationController.forward();
              controller.pause();
              pauseCallback(false);
            } else {
              animationController.reverse();

              controller.play();
            }
          },
        ),
      ],
    );
  }
}
