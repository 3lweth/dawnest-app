import 'package:dawnest/game_rules.dart';
import 'package:dawnest/notice_service.dart';
import 'package:flutter_test/flutter_test.dart';

PlannedMission mission(String id, String title, {bool complete = false}) =>
    PlannedMission(
      id: id,
      title: title,
      category: 'Cuidar de mim',
      xp: 20,
      completion: complete ? 1 : 0,
    );

GameState gameWith({
  List<PlannedMission> missions = const [],
  bool hatched = false,
  Map<String, Object?> preferences = const {},
}) => GameState(
  date: '2026-12-22',
  missions: missions,
  creatureName: 'Dormim',
  creatureStage: hatched ? CreatureStage.filhote : CreatureStage.ovo,
  petName: hatched ? 'Nino' : null,
  totalMissionsCompleted: hatched ? 3 : 0,
  preferences: preferences,
);

void main() {
  final day = DateTime(2026, 12, 22);

  group('horários do dia', () {
    test('o ritmo define quantos avisos nascem', () {
      expect(
        NoticeService.scheduleTimes(
          day,
          const NoticeSettings(rhythm: NoticeRhythm.leve),
        ),
        hasLength(2),
      );
      expect(
        NoticeService.scheduleTimes(
          day,
          const NoticeSettings(rhythm: NoticeRhythm.equilibrado),
        ),
        hasLength(4),
      );
      expect(
        NoticeService.scheduleTimes(
          day,
          const NoticeSettings(rhythm: NoticeRhythm.intenso),
        ),
        hasLength(6),
      );
    });

    test('avisos ficam entre 8h e 21h, em ordem', () {
      final times = NoticeService.scheduleTimes(
        day,
        const NoticeSettings(rhythm: NoticeRhythm.intenso),
      );
      for (final time in times) {
        expect(time.hour, greaterThanOrEqualTo(8));
        expect(time.hour, lessThanOrEqualTo(21));
      }
      for (var i = 1; i < times.length; i++) {
        expect(times[i].isAfter(times[i - 1]), isTrue);
      }
    });

    test('horário de silêncio derruba os avisos que cairiam nele', () {
      const settings = NoticeSettings(
        rhythm: NoticeRhythm.equilibrado,
        quietStartHour: 12,
        quietEndHour: 20,
      );
      final times = NoticeService.scheduleTimes(day, settings);
      expect(times, hasLength(1));
      for (final time in times) {
        expect(settings.isQuietHour(time.hour), isFalse);
      }
    });

    test('silêncio cobrindo a janela inteira zera os avisos', () {
      const settings = NoticeSettings(quietStartHour: 8, quietEndHour: 21);
      expect(NoticeService.scheduleTimes(day, settings), isEmpty);
    });
  });

  group('geração das mensagens', () {
    test('aviso sugere uma missão concreta ainda não concluída', () {
      final game = gameWith(
        missions: [
          mission('a', 'Beber água'),
          mission('b', 'Ler 10 páginas'),
          mission('c', 'Alongar', complete: true),
        ],
        hatched: true,
      );
      final notices = NoticeService.buildDailyNotices(
        game: game,
        settings: const NoticeSettings(),
        day: day,
      );
      expect(notices, hasLength(4));
      for (final notice in notices) {
        expect(notice.missionId, isIn(['a', 'b']));
        expect(notice.message, contains(notice.missionTitle!));
      }
    });

    test('antes de nascer, o aviso é narração sobre o ovo', () {
      final game = gameWith(missions: [mission('a', 'Beber água')]);
      final notices = NoticeService.buildDailyNotices(
        game: game,
        settings: const NoticeSettings(),
        day: day,
      );
      expect(notices.first.message, contains('ovo'));
      expect(notices.first.message, contains('Beber água'));
    });

    test('depois de nascer, a mensagem tem a voz da criatura', () {
      final game = gameWith(
        missions: [mission('a', 'Beber água')],
        hatched: true,
      );
      final notices = NoticeService.buildDailyNotices(
        game: game,
        settings: const NoticeSettings(),
        day: day,
      );
      // Dormim fala devagarinho, com reticências e sem pressa.
      expect(notices.first.message, startsWith('Devagarinho'));
      expect(notices.first.message, contains('Beber água'));
    });

    test('plano todo concluído vira um aviso de parabéns só', () {
      final game = gameWith(
        missions: [mission('a', 'Beber água', complete: true)],
        hatched: true,
      );
      final notices = NoticeService.buildDailyNotices(
        game: game,
        settings: const NoticeSettings(),
        day: day,
      );
      expect(notices, hasLength(1));
      expect(notices.single.isCongrats, isTrue);
      expect(notices.single.missionId, isNull);
    });

    test('sem plano, nenhum aviso nasce', () {
      final notices = NoticeService.buildDailyNotices(
        game: gameWith(),
        settings: const NoticeSettings(),
        day: day,
      );
      expect(notices, isEmpty);
    });
  });

  group('pendentes', () {
    final lateNight = DateTime(2026, 12, 22, 23, 30);
    final baseGame = gameWith(
      missions: [mission('a', 'Beber água'), mission('b', 'Ler 10 páginas')],
      hatched: true,
    );

    test('no fim do dia, os avisos do ritmo estão pendentes', () {
      final pending = NoticeService.pendingNotices(
        game: baseGame,
        settings: const NoticeSettings(),
        now: lateNight,
      );
      expect(pending, hasLength(4));
    });

    test('de manhã cedo, nenhum aviso venceu ainda', () {
      final pending = NoticeService.pendingNotices(
        game: baseGame,
        settings: const NoticeSettings(),
        now: DateTime(2026, 12, 22, 7, 0),
      );
      expect(pending, isEmpty);
    });

    test('avisos desligados não geram pendentes', () {
      final pending = NoticeService.pendingNotices(
        game: baseGame,
        settings: const NoticeSettings(enabled: false),
        now: lateNight,
      );
      expect(pending, isEmpty);
    });

    test('silenciar hoje zera os pendentes', () {
      final silenced = gameWith(
        missions: baseGame.missions,
        hatched: true,
        preferences: const {'noticeSilencedDate': '2026-12-22'},
      );
      final pending = NoticeService.pendingNotices(
        game: silenced,
        settings: const NoticeSettings(),
        now: lateNight,
      );
      expect(pending, isEmpty);
    });

    test('aviso resolvido sai da fila', () {
      final daily = NoticeService.buildDailyNotices(
        game: baseGame,
        settings: const NoticeSettings(),
        day: day,
      );
      final resolved = gameWith(
        missions: baseGame.missions,
        hatched: true,
        preferences: {
          'noticeDoneIds': [daily.first.id],
        },
      );
      final pending = NoticeService.pendingNotices(
        game: resolved,
        settings: const NoticeSettings(),
        now: lateNight,
      );
      expect(pending, hasLength(3));
      expect(pending.any((notice) => notice.id == daily.first.id), isFalse);
    });

    test('adiar esconde até a hora de reaparecer', () {
      final daily = NoticeService.buildDailyNotices(
        game: baseGame,
        settings: const NoticeSettings(),
        day: day,
      );
      final snoozedFuture = gameWith(
        missions: baseGame.missions,
        hatched: true,
        preferences: {
          'noticeSnoozed': {
            daily.first.id: lateNight
                .add(const Duration(hours: 1))
                .millisecondsSinceEpoch,
          },
        },
      );
      final hidden = NoticeService.pendingNotices(
        game: snoozedFuture,
        settings: const NoticeSettings(),
        now: lateNight,
      );
      expect(hidden.any((notice) => notice.id == daily.first.id), isFalse);

      final snoozedPast = gameWith(
        missions: baseGame.missions,
        hatched: true,
        preferences: {
          'noticeSnoozed': {
            daily.first.id: lateNight
                .subtract(const Duration(hours: 1))
                .millisecondsSinceEpoch,
          },
        },
      );
      final back = NoticeService.pendingNotices(
        game: snoozedPast,
        settings: const NoticeSettings(),
        now: lateNight,
      );
      expect(back.any((notice) => notice.id == daily.first.id), isTrue);
    });
  });
}
