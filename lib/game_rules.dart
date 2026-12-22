import 'dart:convert';
import 'dart:math' as math;

class LevelCurve {
  static int xpForNextLevel(int level) {
    if (level < 1) throw ArgumentError.value(level, 'level');
    if (level <= 50) return 40 + 8 * (level - 1);
    return xpForNextLevel(50) + 4 * (level - 50);
  }

  static int totalXpForLevel(int level) {
    var total = 0;
    for (var current = 1; current < level; current++) {
      total += xpForNextLevel(current);
    }
    return total;
  }

  static LevelProgress progressForTotalXp(int totalXp) {
    var level = 1;
    var remaining = math.max(0, totalXp);
    while (remaining >= xpForNextLevel(level)) {
      remaining -= xpForNextLevel(level);
      level++;
    }
    return LevelProgress(
      level: level,
      xpInLevel: remaining,
      xpForNextLevel: xpForNextLevel(level),
      totalXp: math.max(0, totalXp),
    );
  }
}

class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
    required this.totalXp,
  });

  final int level;
  final int xpInLevel;
  final int xpForNextLevel;
  final int totalXp;

  double get fraction => xpForNextLevel == 0 ? 0 : xpInLevel / xpForNextLevel;
}

class PlannedMission {
  const PlannedMission({
    required this.id,
    required this.title,
    required this.category,
    required this.xp,
    this.completion = 0,
    this.repetitions = 0,
    this.iconId = '',
    this.bankedXp = 0,
    this.goal = '',
  });

  final String id;
  final String title;
  final String category;
  final int xp;
  final double completion;
  final int repetitions;

  /// Ícone pixelado escolhido pelo jogador (vazio nas missões antigas).
  final String iconId;

  /// XP já garantido por repetições concluídas hoje, antes da rodada atual.
  final int bankedXp;

  /// Meta ou duração opcional vinda do modelo, só para exibição.
  final String goal;

  bool get isComplete => completion >= 1;
  int get earnedXp =>
      bankedXp +
      MissionRules.earnedXp(
        xp: xp,
        completion: completion,
        repetitions: repetitions,
      );

  PlannedMission copyWith({
    int? xp,
    double? completion,
    int? repetitions,
    String? title,
    String? category,
    String? iconId,
    int? bankedXp,
    String? goal,
  }) {
    return PlannedMission(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      xp: xp ?? this.xp,
      completion: completion ?? this.completion,
      repetitions: repetitions ?? this.repetitions,
      iconId: iconId ?? this.iconId,
      bankedXp: bankedXp ?? this.bankedXp,
      goal: goal ?? this.goal,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'xp': xp,
    'completion': completion,
    'repetitions': repetitions,
    'iconId': iconId,
    'bankedXp': bankedXp,
    'goal': goal,
  };

  factory PlannedMission.fromJson(Map<String, dynamic> json) => PlannedMission(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    xp: (json['xp'] as num).toInt(),
    completion: (json['completion'] as num?)?.toDouble() ?? 0,
    repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
    iconId: json['iconId'] as String? ?? '',
    bankedXp: (json['bankedXp'] as num?)?.toInt() ?? 0,
    goal: json['goal'] as String? ?? '',
  );
}

/// Missão criada pelo jogador: modelo com recorrência semanal que gera
/// as missões do plano de cada dia.
class MissionTemplate {
  const MissionTemplate({
    required this.id,
    required this.title,
    required this.category,
    required this.iconId,
    required this.xp,
    required this.weekdays,
    this.goal = '',
  });

  final String id;
  final String title;

  /// Rótulo da categoria, por exemplo "Criar e aprender".
  final String category;
  final String iconId;
  final int xp;

  /// Dias da semana marcados, segunda = 1 até domingo = 7.
  final Set<int> weekdays;

  /// Meta ou duração opcional em texto curto.
  final String goal;

  bool occursOn(int weekday) => weekdays.contains(weekday);

