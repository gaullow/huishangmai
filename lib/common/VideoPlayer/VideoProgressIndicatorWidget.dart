import 'package:hsm/common/BaseState.dart';

import 'package:video_player/video_player.dart';

typedef TapCallback = void Function(bool isTap);

class _VideoScrubber extends StatefulWidget {
  const _VideoScrubber({
    required this.child,
    required this.controller,
    required this.tapCallback,
  });

  final Widget child;
  final TapCallback tapCallback;

  final VideoPlayerController controller;

  @override
  _VideoScrubberState createState() => _VideoScrubberState();
}

class _VideoScrubberState extends State<_VideoScrubber> {
  bool _controllerWasPlaying = false;

  VideoPlayerController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    void seekToRelativePosition(Offset globalPosition) {
      final RenderBox box = context.findRenderObject() as RenderBox;
      final Offset tapPos = box.globalToLocal(globalPosition);
      final double relative = tapPos.dx / box.size.width;
      final Duration position = controller.value.duration * relative;
      controller.seekTo(position);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      child: widget.child,
      onHorizontalDragStart: (DragStartDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }
        _controllerWasPlaying = controller.value.isPlaying;
        if (_controllerWasPlaying) {
          controller.pause();
        }
        widget.tapCallback(true);
      },
      onHorizontalDragUpdate: (DragUpdateDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }
        seekToRelativePosition(details.globalPosition);
      },
      onHorizontalDragEnd: (DragEndDetails details) {
        if (_controllerWasPlaying) {
          controller.play();
        }
        widget.tapCallback(false);
      },
      onTapDown: (TapDownDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }
        seekToRelativePosition(details.globalPosition);
      },
    );
  }
}

/// Displays the play/buffering status of the video controlled by [controller].
///
/// If [allowScrubbing] is true, this widget will detect taps and drags and
/// seek the video accordingly.
///
/// [padding] allows to specify some extra padding around the progress indicator
/// that will also detect the gestures.
class VideoProgressIndicatorWidget extends StatefulWidget {
  /// Construct an instance that displays the play/buffering status of the video
  /// controlled by [controller].
  ///
  /// Defaults will be used for everything except [controller] if they're not
  /// provided. [allowScrubbing] defaults to false, and [padding] will default
  /// to `top: 5.0`.
  const VideoProgressIndicatorWidget(
    this.controller, {
    super.key,
    this.colors = const VideoProgressColors(),
    required this.allowScrubbing,
    this.padding = const EdgeInsets.only(top: 5.0),
    this.showPlayBtn = false,
    this.showPlayTime = false,
    this.showBigProgressIcon = false,
  });

  /// The [VideoPlayerController] that actually associates a video with this
  /// widget.
  final VideoPlayerController controller;

  /// The default colors used throughout the indicator.
  ///
  /// See [VideoProgressColors] for default values.
  final VideoProgressColors colors;

  /// When true, the widget will detect touch input and try to seek the video
  /// accordingly. The widget ignores such input when false.
  ///
  /// Defaults to false.
  final bool allowScrubbing;

  /// This allows for visual padding around the progress indicator that can
  /// still detect gestures via [allowScrubbing].
  ///
  /// Defaults to `top: 5.0`.
  final EdgeInsets padding;

  final bool showPlayBtn;
  final bool showPlayTime;

  final bool showBigProgressIcon;

  @override
  _VideoProgressIndicatorWidgetState createState() =>
      _VideoProgressIndicatorWidgetState();
}

