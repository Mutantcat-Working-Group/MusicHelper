import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:music_helper/ffi/dsp_bridge.dart';

void main() {
  // 这些行为测试只在原生库已构建时运行；CI 的 Android/iOS 构建会编译它。
  final bridge = DspBridge();
  final available = bridge.isAvailable;

  Float32List tone(double frequency, {double amplitude = 0.2}) {
    return Float32List.fromList(
      List.generate(
        8192,
        (i) => amplitude * math.sin(2 * math.pi * frequency * i / 44100),
      ),
    );
  }

  Float32List chord(List<double> frequencies) {
    return Float32List.fromList(
      List.generate(8192, (i) {
        var value = 0.0;
        for (final frequency in frequencies) {
          value += 0.15 * math.sin(2 * math.pi * frequency * i / 44100);
        }
        return value;
      }),
    );
  }

  test('静音不返回和弦', () {
    if (!available) return;
    final result = bridge.detectChord(Float32List(8192), 44100);
    expect(result.confidence, 0);
    expect(result.rootIndex, 0);
  });

  test('单音不返回和弦', () {
    if (!available) return;
    final result = bridge.detectChord(tone(440), 44100);
    expect(result.confidence, 0);
  });

  test('C 大三和弦可识别', () {
    if (!available) return;
    final result = bridge.detectChord(
      chord([261.6256, 329.6276, 391.9954]),
      44100,
    );
    expect(result.rootIndex, 0);
    expect(result.qualityIndex, 0);
    expect(result.confidence, greaterThan(0.7));
  });

  test('C/E 低音音级识别为 E', () {
    if (!available) return;
    final result = bridge.detectChord(
      chord([164.8138, 261.6256, 391.9954]),
      44100,
    );
    expect(result.rootIndex, 0);
    expect(result.bassIndex, 4);
  });
}
