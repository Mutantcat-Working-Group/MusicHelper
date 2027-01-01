import 'package:flutter_test/flutter_test.dart';
import 'package:music_helper/providers/audio_provider.dart';

void main() {
  test('和弦状态可以显式清空', () {
    const state = ChordState(isActive: true);
    final cleared = state.copyWith(result: null, isActive: false);
    expect(cleared.result, isNull);
    expect(cleared.isActive, isFalse);
  });
}