class _VideoProgressIndicatorWidgetState
    extends State<VideoProgressIndicatorWidget> with TickerProviderStateMixin {
  _VideoProgressIndicatorWidgetState() {
    listener = () {
      if (!mounted) {
        return;
      }
      setState(() {});
    };
  }

  late VoidCallback listener;

  VideoPlayerController get controller => widget.controller;

  VideoProgressColors get colors => widget.colors;
  Rx<double> lodingData = Rx<double>(0);
  late AnimationController lodingAnimationController;
  late AnimationController lodingAnimation;
  bool isTap = false;

  @override
  void initState() {
    super.initState();
    lodingAnimationController = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);
    lodingAnimationController.addListener(() {
      if (mounted) {
        lodingData.value = lodingAnimationController.value;
      }
    });

    lodingAnimationController.repeat();
    controller.addListener(listener);
  }

  @override
  void deactivate() {
    controller.removeListener(listener);
    lodingAnimationController.stop();
    lodingAnimationController.dispose();
    super.deactivate();
  }

  String twoDigits(int n) {
    if (n >= 10) return "$n";
    return "0$n";
  }

  @override
  Widget build(BuildContext context) {
    Widget progressIndicator;
    if (controller.value.isInitialized) {
      int duration = controller.value.duration.inMilliseconds ?? 1;
      int position = controller.value.position.inMilliseconds ?? 1;
      duration = duration < 0 ? 0 : duration;
      position = position < 0 ? 0 : position;

      String twoDigitMinutes = twoDigits(controller.value.duration.inMinutes);
      String twoDigitSeconds =
          twoDigits(controller.value.duration.inSeconds.remainder(60));
      String durationStr = "$twoDigitMinutes:$twoDigitSeconds";

      String positionTwoDigitMinutes =
          twoDigits(controller.value.position.inMinutes);
      String positionTwoDigitSeconds =
          twoDigits(controller.value.position.inSeconds.remainder(60));
      String positionStr = "$positionTwoDigitMinutes:$positionTwoDigitSeconds";

      int maxBuffering = 0;
      for (DurationRange range in controller.value.buffered) {
        final int end = range.end.inMilliseconds;
        if (end > maxBuffering) {
          maxBuffering = end;
        }
      }

      progressIndicator = Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Container(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: maxBuffering / duration,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2.w),
                  color: colors.backgroundColor,
                ),
                height: 2.w,
              ),
            ),
          ),
          Container(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: position / duration,
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Container(
                    height: isTap ? 6.w : 4.w,
                  ),
                  Positioned(
                    left: 0,
                    right: isTap ? 4.w : 2.w,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.horizontal(left: 2.w.rdus),
                        color: colors.playedColor,
                      ),
                      height: isTap ? 4.w : 2.w,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    child: Transform.scale(
                      scale: widget.showBigProgressIcon ? 4 : 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4.w),
                          color: colors.playedColor,
                        ),
                        height: isTap ? 6.w : 4.w,
                        width: isTap ? 6.w : 4.w,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      progressIndicator = Padding(
        padding: widget.padding,
        child: Obx(
          () => FractionallySizedBox(
            alignment: Alignment.center,
            widthFactor: lodingData.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.w),
                color: colors.playedColor,
              ),
              height: isTap ? 4.w : 2.w,
            ),
          ),
        ),
      );
    }
    final Widget paddedProgressIndicator = Padding(
      padding: widget.padding,
      child: progressIndicator,
    );

    if (widget.allowScrubbing) {
      String twoDigitMinutes = twoDigits(controller.value.duration.inMinutes);
      String twoDigitSeconds =
          twoDigits(controller.value.duration.inSeconds.remainder(60));
      String durationStr = "$twoDigitMinutes:$twoDigitSeconds";

      String positionTwoDigitMinutes =
          twoDigits(controller.value.position.inMinutes);
      String positionTwoDigitSeconds =
          twoDigits(controller.value.position.inSeconds.remainder(60));
      String positionStr = "$positionTwoDigitMinutes:$positionTwoDigitSeconds";
      return Row(children: <Widget>[
        widget.showPlayBtn
            ? Container(
                width: 18.w,
                height: 18.w,
                margin: EdgeInsets.only(left: 16.w, right: 8.w),
                child: Image.asset(controller.value.isPlaying
                    ? "chatVideoPause.png".imgAssts
                    : "chatVideoPlay.png".imgAssts),
              )
            : Container(),
        widget.showPlayTime
            ? Container(
                margin: EdgeInsets.only(right: 10.w),
                child: Text(
                  positionStr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xE6FFFFFF),
                  ),
                ),
              )
            : Container(),
        Expanded(
          child: _VideoScrubber(
            controller: controller,
            tapCallback: (tap) {
              isTap = tap;
              setState(() {});
            },
            child: paddedProgressIndicator,
          ),
        ),
        widget.showPlayTime
            ? Container(
                margin: EdgeInsets.only(left: 10.w, right: 12.w),
                child: Text(
                  durationStr,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xE6FFFFFF),
                  ),
                ),
              )
            : Container(),
      ]);
    } else {
      return paddedProgressIndicator;
    }
  }
}
