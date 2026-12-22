import 'package:dawnest/sound_cues.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSoundPlayer implements SoundPlayer {
  final List<String> played = [];

  @override
  Future<void> play(String assetPath) async {
    played.add(assetPath);
  }
}

void main() {
  late FakeSoundPlayer fake;

  setUp(() {
    fake = FakeSoundPlayer();
    SoundCues.player = fake;
    SoundCues.enabled = true;
  });

  tearDown(() {
    SoundCues.resetPlayer();
    SoundCues.enabled = true;
  });

  test('cada evento conhecido tem um arquivo de som', () {
    for (final cue in [
      SoundCues.missionComplete,
      SoundCues.eggCrack,
      SoundCues.hatch,
      SoundCues.evolution,
      SoundCues.glossaryUnlock,
      SoundCues.careDay,
    ]) {
      expect(SoundCues.assetFor(cue), isNotNull, reason: cue);
      expect(SoundCues.assetFor(cue), endsWith('.mp3'), reason: cue);
    }
  });

  test('com sons ligados, o evento toca o arquivo certo', () {
    SoundCues.play(SoundCues.missionComplete);
    SoundCues.play(SoundCues.hatch);
    expect(fake.played, ['sounds/mission.mp3', 'sounds/hatch.mp3']);
  });

  test('com sons desligados, nada toca', () {
    SoundCues.enabled = false;
    SoundCues.play(SoundCues.missionComplete);
    SoundCues.play(SoundCues.evolution);
    expect(fake.played, isEmpty);
  });

  test('evento desconhecido é ignorado em silêncio', () {
    SoundCues.play('cueQueNaoExiste');
    expect(fake.played, isEmpty);
  });
}