  PlannedMission toPlannedMission() => PlannedMission(
    id: id,
    title: title,
    category: category,
    xp: xp,
    iconId: iconId,
    goal: goal,
  );

  MissionTemplate copyWith({
    String? title,
    String? category,
    String? iconId,
    int? xp,
    Set<int>? weekdays,
    String? goal,
  }) {
    return MissionTemplate(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      iconId: iconId ?? this.iconId,
      xp: xp ?? this.xp,
      weekdays: weekdays ?? this.weekdays,
      goal: goal ?? this.goal,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'iconId': iconId,
    'xp': xp,
    'weekdays': weekdays.toList()..sort(),
    'goal': goal,
  };

  factory MissionTemplate.fromJson(Map<String, dynamic> json) =>
      MissionTemplate(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        iconId: json['iconId'] as String? ?? '',
        xp: (json['xp'] as num).toInt(),
        weekdays: ((json['weekdays'] as List<dynamic>?) ?? const [])
            .map((day) => (day as num).toInt())
            .where((day) => day >= 1 && day <= 7)
            .toSet(),
        goal: json['goal'] as String? ?? '',
      );
}

/// Monta o plano de um dia da semana a partir dos modelos do jogador.
List<PlannedMission> planForWeekday(
  List<MissionTemplate> templates,
  int weekday,
) => [
  for (final template in templates)
    if (template.occursOn(weekday)) template.toPlannedMission(),
];

/// Total de XP planejado em cada dia da semana, segunda = 1 até domingo = 7.
Map<int, int> weeklyXpTotals(List<MissionTemplate> templates) => {
  for (var day = 1; day <= 7; day++)
    day: templates
        .where((template) => template.occursOn(day))
        .fold<int>(0, (sum, template) => sum + template.xp),
};

/// Quantidade de missões planejadas em cada dia da semana.
Map<int, int> weeklyMissionCounts(List<MissionTemplate> templates) => {
  for (var day = 1; day <= 7; day++)
    day: templates.where((template) => template.occursOn(day)).length,
};

/// Avisos gentis sobre os dias da semana, sem bloquear nada.
List<String> weeklyPlanWarnings(List<MissionTemplate> templates) {
  const dayNames = [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];
  final totals = weeklyXpTotals(templates);
  final counts = weeklyMissionCounts(templates);
  final warnings = <String>[];
  for (var day = 1; day <= 7; day++) {
    if (totals[day]! > MissionRules.dailyXpLimit) {
      warnings.add(
        '${dayNames[day - 1]} passa de ${MissionRules.dailyXpLimit} XP '
        '(${totals[day]} XP). O ganho do dia continua limitado a '
        '${MissionRules.dailyXpLimit} XP.',
      );
    }
    if (counts[day]! > MissionRules.maxMissions) {
      warnings.add(
        '${dayNames[day - 1]} tem ${counts[day]} missões. '
        'Que tal espalhar algumas para outros dias?',
      );
    }
  }
  return warnings;
}

class MissionRules {
  static const dailyXpLimit = 100;
  static const minMissions = 3;
  static const maxMissions = 8;
  static const minMissionXp = 5;
  static const maxMissionXp = 40;
  static const xpStep = 5;

  static List<String> validatePlan(List<PlannedMission> missions) {
    final errors = <String>[];
    if (missions.length < minMissions || missions.length > maxMissions) {
      errors.add('Escolha de $minMissions a $maxMissions missões.');
    }
    final total = missions.fold<int>(0, (sum, mission) => sum + mission.xp);
    if (total != dailyXpLimit) {
      errors.add('O plano precisa fechar exatamente $dailyXpLimit XP.');
    }
    for (final mission in missions) {
      if (mission.xp < minMissionXp || mission.xp > maxMissionXp) {
        errors.add(
          '${mission.title} precisa valer de $minMissionXp a $maxMissionXp XP.',
        );
      }
      if (mission.xp % xpStep != 0) {
        errors.add('${mission.title} precisa usar passos de $xpStep XP.');
      }
    }
    return errors;
  }

