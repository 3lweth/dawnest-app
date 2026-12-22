import 'package:dawnest/affinity.dart';
import 'package:dawnest/creature_data.dart';
import 'package:dawnest/game_rules.dart';
import 'package:dawnest/notice_service.dart';
import 'package:flutter_test/flutter_test.dart';

GameState gameFor({
  required CreatureSpecies species,
  String stage = CreatureStage.ovo,
  int totalMissionsCompleted = 0,
  List<PlannedMission> missions = const [],
}) => GameState(
  date: '2026-12-22',
  missions: missions,
  creatureName: species.name,
  creatureStage: stage,
  petName: stage == CreatureStage.ovo ? null : 'Nino',
  totalMissionsCompleted: totalMissionsCompleted,
);

PlannedMission doneMission(String title) => PlannedMission(
  id: title,
  title: title,
  category: 'Cuidar de mim',
  xp: 20,
  completion: 1,
);

void main() {
  group('ovo não fala, só narração', () {
    test('cada espécie tem 3 narrações próprias e diferentes', () {
      final all = <String>{};
      for (final species in CreatureSpecies.values) {
        final narration = profileOf(species).eggNarrations;
        expect(narration.calm, isNotEmpty);
        expect(narration.missionReaction, contains('{mission}'));
        expect(narration.nearHatch, isNotEmpty);
        all.addAll([
          narration.calm,
          narration.missionReaction,
          narration.nearHatch,
        ]);
      }
      // 18 narrações, todas distintas entre si.
      expect(all, hasLength(18));
    });

    test('a narração muda com o caminho até o nascimento', () {
      const species = CreatureSpecies.dormim;
      final narration = profileOf(species).eggNarrations;
      expect(
        eggNarrationFor(
          game: gameFor(species: species),
          species: species,
        ),
        narration.calm,
      );
      expect(
        eggNarrationFor(
          game: gameFor(
            species: species,
            totalMissionsCompleted: 1,
            missions: [doneMission('Beber água')],
          ),
          species: species,
        ),
        narration.missionReaction.replaceAll('{mission}', 'Beber água'),
      );
      expect(
        eggNarrationFor(
          game: gameFor(species: species, totalMissionsCompleted: 2),
          species: species,
        ),
        narration.nearHatch,
      );
    });

    test('a cena do ninho antes de nascer mostra narração, sem fala', () {
      for (final species in CreatureSpecies.values) {
        final line = creatureLine(
          game: gameFor(species: species),
          species: species,
          hour: 9,
        );
        expect(line, profileOf(species).eggNarrations.calm);
        // Nenhuma narração usa primeira pessoa: o ovo não fala.
        expect(line.startsWith('Eu '), isFalse);
        expect(line.contains(' eu '), isFalse);
      }
    });

    test('aviso antes de nascer usa a narração da espécie', () {
      final game = gameFor(
        species: CreatureSpecies.brasim,
        missions: const [
          PlannedMission(
            id: 'a',
            title: 'Ligar para a mãe',
            category: 'Conectar e conviver',
            xp: 20,
          ),
        ],
      );
      final notices = NoticeService.buildDailyNotices(
        game: game,
        settings: const NoticeSettings(),
        day: DateTime(2026, 12, 22),
      );
      expect(notices, isNotEmpty);
      expect(
        notices.first.message,
        profileOf(CreatureSpecies.brasim).eggNarrations.missionReaction
            .replaceAll('{mission}', 'Ligar para a mãe'),
      );
    });
  });

  group('frases por forma evolutiva', () {
    test('bom dia, missão, dia difícil, boa noite e toque mudam por forma', () {
      for (final species in CreatureSpecies.values) {
        final profile = profileOf(species);
        final baby = profile.linesFor(CreatureStage.filhote);
        final young = profile.linesFor(CreatureStage.jovem);
        final guardian = profile.linesFor(CreatureStage.guardia);
        expect(baby.goodMorning, isNot(young.goodMorning));
        expect(young.goodMorning, isNot(guardian.goodMorning));
        expect(baby.missionDone, isNot(young.missionDone));
        expect(young.missionDone, isNot(guardian.missionDone));
        expect(baby.hardDay, isNot(young.hardDay));
        expect(young.hardDay, isNot(guardian.hardDay));
        expect(baby.goodNight, isNot(young.goodNight));
        expect(young.goodNight, isNot(guardian.goodNight));
        expect(baby.tapLines, isNot(young.tapLines));
        expect(young.tapLines, isNot(guardian.tapLines));
        for (final lines in [baby, young, guardian]) {
          expect(lines.tapLines, isNotEmpty);
        }
      }
    });

    test('as frases do filhote são as frases típicas da ficha', () {
      final dormim = profileOf(CreatureSpecies.dormim);
      expect(
        dormim.linesFor(CreatureStage.filhote).goodMorning,
        'Você dormiu… eu vigiei seus sonhos. Hoje a gente vai devagar, tá?',
      );
      expect(
        dormim.linesFor(CreatureStage.filhote).goodNight,
        'Celular longe, luz baixinha… eu fico de guarda. Dorme bem.',
      );
      // A frase de evolução continua sendo a da ficha.
      expect(
        dormim.evolutionLine,
        'Cresci… mas por dentro continuo a mesma ovelhinha que dorme no seu ombro.',
      );
    });

    test('a cena do ninho usa a fala da forma atual', () {
      const species = CreatureSpecies.dormim;
      String morning(String stage) => creatureLine(
        game: gameFor(
          species: species,
          stage: stage,
          totalMissionsCompleted: 3,
        ),
        species: species,
        hour: 9,
      );
      final profile = profileOf(species);
      expect(
        morning(CreatureStage.filhote),
        profile.linesFor(CreatureStage.filhote).goodMorning,
      );
      expect(
        morning(CreatureStage.jovem),
        profile.linesFor(CreatureStage.jovem).goodMorning,
      );
      expect(
        morning(CreatureStage.guardia),
        profile.linesFor(CreatureStage.guardia).goodMorning,
      );
    });

    test('o aviso muda de voz quando a criatura evolui', () {
      String firstNotice(String stage) {
        final game = gameFor(
          species: CreatureSpecies.dormim,
          stage: stage,
          totalMissionsCompleted: 3,
          missions: [
            const PlannedMission(
              id: 'a',
              title: 'Beber água',
              category: 'Cuidar de mim',
              xp: 20,
            ),
          ],
        );
        return NoticeService.buildDailyNotices(
          game: game,
          settings: const NoticeSettings(),
          day: DateTime(2026, 12, 22),
        ).first.message;
      }

      final baby = firstNotice(CreatureStage.filhote);
      final young = firstNotice(CreatureStage.jovem);
      final guardian = firstNotice(CreatureStage.guardia);
      expect(baby, startsWith('Devagarinho'));
      expect(young, isNot(baby));
      expect(guardian, isNot(young));
      expect(guardian, isNot(baby));
      for (final message in [baby, young, guardian]) {
        expect(message, contains('Beber água'));
      }
    });
  });
}
