import 'package:dawnest/affinity.dart';
import 'package:dawnest/creature_data.dart';
import 'package:dawnest/game_rules.dart';
import 'package:dawnest/pause_service.dart';
import 'package:flutter_test/flutter_test.dart';

const todayKey = '2026-12-22';
final today = DateTime(2026, 12, 22);

PauseSettings settings({
  List<String> apps = const ['instagram'],
  String? start = '2026-12-17',
  int? goalPercent,
  int? goalMinutes,
  int? averageMinutes,
  String? goalDate,
}) => PauseSettings(
  selectedApps: apps,
  startDate: start,
  goalPercent: goalPercent,
  goalMinutes: goalMinutes,
  averageMinutes: averageMinutes,
  goalDate: goalDate,
);

GameState gameWith({
  PauseSettings? pause,
  List<PlannedMission> missions = const [],
  int totalXp = 0,
  int careDays = 0,
  String date = todayKey,
}) => GameState(
  date: date,
  missions: missions,
  totalXp: totalXp,
  careDays: careDays,
  creatureName: 'Dormim',
  preferences: pause?.toPrefs() ?? const {},
);

PlannedMission mission(String id, int xp, {double completion = 1}) =>
    PlannedMission(
      id: id,
      title: id,
      category: 'Cuidar de mim',
      xp: xp,
      completion: completion,
    );