  static double repetitionMultiplier(int repetitions) {
    if (repetitions <= 0) return 1;
    if (repetitions == 1) return 0.5;
    if (repetitions == 2) return 0.25;
    return 0;
  }

  static int earnedXp({
    required int xp,
    required double completion,
    int repetitions = 0,
  }) {
    final boundedCompletion = completion.clamp(0, 1).toDouble();
    final milestone = (boundedCompletion * 4).floor() / 4;
    return (xp * milestone * repetitionMultiplier(repetitions)).floor();
  }

  static int capDailyXp({required int alreadyEarned, required int requested}) {
    final remaining = math.max(0, dailyXpLimit - alreadyEarned);
    return math.min(math.max(0, requested), remaining);
  }

  static int brilhosForMission(int earnedXp) =>
      earnedXp <= 0 ? 0 : math.max(1, earnedXp ~/ 10);
}

class DayRecord {
  const DayRecord({
    required this.date,
    required this.xp,
    required this.brilhos,
    required this.missionsDone,
  });

  final String date;
  final int xp;
  final int brilhos;
  final int missionsDone;

  Map<String, Object?> toJson() => {
    'date': date,
    'xp': xp,
    'brilhos': brilhos,
    'missionsDone': missionsDone,
  };

  factory DayRecord.fromJson(Map<String, dynamic> json) => DayRecord(
    date: json['date'] as String,
    xp: (json['xp'] as num).toInt(),
    brilhos: (json['brilhos'] as num).toInt(),
    missionsDone: (json['missionsDone'] as num).toInt(),
  );
}

/// Forma atual do Nidin do jogador: 'ovo', 'filhote', 'jovem' ou 'guardia'.
class CreatureStage {
  static const ovo = 'ovo';
  static const filhote = 'filhote';
  static const jovem = 'jovem';
  static const guardia = 'guardia';

  /// Missões concluídas (no total) para o ovo nascer.
  static const missionsToHatch = 3;
  static const levelToYoung = 10;
  static const levelToGuardian = 25;
}

class GameState {
  const GameState({
    required this.date,
    required this.missions,
    this.totalXp = 0,
    this.brilhos = 0,
    this.careDays = 0,
    this.history = const [],
    this.emergencySwapUsed = false,
    this.characterName = 'Guardião do ninho',
    this.className,
    this.creatureName,
    this.preferences = const {},
    this.templates = const [],
    this.totalMissionsCompleted = 0,
    this.creatureStage = CreatureStage.ovo,
    this.petName,
  });

  final String date;
  final List<PlannedMission> missions;

  /// Missões criadas pelo jogador, com recorrência semanal (etapa 4).
  final List<MissionTemplate> templates;
  final int totalXp;
  final int brilhos;
  final int careDays;
  final List<DayRecord> history;
  final bool emergencySwapUsed;
  final String characterName;
  final String? className;
  final String? creatureName;
  final Map<String, Object?> preferences;

  /// Missões concluídas acumuladas na jornada inteira (etapa 5).
  /// É este contador que faz o ovo nascer, nas 3 primeiras.
  final int totalMissionsCompleted;

  /// Forma atual do Nidin: ver [CreatureStage].
  final String creatureStage;

  /// Nome que o jogador escolheu para o Nidin no nascimento.
  final String? petName;

  bool get hatched => creatureStage != CreatureStage.ovo;

  bool get readyToHatch =>
      !hatched && totalMissionsCompleted >= CreatureStage.missionsToHatch;

  /// Próxima forma esperando celebração, ou null se está tudo em dia.
  String? get pendingEvolution {
    final level = levelProgress.level;
    if (creatureStage == CreatureStage.filhote &&
        level >= CreatureStage.levelToYoung) {
      return CreatureStage.jovem;
    }
    if (creatureStage == CreatureStage.jovem &&
        level >= CreatureStage.levelToGuardian) {
      return CreatureStage.guardia;
    }
    return null;
  }

