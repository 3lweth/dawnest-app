import 'package:dawnest/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('curva de nível', () {
    test('segue a fórmula aprovada', () {
      expect(LevelCurve.xpForNextLevel(1), 40);
      expect(LevelCurve.xpForNextLevel(5), 72);
      expect(LevelCurve.xpForNextLevel(9), 104);
      expect(LevelCurve.totalXpForLevel(10), 648);
      expect(LevelCurve.totalXpForLevel(25), 3168);
    });

    test('calcula nível e progresso pelo XP total', () {
      final progress = LevelCurve.progressForTotalXp(648);
      expect(progress.level, 10);
      expect(progress.xpInLevel, 0);
      expect(progress.xpForNextLevel, 112);
    });
  });

  group('plano de missões', () {
    test('plano de exemplo fecha 100 XP', () {
      expect(MissionRules.validatePlan(exampleMissions()), isEmpty);
    });

    test('rejeita plano que não fecha 100 XP', () {
      final missions = [...exampleMissions()];
      missions[0] = missions[0].copyWith(xp: 35);
      expect(MissionRules.validatePlan(missions), isNotEmpty);
    });

    test('XP parcial usa marcos de 25 por cento', () {
      expect(MissionRules.earnedXp(xp: 30, completion: 0.24), 0);
      expect(MissionRules.earnedXp(xp: 30, completion: 0.5), 15);
      expect(MissionRules.earnedXp(xp: 30, completion: 1), 30);
    });

    test('repetição rende 100, 50, 25 e depois zero', () {
      expect(MissionRules.earnedXp(xp: 40, completion: 1, repetitions: 0), 40);
      expect(MissionRules.earnedXp(xp: 40, completion: 1, repetitions: 1), 20);
      expect(MissionRules.earnedXp(xp: 40, completion: 1, repetitions: 2), 10);
      expect(MissionRules.earnedXp(xp: 40, completion: 1, repetitions: 3), 0);
    });

    test('limite diário nunca passa de 100 XP', () {
      expect(MissionRules.capDailyXp(alreadyEarned: 90, requested: 30), 10);
      var state = GameState(date: '2026-12-22', missions: exampleMissions());
      for (final mission in exampleMissions()) {
        state = state.toggleMission(mission.id);
      }
      expect(state.xpToday, 100);
      expect(state.totalXp, 100);
      expect(state.levelProgress.level, 3);
    });
  });

  group('estado do jogo', () {
    test('concluir e desfazer missão ajusta XP e Brilhos', () {
      var state = GameState(date: '2026-12-22', missions: exampleMissions());
      state = state.toggleMission('caminhar');
      expect(state.xpToday, 30);
      expect(state.brilhos, 3);
      state = state.toggleMission('caminhar');
      expect(state.xpToday, 0);
      expect(state.totalXp, 0);
      expect(state.brilhos, 0);
    });

    test('troca de emergência só uma vez e não troca missão concluída', () {
      var state = GameState(date: '2026-12-22', missions: exampleMissions());
      state = state.emergencySwap(
        missionId: 'ler',
        replacement: const PlannedMission(
          id: 'desenhar',
          title: 'Desenhar por 15 minutos',
          category: 'Criar e aprender',
          xp: 25,
        ),
      );
      expect(state.missions[1].title, 'Desenhar por 15 minutos');
      expect(
        () => state.emergencySwap(
          missionId: 'caminhar',
          replacement: const PlannedMission(
            id: 'x',
            title: 'X',
            category: 'Mover e sair',
            xp: 30,
          ),
        ),
        throwsStateError,
      );

      final done = GameState(
        date: '2026-12-22',
        missions: exampleMissions(),
      ).toggleMission('ler');
      expect(
        () => done.emergencySwap(
          missionId: 'ler',
          replacement: const PlannedMission(
            id: 'x',
            title: 'X',
            category: 'Criar e aprender',
            xp: 25,
          ),
        ),
        throwsStateError,
      );
    });

    test('virada de dia guarda histórico, dia de cuidado e limpa missões', () {
      var state = GameState(date: '2026-12-22', missions: exampleMissions());
      state = state.toggleMission('caminhar');
      final next = state.rolloverTo('2026-12-23', exampleMissions());
      expect(next.date, '2026-12-23');
      expect(next.xpToday, 0);
      expect(next.totalXp, 30);
      expect(next.careDays, 1);
      expect(next.history.single.xp, 30);
      expect(next.emergencySwapUsed, isFalse);
    });

    test('JSON preserva progresso', () {
      var state = GameState(date: '2026-12-22', missions: exampleMissions());
      state = state.toggleMission('ler');
      final restored = GameState.decode(state.encode());
      expect(restored.xpToday, 25);
      expect(restored.totalXp, 25);
      expect(restored.missions[1].isComplete, isTrue);
    });
  });

  group('missões criadas pelo jogador (etapa 4)', () {
    MissionTemplate template({
      String id = 'ler-diario',
      Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7},
      int xp = 20,
    }) => MissionTemplate(
      id: id,
      title: 'Ler por 15 minutos',
      category: 'Criar e aprender',
      iconId: 'criar-livro',
      xp: xp,
      weekdays: weekdays,
      goal: '15 minutos',
    );

    test('modelo gera plano no dia marcado e não gera nos outros', () {
      final templates = [
        template(weekdays: {2, 4}),
      ]; // terça e quinta
      expect(planForWeekday(templates, 2), hasLength(1));
      expect(planForWeekday(templates, 4), hasLength(1));
      expect(planForWeekday(templates, 1), isEmpty);
      expect(planForWeekday(templates, 7), isEmpty);
      final planned = planForWeekday(templates, 2).single;
      expect(planned.title, 'Ler por 15 minutos');
      expect(planned.xp, 20);
      expect(planned.iconId, 'criar-livro');
      expect(planned.goal, '15 minutos');
    });

    test('totais por dia da semana somam só os modelos do dia', () {
      final templates = [
        template(id: 'a', weekdays: {1, 2, 3, 4, 5, 6, 7}, xp: 20),
        template(id: 'b', weekdays: {1, 2, 3, 4, 5}, xp: 30),
        template(id: 'c', weekdays: {6}, xp: 40),
      ];
      final totals = weeklyXpTotals(templates);
      expect(totals[1], 50); // segunda: a + b
      expect(totals[6], 60); // sábado: a + c
      expect(totals[7], 20); // domingo: só a
      expect(weeklyPlanWarnings(templates), isEmpty);
    });

    test('aviso gentil quando um dia passa de 100 XP ou de 8 missões', () {
      final templates = [
        template(id: 'a', weekdays: {3}, xp: 40),
        template(id: 'b', weekdays: {3}, xp: 40),
        template(id: 'c', weekdays: {3}, xp: 40),
      ];
      final warnings = weeklyPlanWarnings(templates);
      expect(warnings, hasLength(1));
      expect(warnings.single, contains('quarta'));
      expect(warnings.single, contains('120 XP'));
    });

    test('XP do plano de modelos respeita o teto de 100 no dia', () {
      final templates = [
        template(id: 'a', xp: 40),
        template(id: 'b', xp: 40),
        template(id: 'c', xp: 40),
      ];
      // 2026-12-22 é terça-feira (weekday 2).
      var state = GameState(
        date: '2026-12-22',
        missions: planForWeekday(templates, 2),
        templates: templates,
      );
      for (final mission in [...state.missions]) {
        state = state.toggleMission(mission.id);
      }
      expect(state.xpToday, 100);
      expect(state.totalXp, 100);
    });

    test('progresso parcial anda em marcos de 25 por cento', () {
      var state = GameState(
        date: '2026-12-22',
        missions: planForWeekday([template(xp: 40)], 2),
      );
      state = state.advanceMission('ler-diario');
      expect(state.xpToday, 10);
      state = state.advanceMission('ler-diario');
      expect(state.xpToday, 20);
      state = state.advanceMission('ler-diario');
      state = state.advanceMission('ler-diario');
      expect(state.missions.single.isComplete, isTrue);
      expect(state.xpToday, 40);
    });

    test('repetição no mesmo dia rende 100, 50, 25 e depois zero', () {
      var state = GameState(
        date: '2026-12-22',
        missions: planForWeekday([template(xp: 40)], 2),
      );
      state = state.toggleMission('ler-diario');
      expect(state.xpToday, 40);
      state = state.repeatMission('ler-diario');
      expect(state.xpToday, 40);
      expect(state.missions.single.repetitions, 1);
      state = state.toggleMission('ler-diario');
      expect(state.xpToday, 60); // 40 + 50% de 40
      state = state.repeatMission('ler-diario');
      state = state.toggleMission('ler-diario');
      expect(state.xpToday, 70); // + 25% de 40
      state = state.repeatMission('ler-diario');
      state = state.toggleMission('ler-diario');
      expect(state.xpToday, 70); // quarta vez não rende
    });

    test('JSON preserva modelos com dias, ícone e meta', () {
      final state = GameState(
        date: '2026-12-22',
        missions: const [],
        templates: [
          template(weekdays: {1, 3, 5}),
        ],
      );
      final restored = GameState.decode(state.encode());
      expect(restored.templates, hasLength(1));
      expect(restored.templates.single.weekdays, {1, 3, 5});
      expect(restored.templates.single.iconId, 'criar-livro');
      expect(restored.templates.single.goal, '15 minutos');
    });

    test('save antigo sem modelos carrega com lista vazia', () {
      const legacy =
          '{"date":"2026-12-22","missions":[],"totalXp":0,"brilhos":0,'
          '"careDays":0,"history":[],"emergencySwapUsed":false,'
          '"characterName":"Guardião do ninho","className":null,'
          '"creatureName":"Lumí","preferences":{}}';
      final restored = GameState.decode(legacy);
      expect(restored.templates, isEmpty);
      expect(restored.creatureName, 'Lumí');
    });

    test('sincronizar plano preserva progresso e aplica edição do modelo', () {
      var state = GameState(
        date: '2026-12-22', // terça
        missions: planForWeekday([template()], 2),
        templates: [template()],
      );
      state = state.toggleMission('ler-diario');
      expect(state.xpToday, 20);
      final edited = template(xp: 30);
      final synced = state.copyWith(templates: [edited]).syncTodayPlan();
      expect(synced.missions.single.isComplete, isTrue);
      expect(synced.missions.single.xp, 30);
      expect(synced.xpToday, 30);
      // Tirando a terça dos dias, a missão já concluída fica até o fim do
      // dia com o XP travado, como manda a regra da troca de emergência.
      final removed = state
          .copyWith(
            templates: [
              template(weekdays: {1}),
            ],
          )
          .syncTodayPlan();
      expect(removed.missions, hasLength(1));
      expect(removed.missions.single.isComplete, isTrue);
      expect(removed.xpToday, 20);
    });

    test('troca de emergência usa outra missão do jogador', () {
      final templates = [
        template(id: 'a', weekdays: {2}),
        template(id: 'b', weekdays: {6}),
      ];
      var state = GameState(
        date: '2026-12-22',
        missions: planForWeekday(templates, 2),
        templates: templates,
      );
      state = state.emergencySwap(
        missionId: 'a',
        replacement: templates[1].toPlannedMission(),
      );
      expect(state.missions.single.id, 'b');
      expect(state.missions.single.xp, 20); // mantém o XP da trocada
      expect(state.emergencySwapUsed, isTrue);
    });
  });

  group('nascimento, evoluções e névoa (etapa 5)', () {
    GameState base() =>
        GameState(date: '2026-12-22', missions: exampleMissions());

    test('conclusões acumulam no contador da jornada', () {
      var state = base();
      expect(state.totalMissionsCompleted, 0);
      state = state.toggleMission('caminhar');
      expect(state.totalMissionsCompleted, 1);
      // Desfazer não tira o que já foi vivido.
      state = state.toggleMission('caminhar');
      expect(state.totalMissionsCompleted, 1);
      // Progresso parcial não conta; concluir conta.
      state = state.advanceMission('ler');
      expect(state.totalMissionsCompleted, 1);
      state = state
          .advanceMission('ler')
          .advanceMission('ler')
          .advanceMission('ler');
      expect(state.totalMissionsCompleted, 2);
    });

    test('ovo fica pronto para nascer nas três primeiras missões', () {
      var state = base()
          .toggleMission('caminhar')
          .toggleMission('ler')
          .toggleMission('organizar');
      expect(state.totalMissionsCompleted, 3);
      expect(state.readyToHatch, isTrue);
      expect(state.hatched, isFalse);
    });

    test('nascimento exige nome de 1 a 16 caracteres e guarda a forma', () {
      final ready = base()
          .toggleMission('caminhar')
          .toggleMission('ler')
          .toggleMission('organizar');
      expect(() => ready.hatch(''), throwsArgumentError);
      expect(() => ready.hatch('   '), throwsArgumentError);
      expect(() => ready.hatch('NomeMuitoCompridoDemais'), throwsArgumentError);
      final born = ready.hatch('  Bolinha  ');
      expect(born.petName, 'Bolinha');
      expect(born.creatureStage, CreatureStage.filhote);
      expect(born.hatched, isTrue);
      expect(born.readyToHatch, isFalse);
    });

    test('JSON preserva nascimento e save antigo ganha os padrões', () {
      final born = base()
          .toggleMission('caminhar')
          .toggleMission('ler')
          .toggleMission('organizar')
          .hatch('Luna');
      final restored = GameState.decode(born.encode());
      expect(restored.totalMissionsCompleted, 3);
      expect(restored.creatureStage, CreatureStage.filhote);
      expect(restored.petName, 'Luna');

      final oldJson = born.toJson()
        ..remove('totalMissionsCompleted')
        ..remove('creatureStage')
        ..remove('petName');
      final migrated = GameState.fromJson(Map<String, dynamic>.from(oldJson));
      expect(migrated.totalMissionsCompleted, 0);
      expect(migrated.creatureStage, CreatureStage.ovo);
      expect(migrated.petName, isNull);
    });

    test('forma muda no nível 10 e no nível 25, um passo por vez', () {
      final baby = GameState(
        date: '2026-12-22',
        missions: const [],
        totalXp: LevelCurve.totalXpForLevel(10),
        creatureStage: CreatureStage.filhote,
        petName: 'Luna',
      );
      expect(baby.levelProgress.level, 10);
      expect(baby.pendingEvolution, CreatureStage.jovem);
      final young = baby.evolve();
      expect(young.creatureStage, CreatureStage.jovem);
      expect(young.pendingEvolution, isNull);

      final almostGuardian = young.copyWith(
        totalXp: LevelCurve.totalXpForLevel(25),
      );
      expect(almostGuardian.levelProgress.level, 25);
      expect(almostGuardian.pendingEvolution, CreatureStage.guardia);
      final guardian = almostGuardian.evolve();
      expect(guardian.creatureStage, CreatureStage.guardia);
      expect(guardian.pendingEvolution, isNull);

      // Mesmo com XP de sobra, o ovo não pula o nascimento.
      final egg = GameState(
        date: '2026-12-22',
        missions: const [],
        totalXp: LevelCurve.totalXpForLevel(25),
      );
      expect(egg.pendingEvolution, isNull);
    });

    test('névoa clareia com o progresso e nunca passa do começo', () {
      final start = base();
      // Véu claro e discreto: no pior momento, antes do nascimento, a
      // opacidade máxima nas bordas é 0.25.
      expect(start.nestFogOpacity, lessThanOrEqualTo(0.25));
      final afterOne = start.toggleMission('caminhar');
      final afterThree = afterOne
          .toggleMission('ler')
          .toggleMission('organizar');
      expect(afterOne.nestFogOpacity, lessThan(start.nestFogOpacity));
      expect(afterThree.nestFogOpacity, lessThan(afterOne.nestFogOpacity));
      final born = afterThree.hatch('Luna');
      expect(born.nestFogOpacity, lessThan(start.nestFogOpacity));
      final guardian = born.copyWith(
        totalXp: LevelCurve.totalXpForLevel(25),
        creatureStage: CreatureStage.guardia,
      );
      expect(guardian.nestFogOpacity, lessThan(born.nestFogOpacity));
      // Um dia seguinte zerado não escurece além da base da jornada.
      final nextDay = born.rolloverTo('2026-12-23', exampleMissions());
      expect(nextDay.nestFogOpacity, lessThan(start.nestFogOpacity));
    });
  });
}
