import 'dart:async';
import 'dart:typed_data';
import 'audio_service.dart';
import 'dsp_worker.dart';

enum AudioIssue {
  none,
  permissionDenied,
  dspUnavailable,
  audioUnavailable,
}

/// 音频管线:把录音流接到 DSP 后台 isolate。
///
/// 惰性启动——只有第一个需要音频的页面(调音器/和弦)被打开时才开始录音,
/// 避免应用一启动就索取麦克风权限。
class AudioPipeline {
  final AudioService _audio;
  final DspWorker _worker;
  final void Function(AudioIssue issue)? onIssueChanged;
  StreamSubscription<Float32List>? _subscription;
  bool _started = false;
  bool _disposed = false;

  AudioPipeline(this._audio, this._worker, {this.onIssueChanged});

  /// 是否正在采集(权限被拒或平台不支持时为 false)
  bool get isCapturing => _audio.isRecording;

  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    await _worker.start();
    if (!_worker.isRunning || _worker.isDspUnavailable) {
      onIssueChanged?.call(AudioIssue.dspUnavailable);
      return;
    }
    if (_disposed) return;
    _subscription = _audio.audioStream.listen(_worker.feed);
    final started = await _audio.startRecording();
    if (_disposed) return;
    if (!started) {
      _subscription?.cancel();
      _subscription = null;
      onIssueChanged?.call(
        _audio.permissionDenied
            ? AudioIssue.permissionDenied
            : AudioIssue.audioUnavailable,
      );
      return;
    }
    onIssueChanged?.call(AudioIssue.none);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _subscription?.cancel();
    _subscription = null;
    await _audio.stopRecording();
  }
}
