import 'package:audioplayers/audioplayers.dart';

/// Sons do Dawnest (etapa 6).
///
/// A preferência "Sons" fica salva nas preferências do jogo e esta classe
/// centraliza os pontos de chamada: concluir missão, ovo rachando,
/// nascimento, evolução, desbloqueio do glossário e dia de cuidado.
///
/// Os arquivos vivem em assets/sounds/, sintetizados, curtos e baixinhos.
/// No Flutter Web o navegador só libera áudio depois da primeira
/// interação do usuário; se a reprodução for recusada por essa política,
/// o erro é engolido em silêncio e o jogo segue normalmente.
abstract class SoundPlayer {
  Future<void> play(String assetPath);
}

class _AudioplayersSoundPlayer implements SoundPlayer {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> play(String assetPath) async {
    await _player.stop();
    await _player.setVolume(0.6);
    await _player.play(AssetSource(assetPath));
  }
}

class SoundCues {
  SoundCues._();

  static bool enabled = true;

  static const missionComplete = 'missionComplete';
  static const eggCrack = 'eggCrack';
  static const hatch = 'hatch';
  static const evolution = 'evolution';
  static const glossaryUnlock = 'glossaryUnlock';
  static const careDay = 'careDay';

  /// Arquivo de cada evento, relativo a assets/ (o AssetSource resolve).
  static const Map<String, String> assets = {
    missionComplete: 'sounds/mission.mp3',
    eggCrack: 'sounds/egg-crack.mp3',
    hatch: 'sounds/hatch.mp3',
    evolution: 'sounds/evolution.mp3',
    glossaryUnlock: 'sounds/glossary.mp3',
    careDay: 'sounds/care-day.mp3',
  };

  static SoundPlayer? _player;

  /// Player em uso, criado só no primeiro som de verdade (o AudioPlayer
  /// precisa da plataforma pronta). Testes trocam por um dublê para
  /// conferir o caminho sem tocar áudio.
  static SoundPlayer get player => _player ??= _AudioplayersSoundPlayer();

  static set player(SoundPlayer value) => _player = value;

  static void resetPlayer() => _player = null;

  static String? assetFor(String cue) => assets[cue];

  static void play(String cue) {
    if (!enabled) return;
    final asset = assets[cue];
    if (asset == null) return;
    // Sem await de propósito: som é efeito colateral gentil. Qualquer
    // falha (política de autoplay do navegador, plataforma sem áudio)
    // é ignorada em silêncio.
    player.play(asset).catchError((Object _) {});
  }
}