void main() {
  group('geração determinística do uso simulado', () {
    test('mesmo aplicativo e mesmo dia geram sempre o mesmo tempo', () {
      final first = PauseService.usageFor('instagram', todayKey);
      for (var i = 0; i < 5; i++) {
        expect(PauseService.usageFor('instagram', todayKey), first);
      }
    });

    test('o tempo fica dentro da faixa da base de cada aplicativo', () {
      for (final option in PauseService.catalog) {
        for (var day = 1; day <= 28; day++) {
          final date = '2026-12-${day.toString().padLeft(2, '0')}';
          final usage = PauseService.usageFor(option.id, date);
          expect(usage, greaterThanOrEqualTo((option.baseMinutes * 0.65).floor()));
          expect(usage, lessThanOrEqualTo((option.baseMinutes * 1.35).ceil()));
        }
      }
    });

    test('dias diferentes variam o tempo simulado', () {
      final values = {
        for (var day = 1; day <= 14; day++)
          PauseService.usageFor(
            'instagram',
            '2026-12-${day.toString().padLeft(2, '0')}',
          ),
      };
      expect(values.length, greaterThan(5));
    });
  });

  group('observação de três dias', () {
    test('a média é a média dos totais dos três dias observados', () {
      final pause = settings(
        apps: const ['instagram', 'tiktok'],
        start: '2026-12-19',
      );
      int total(String date) =>
          PauseService.usageFor('instagram', date) +
          PauseService.usageFor('tiktok', date);
      final expected = ((total('2026-12-19') +
                  total('2026-12-20') +
                  total('2026-12-21')) /
              3)
          .round();
      expect(PauseService.observedAverage(pause), expected);
    });

    test('a observação só fecha quando os três dias já passaram', () {
      final started19 = settings(start: '2026-12-19');
      expect(PauseService.observationComplete(started19, todayKey), isTrue);
      expect(PauseService.observationDayNumber(started19, todayKey), 3);

      final started20 = settings(start: '2026-12-20');
      expect(PauseService.observationComplete(started20, todayKey), isFalse);
      expect(PauseService.observationDayNumber(started20, todayKey), 3);

      final startedToday = settings(start: todayKey);
      expect(
        PauseService.observationComplete(startedToday, todayKey),
        isFalse,
      );
      expect(PauseService.observationDayNumber(startedToday, todayKey), 1);
    });

    test('durante a observação, sincronizar não concede XP nenhum', () {
      final game = gameWith(pause: settings(start: '2026-12-20'), totalXp: 40);
      final synced = PauseService.sync(game, today);
      expect(synced.totalXp, 40);
      final prefs = PauseSettings.fromPrefs(synced.preferences);
      expect(prefs.xpDate, isNull);
      expect(prefs.xpGranted, 0);
    });
  });

  group('meta gradual', () {
    test('a meta aplica a redução escolhida sobre a média', () {
      expect(PauseService.goalMinutesFor(200, 10), 180);
      expect(PauseService.goalMinutesFor(200, 15), 170);
      expect(PauseService.goalMinutesFor(200, 20), 160);
    });

    test('definir a meta guarda média, meta e o dia da definição', () {
      final pause = settings(start: '2026-12-19').withGoal(
        percent: 15,
        average: 200,
        today: todayKey,
      );
      expect(pause.goalPercent, 15);
      expect(pause.averageMinutes, 200);
      expect(pause.goalMinutes, 170);
      expect(pause.goalDate, todayKey);
    });

    test('no dia em que a meta é definida, ainda não há XP da pausa', () {
      final pause = settings(
        goalPercent: 20,
        goalMinutes: 900,
        averageMinutes: 1000,
        goalDate: todayKey,
      );
      final game = gameWith(pause: pause, totalXp: 10);
      final synced = PauseService.sync(game, today);
      expect(synced.totalXp, 10);
      expect(PauseSettings.fromPrefs(synced.preferences).xpDate, isNull);
    });
  });

  group('XP proporcional da pausa', () {
    test('na meta ou abaixo dela, rende o teto da pausa', () {
      expect(
        PauseService.xpForDay(usage: 160, average: 200, goalMinutes: 160),
        PauseService.maxDailyPauseXp,
      );
      expect(
        PauseService.xpForDay(usage: 120, average: 200, goalMinutes: 160),
        PauseService.maxDailyPauseXp,
      );
    });

    test('entre a meta e a média, rende proporcional ao progresso', () {
      expect(
        PauseService.xpForDay(usage: 180, average: 200, goalMinutes: 160),
        15,
      );
      expect(
        PauseService.xpForDay(usage: 190, average: 200, goalMinutes: 160),
        8,
      );
    });

    test('na média ou acima dela, rende zero e nunca fica negativo', () {
      expect(
        PauseService.xpForDay(usage: 200, average: 200, goalMinutes: 160),
        0,
      );
      expect(
        PauseService.xpForDay(usage: 320, average: 200, goalMinutes: 160),
        0,
      );
    });

    test('o crédito respeita o teto de 100 XP dividido com as missões', () {
      final pause = settings(
        apps: const ['instagram', 'tiktok'],
        goalPercent: 20,
        goalMinutes: 900,
        averageMinutes: 1000,
        goalDate: '2026-12-21',
      );
      final game = gameWith(
        pause: pause,
        totalXp: 100,
        missions: [
          mission('a', 40),
          mission('b', 40),
          mission('c', 20, completion: 0.5),
        ],
      );
      expect(game.xpToday, 90);
      final synced = PauseService.sync(game, today);
      final prefs = PauseSettings.fromPrefs(synced.preferences);
      // O dia pedia 30 XP da pausa, mas só cabiam 10 no teto.
      expect(prefs.xpGranted, 10);
      expect(prefs.xpDate, todayKey);
      expect(synced.totalXp, 110);
      expect(synced.xpToday, 100);
    });

    test('dia acima da meta não pune: nada de XP, nada retirado', () {
      final pause = settings(
        apps: const ['instagram'],
        goalPercent: 20,
        goalMinutes: 50,
        averageMinutes: 60,
        goalDate: '2026-12-21',
      );
      final game = gameWith(pause: pause, totalXp: 50, careDays: 3);
      final synced = PauseService.sync(game, today);
      expect(synced.totalXp, 50);
      expect(synced.careDays, 3);
      expect(synced.levelProgress.level, game.levelProgress.level);
      final prefs = PauseSettings.fromPrefs(synced.preferences);
      expect(prefs.xpGranted, 0);
      // O registro do dia existe mesmo assim, sem marca de falha.
      expect(prefs.records[todayKey]?['instagram'], isNotNull);
    });

    test('sincronizar de novo no mesmo dia não credita duas vezes', () {
      final pause = settings(
        goalPercent: 20,
        goalMinutes: 900,
        averageMinutes: 1000,
        goalDate: '2026-12-21',
      );
      final game = gameWith(pause: pause, totalXp: 0);
      final once = PauseService.sync(game, today);
      expect(once.totalXp, PauseService.maxDailyPauseXp);
      final twice = PauseService.sync(once, today);
      expect(twice.totalXp, once.totalXp);
      expect(identical(twice, once), isTrue);
    });
  });

  group('registros materializados', () {
    test('sincronizar grava os registros do começo até hoje', () {
      final game = gameWith(pause: settings(start: '2026-12-19'));
      final synced = PauseService.sync(game, today);
      final prefs = PauseSettings.fromPrefs(synced.preferences);
      for (final date in [
        '2026-12-19',
        '2026-12-20',
        '2026-12-21',
        todayKey,
      ]) {
        expect(
          prefs.records[date]?['instagram'],
          PauseService.usageFor('instagram', date),
        );
      }
    });

    test('sem aplicativo escolhido, sincronizar não muda nada', () {
      final game = gameWith(pause: const PauseSettings());
      expect(identical(PauseService.sync(game, today), game), isTrue);
    });
  });

  group('integração com o dia do jogo', () {
    test('o XP da pausa entra no XP de hoje dentro do teto', () {
      final withPause = GameState(
        date: todayKey,
        missions: [mission('a', 30)],
        preferences: const {'pauseXpDate': todayKey, 'pauseXp': 20},
      );
      expect(withPause.xpToday, 50);

      final otherDay = GameState(
        date: todayKey,
        missions: [mission('a', 30)],
        preferences: const {'pauseXpDate': '2026-12-21', 'pauseXp': 20},
      );
      expect(otherDay.xpToday, 30);
    });

    test('dia só com XP da pausa também conta como dia de cuidado', () {
      final yesterday = GameState(
        date: '2026-12-21',
        missions: const [],
        careDays: 2,
        preferences: const {'pauseXpDate': '2026-12-21', 'pauseXp': 20},
      );
      final rolled = yesterday.rolloverTo(todayKey, const []);
      expect(rolled.careDays, 3);
      expect(rolled.history.first.xp, 20);
    });
  });

  group('escolha dos aplicativos', () {
    test('a primeira escolha marca o começo da observação', () {
      const empty = PauseSettings();
      final chosen = empty.withAppToggled('tiktok', true, todayKey);
      expect(chosen.selectedApps, ['tiktok']);
      expect(chosen.startDate, todayKey);
      final more = chosen.withAppToggled('instagram', true, '2026-12-23');
      expect(more.selectedApps, ['instagram', 'tiktok']);
      expect(more.startDate, todayKey);
    });
  });

  group('voz gentil da pausa', () {
    test('antes de nascer, a mensagem é narração sobre o ovo', () {
      final game = gameWith();
      final below = PauseService.gentleMessage(game: game, belowGoal: true);
      final above = PauseService.gentleMessage(game: game, belowGoal: false);
      expect(below, contains('ovo'));
      expect(above, contains('ovo'));
      expect(above, contains('não apaga nada'));
    });

    test('depois de nascer, usa as falas da forma atual', () {
      final hatched = GameState(
        date: todayKey,
        missions: const [],
        creatureName: 'Dormim',
        creatureStage: CreatureStage.filhote,
        petName: 'Nino',
        totalMissionsCompleted: 3,
      );
      final lines = profileOf(CreatureSpecies.dormim).linesFor(
        CreatureStage.filhote,
      );
      expect(
        PauseService.gentleMessage(game: hatched, belowGoal: true),
        lines.missionDone,
      );
      expect(
        PauseService.gentleMessage(game: hatched, belowGoal: false),
        lines.hardDay,
      );
    });
  });
}