  /// Opacidade máxima do véu da Névoa do Feed no ninho (só nas bordas
  /// da cena; o centro fica transparente). A base depende só do
  /// progresso acumulado da jornada, então nunca escurece de um dia
  /// para o outro; o XP de hoje só clareia um pouquinho mais. O teto é
  /// 0.25, no pior momento, antes do nascimento.
  double get nestFogOpacity {
    final double base;
    if (creatureStage == CreatureStage.ovo) {
      final p = (totalMissionsCompleted / CreatureStage.missionsToHatch).clamp(
        0.0,
        1.0,
      );
      base = 0.25 - 0.15 * p;
    } else if (creatureStage == CreatureStage.filhote) {
      final p = ((levelProgress.level - 1) / 9).clamp(0.0, 1.0);
      base = 0.15 - 0.09 * p;
    } else if (creatureStage == CreatureStage.jovem) {
      final p = ((levelProgress.level - CreatureStage.levelToYoung) / 15).clamp(
        0.0,
        1.0,
      );
      base = 0.08 - 0.04 * p;
    } else {
      base = 0.03;
    }
    return (base - xpToday / 100 * 0.03).clamp(0.0, 0.25).toDouble();
  }

  /// Faz o ovo nascer com o nome que o jogador escolheu (até 16 letras).
  GameState hatch(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 16) {
      throw ArgumentError.value(
        name,
        'name',
        'O nome do Nidin precisa ter de 1 a 16 caracteres.',
      );
    }
    if (hatched) return this;
    return copyWith(creatureStage: CreatureStage.filhote, petName: trimmed);
  }

  /// Aplica a evolução que estiver pendente (uma forma por vez).
  GameState evolve() {
    final next = pendingEvolution;
    if (next == null) return this;
    return copyWith(creatureStage: next);
  }

  /// XP de hoje: missões mais o XP da pausa digital já creditado hoje
  /// (etapa 7, guardado nas preferências pelo PauseService). Os dois
  /// dividem o mesmo teto de [MissionRules.dailyXpLimit] por dia, e
  /// qualquer XP no dia conta como dia de cuidado no rollover.
  int get xpToday {
    final missionsXp = missions.fold<int>(
      0,
      (sum, mission) => sum + mission.earnedXp,
    );
    final pauseXp = preferences['pauseXpDate'] == date
        ? (preferences['pauseXp'] as num?)?.toInt() ?? 0
        : 0;
    return (missionsXp + pauseXp).clamp(0, MissionRules.dailyXpLimit);
  }
  int get missionsDone =>
      missions.where((mission) => mission.isComplete).length;
  LevelProgress get levelProgress => LevelCurve.progressForTotalXp(totalXp);

  GameState copyWith({
    String? date,
    List<PlannedMission>? missions,
    int? totalXp,
    int? brilhos,
    int? careDays,
    List<DayRecord>? history,
    bool? emergencySwapUsed,
    String? characterName,
    String? className,
    String? creatureName,
    Map<String, Object?>? preferences,
    List<MissionTemplate>? templates,
    int? totalMissionsCompleted,
    String? creatureStage,
    String? petName,
  }) {
    return GameState(
      date: date ?? this.date,
      missions: missions ?? this.missions,
      totalXp: totalXp ?? this.totalXp,
      brilhos: brilhos ?? this.brilhos,
      careDays: careDays ?? this.careDays,
      history: history ?? this.history,
      emergencySwapUsed: emergencySwapUsed ?? this.emergencySwapUsed,
      characterName: characterName ?? this.characterName,
      className: className ?? this.className,
      creatureName: creatureName ?? this.creatureName,
      preferences: preferences ?? this.preferences,
      templates: templates ?? this.templates,
      totalMissionsCompleted:
          totalMissionsCompleted ?? this.totalMissionsCompleted,
      creatureStage: creatureStage ?? this.creatureStage,
      petName: petName ?? this.petName,
    );
  }

