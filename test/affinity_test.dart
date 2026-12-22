import 'package:dawnest/affinity.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionnaireAnswers answers({
  String reason = 'videos',
  List<String> activities = const [],
  Map<String, int> distribution = const {
    'criar': 20,
    'cuidar': 20,
    'mover': 20,
    'organizar': 10,
    'pausa': 15,
    'conectar': 15,
  },
  String obstacle = 'constancia',
  String feeling = 'orgulhoso',
  CreatureSpecies? tieBreaker,
}) {
  return QuestionnaireAnswers(
    reason: reason,
    activities: activities,
    xpDistribution: distribution,
    obstacle: obstacle,
    feeling: feeling,
    rhythm: 'equilibrado',
    phoneMoment: 'noite',
    tieBreaker: tieBreaker,
  );
}

void main() {
  test('respostas criativas indicam Lumí e classe criativa ou sábia', () {
    final result = calculateAffinity(
      answers(
        reason: 'aprender',
        activities: ['ler', 'criar', 'estudar'],
        distribution: const {
          'criar': 45,
          'cuidar': 20,
          'mover': 15,
          'organizar': 10,
          'pausa': 10,
        },
        obstacle: 'mente',
        feeling: 'inspirado',
      ),
    );
    expect(result.species, CreatureSpecies.lumi);
    expect(result.percentages.values.fold<int>(0, (a, b) => a + b), 100);
    expect(['sabio', 'bardo'], contains(result.suggestedClass.id));
  });

  test('autocuidado indica Naiá', () {
    final result = calculateAffinity(
      answers(
        reason: 'cuidar',
        activities: ['agua', 'respirar', 'descansar'],
        distribution: const {
          'criar': 15,
          'cuidar': 45,
          'mover': 15,
          'organizar': 15,
          'pausa': 10,
        },
        obstacle: 'ansiedade',
        feeling: 'calmo',
      ),
    );
    expect(result.species, CreatureSpecies.naia);
    expect(['cuidador', 'monge'], contains(result.suggestedClass.id));
  });

  test('movimento indica Brotim', () {
    final result = calculateAffinity(
      answers(
        reason: 'mover',
        activities: ['caminhar', 'exercicio', 'natureza'],
        distribution: const {
          'criar': 15,
          'cuidar': 20,
          'mover': 45,
          'organizar': 10,
          'pausa': 10,
        },
        obstacle: 'energia',
        feeling: 'energizado',
      ),
    );
    expect(result.species, CreatureSpecies.brotim);
    expect(['guerreiro', 'guardiao'], contains(result.suggestedClass.id));
  });

  test('sono e pausa digital indicam Dormim', () {
    final result = calculateAffinity(
      answers(
        reason: 'dormir',
        activities: ['dormir'],
        distribution: const {
          'criar': 10,
          'cuidar': 15,
          'mover': 10,
          'organizar': 10,
          'pausa': 45,
          'conectar': 10,
        },
        obstacle: 'noite',
        feeling: 'descansado',
      ),
    );
    expect(result.species, CreatureSpecies.dormim);
    expect(result.percentages.values.fold<int>(0, (a, b) => a + b), 100);
  });

  test('conexão com pessoas indica Brasim', () {
    final result = calculateAffinity(
      answers(
        reason: 'conectar',
        activities: ['pessoas'],
        distribution: const {
          'criar': 10,
          'cuidar': 15,
          'mover': 10,
          'organizar': 10,
          'pausa': 10,
          'conectar': 45,
        },
        obstacle: 'sozinho',
        feeling: 'conectado',
      ),
    );
    expect(result.species, CreatureSpecies.brasim);
    expect(result.percentages.values.fold<int>(0, (a, b) => a + b), 100);
  });

  test('organização indica Melim', () {
    final result = calculateAffinity(
      answers(
        reason: 'rotina',
        activities: ['organizar'],
        distribution: const {
          'criar': 10,
          'cuidar': 15,
          'mover': 10,
          'organizar': 45,
          'pausa': 10,
          'conectar': 10,
        },
        obstacle: 'bagunca',
        feeling: 'organizado',
      ),
    );
    expect(result.species, CreatureSpecies.melim);
    expect(result.percentages.values.fold<int>(0, (a, b) => a + b), 100);
  });

  test('desempate funciona com espécie nova no topo', () {
    final tied = calculateAffinity(
      answers(
        distribution: const {
          'criar': 10,
          'cuidar': 10,
          'mover': 10,
          'organizar': 10,
          'pausa': 30,
          'conectar': 30,
        },
      ),
    );
    expect(tied.needsTieBreaker, isTrue);
    expect(
      tied.tied,
      containsAll([CreatureSpecies.dormim, CreatureSpecies.brasim]),
    );
    final resolved = calculateAffinity(
      answers(
        distribution: const {
          'criar': 10,
          'cuidar': 10,
          'mover': 10,
          'organizar': 10,
          'pausa': 30,
          'conectar': 30,
        },
        tieBreaker: CreatureSpecies.brasim,
      ),
    );
    expect(resolved.species, CreatureSpecies.brasim);
  });

  test('empate pede cena final e desempate escolhe a espécie', () {
    final tied = calculateAffinity(answers());
    expect(tied.needsTieBreaker, isTrue);
    final resolved = calculateAffinity(
      answers(tieBreaker: CreatureSpecies.naia),
    );
    expect(resolved.species, CreatureSpecies.naia);
  });
}
