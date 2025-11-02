import 'package:audioplayers/audioplayers.dart';

class CommonAudioPlayer {
  static CommonAudioPlayer get instance => _;
  static final CommonAudioPlayer _ = CommonAudioPlayer._internal();
  factory CommonAudioPlayer() {
    return _;
  }
  CommonAudioPlayer._internal() {}

  final player = AudioPlayer();

  static Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    await instance.player.play(source,
        volume: volume,
        balance: balance,
        ctx: ctx,
        position: position,
        mode: mode);
  }

  Future<void> pause() async {
    await instance.player.pause();
  }

  Future<void> stop() async {
    await instance.player.stop();
  }

  /// Resumes the audio that has been paused or stopped.
  Future<void> resume() async {
    await instance.player.resume();
  }

  Future<void> seek(Duration position) async {
    await instance.player.seek(position);
  }
}