  int get _brilhosFromMissions => missions.fold<int>(
    0,
    (sum, mission) => sum + MissionRules.brilhosForMission(mission.earnedXp),
  );

  /// Aplica uma nova lista de missões ajustando XP total e Brilhos pelo delta.
  GameState _withMissions(List<PlannedMission> updated) {
    final beforeXp = xpToday;
    final beforeBrilhos = _brilhosFromMissions;
    final draft = copyWith(missions: updated);
    final afterBrilhos = updated.fold<int>(
      0,
      (sum, mission) => sum + MissionRules.brilhosForMission(mission.earnedXp),
    );
    // Cada missão que cruza para "concluída" alimenta o contador da
    // jornada, que faz o ovo nascer e mede o cuidado acumulado.
    final beforeById = {for (final mission in missions) mission.id: mission};
    var completions = totalMissionsCompleted;
    for (final mission in updated) {
      final before = beforeById[mission.id];
      if (before != null && !before.isComplete && mission.isComplete) {
        completions++;
      }
    }
    return draft.copyWith(
      totalXp: math.max(0, totalXp + draft.xpToday - beforeXp),
      brilhos: math.max(0, brilhos + afterBrilhos - beforeBrilhos),
      totalMissionsCompleted: completions,
    );
  }

  GameState toggleMission(String id) {
    return _withMissions([
      for (final mission in missions)
        if (mission.id == id)
          mission.copyWith(completion: mission.isComplete ? 0 : 1)
        else
          mission,
    ]);
  }

  /// Avança o progresso parcial em marcos de 25% até concluir.
  GameState advanceMission(String id) {
    return _withMissions([
      for (final mission in missions)
        if (mission.id == id)
          mission.copyWith(
            completion: math.min(1, mission.completion + 0.25).toDouble(),
          )
        else
          mission,
    ]);
  }

  /// Repete uma missão já concluída hoje: o XP dela entra no cofre do dia
  /// e a nova rodada rende 50%, depois 25%, depois zero.
  GameState repeatMission(String id) {
    return _withMissions([
      for (final mission in missions)
        if (mission.id == id && mission.isComplete)
          mission.copyWith(
            bankedXp:
                mission.bankedXp +
                MissionRules.earnedXp(
                  xp: mission.xp,
                  completion: mission.completion,
                  repetitions: mission.repetitions,
                ),
            repetitions: mission.repetitions + 1,
            completion: 0,
          )
        else
          mission,
    ]);
  }

  /// Reconstrói o plano de hoje a partir dos modelos, preservando o
  /// progresso das missões que continuam no plano.
  GameState syncTodayPlan() {
    final weekday = DateTime.parse(date).weekday;
    final fresh = planForWeekday(templates, weekday);
    final byId = {for (final mission in missions) mission.id: mission};
    final synced = [
      for (final planned in fresh)
        if (byId.containsKey(planned.id))
          planned.copyWith(
            xp: planned.xp,
            completion: byId[planned.id]!.completion,
            repetitions: byId[planned.id]!.repetitions,
            bankedXp: byId[planned.id]!.bankedXp,
          )
        else
          planned,
    ];
    // Missões fora do plano de hoje que já renderam algo (por exemplo, uma
    // troca de emergência) ficam até o fim do dia.
    for (final mission in missions) {
      if (!synced.any((item) => item.id == mission.id) &&
          mission.earnedXp > 0) {
        synced.add(mission);
      }
    }
    return _withMissions(synced);
  }

  GameState emergencySwap({
    required String missionId,
    required PlannedMission replacement,
  }) {
    if (emergencySwapUsed) {
      throw StateError('A troca de emergência de hoje já foi usada.');
    }
    final index = missions.indexWhere((mission) => mission.id == missionId);
    if (index < 0) throw ArgumentError.value(missionId, 'missionId');
    if (missions[index].isComplete) {
      throw StateError('Missão concluída fica travada.');
    }
    final updated = [...missions];
    updated[index] = replacement.copyWith(
      xp: missions[index].xp,
      completion: 0,
      repetitions: 0,
      bankedXp: 0,
    );
    // A troca mantém o XP da missão substituída, então o total do dia não
    // muda. Planos vindos dos modelos do jogador não precisam fechar 100 XP.
    return copyWith(missions: updated, emergencySwapUsed: true);
  }

