import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';

/// 录音配置
class MyRecordConfig {
  final int sampleRate;
  final int maxDurationSeconds;
  final bool autoStop;
  final double vadThreshold;

  const MyRecordConfig({
    this.sampleRate = 16000,
    this.maxDurationSeconds = 30,
    this.autoStop = true,
    this.vadThreshold = 0.3,
  });
}

/// 播放配置
class MyPlayConfig {
  final double speed;
  final bool loop;
  final double startAt;

  const MyPlayConfig({this.speed = 1.0, this.loop = false, this.startAt = 0});
}

/// 播放状态
enum PlaybackState { idle, playing, paused, completed, error }

/// 音频管道服务
class AudioService {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _speedController = AudioPlayer();

  final _volumeController = StreamController<double>.broadcast();
  final _playbackStateController = StreamController<PlaybackState>.broadcast();

  Stream<double> get volumeStream => _volumeController.stream;
  Stream<PlaybackState> get playbackStateStream => _playbackStateController.stream;

  bool _isRecording = false;

  // ====== 录音 ======

  Future<bool> requestPermission() async {
    final ok = await _recorder.hasPermission();
    return ok;
  }

  Future<void> startRecording({MyRecordConfig config = const MyRecordConfig()}) async {
    if (_isRecording) return;
    _isRecording = true;

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';
    await _recorder.start(const RecordConfig(), path: path);

    // 监听音量（用于波形显示）
    _monitorVolume();
  }

  Future<File?> stopRecording() async {
    if (!_isRecording) return null;
    _isRecording = false;

    final path = await _recorder.stop();
    if (path == null) return null;
    return File(path);
  }

  void _monitorVolume() {
    Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!_isRecording) {
        timer.cancel();
        return;
      }
      try {
        final amplitude = await _recorder.getAmplitude();
        _volumeController.add(amplitude.current);
      } catch (_) {}
    });
  }

  // ====== 播放 ======

  Future<void> play(String url, {MyPlayConfig config = const MyPlayConfig()}) async {
    await _player.setSourceUrl(url);
    await _player.setPlaybackRate(config.speed);
    await _player.seek(Duration(milliseconds: (config.startAt * 1000).toInt()));
    await _player.resume();

    _playbackStateController.add(PlaybackState.playing);

    _player.onPlayerComplete.listen((_) {
      if (config.loop) {
        _player.seek(Duration.zero);
        _player.resume();
      } else {
        _playbackStateController.add(PlaybackState.completed);
      }
    });
  }

  Future<void> pause() async {
    await _player.pause();
    _playbackStateController.add(PlaybackState.paused);
  }

  Future<void> resume() async {
    await _player.resume();
    _playbackStateController.add(PlaybackState.playing);
  }

  Future<void> stop() async {
    await _player.stop();
    _playbackStateController.add(PlaybackState.idle);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setPlaybackRate(speed);
  }

  Duration get currentPosition => _player.getCurrentPosition() as Duration;

  // ====== 资源释放 ======

  void dispose() {
    _recorder.dispose();
    _player.dispose();
    _volumeController.close();
    _playbackStateController.close();
  }
}