  GameState rolloverTo(String today, List<PlannedMission> freshMissions) {
    if (date == today) return this;
    final record = DayRecord(
      date: date,
      xp: xpToday,
      brilhos: missions.fold<int>(
        0,
        (sum, mission) =>
            sum + MissionRules.brilhosForMission(mission.earnedXp),
      ),
      missionsDone: missionsDone,
    );
    final updatedHistory = [record, ...history].take(14).toList();
    return copyWith(
      date: today,
      missions: freshMissions,
      careDays: careDays + (xpToday > 0 ? 1 : 0),
      history: updatedHistory,
      emergencySwapUsed: false,
    );
  }

  Map<String, Object?> toJson() => {
    'date': date,
    'missions': missions.map((mission) => mission.toJson()).toList(),
    'totalXp': totalXp,
    'brilhos': brilhos,
    'careDays': careDays,
    'history': history.map((record) => record.toJson()).toList(),
    'emergencySwapUsed': emergencySwapUsed,
    'characterName': characterName,
    'className': className,
    'creatureName': creatureName,
    'preferences': preferences,
    'templates': templates.map((template) => template.toJson()).toList(),
    'totalMissionsCompleted': totalMissionsCompleted,
    'creatureStage': creatureStage,
    'petName': petName,
  };

  factory GameState.fromJson(Map<String, dynamic> json) => GameState(
    date: json['date'] as String,
    missions: (json['missions'] as List<dynamic>)
        .map(
          (item) =>
              PlannedMission.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
    totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
    brilhos: (json['brilhos'] as num?)?.toInt() ?? 0,
    careDays: (json['careDays'] as num?)?.toInt() ?? 0,
    history: ((json['history'] as List<dynamic>?) ?? [])
        .map(
          (item) => DayRecord.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
    emergencySwapUsed: json['emergencySwapUsed'] as bool? ?? false,
    characterName: json['characterName'] as String? ?? 'Guardião do ninho',
    className: json['className'] as String?,
    creatureName: json['creatureName'] as String?,
    preferences: Map<String, Object?>.from((json['preferences'] as Map?) ?? {}),
    templates: ((json['templates'] as List<dynamic>?) ?? [])
        .map(
          (item) =>
              MissionTemplate.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
    totalMissionsCompleted:
        (json['totalMissionsCompleted'] as num?)?.toInt() ?? 0,
    creatureStage: json['creatureStage'] as String? ?? CreatureStage.ovo,
    petName: json['petName'] as String?,
  );

  String encode() => jsonEncode(toJson());
  factory GameState.decode(String source) =>
      GameState.fromJson(Map<String, dynamic>.from(jsonDecode(source) as Map));
}

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

List<PlannedMission> exampleMissions() => const [
  PlannedMission(
    id: 'caminhar',
    title: 'Caminhar por 20 minutos',
    category: 'Mover e sair',
    xp: 30,
  ),
  PlannedMission(
    id: 'ler',
    title: 'Ler por 15 minutos',
    category: 'Criar e aprender',
    xp: 25,
  ),
  PlannedMission(
    id: 'organizar',
    title: 'Organizar o quarto por 10 minutos',
    category: 'Organizar minha vida',
    xp: 20,
  ),
  PlannedMission(
    id: 'pausa-instagram',
    title: 'Ficar abaixo da meta no Instagram',
    category: 'Pausa digital',
    xp: 15,
  ),
  PlannedMission(
    id: 'agua-alongar',
    title: 'Beber água e alongar',
    category: 'Cuidar de mim',
    xp: 10,
  ),
];
