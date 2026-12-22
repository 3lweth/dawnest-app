import 'dart:math' as math;

import 'creature_data.dart';
import 'game_rules.dart';

/// Um aplicativo que o jogador pode escolher para a pausa digital.
/// O [baseMinutes] é só a base da SIMULAÇÃO web: no Android, o tempo
/// real vem do Kotlin e esta lista vira só catálogo de escolha.
class PauseAppOption {
  const PauseAppOption({
    required this.id,
    required this.name,
    required this.baseMinutes,
  });

  final String id;
  final String name;
  final int baseMinutes;
}

/// Ajustes e registros da pausa digital, salvos nas preferências do
/// jogo (que o GameStore persiste em shared_preferences).
class PauseSettings {
  const PauseSettings({
    this.selectedApps = const [],
    this.startDate,
    this.goalPercent,
    this.goalMinutes,
    this.averageMinutes,
    this.goalDate,
    this.records = const {},
    this.xpDate,
    this.xpGranted = 0,
  });

  /// Ids dos aplicativos escolhidos, na ordem do catálogo.
  final List<String> selectedApps;

  /// Dia em que a observação começou (dateKey), ou null se nunca começou.
  final String? startDate;

  /// Redução escolhida: 10, 15 ou 20 (por cento sobre a média observada).
  final int? goalPercent;

  /// Meta em minutos por dia, calculada quando a meta foi definida.
  final int? goalMinutes;

  /// Média observada em minutos por dia, congelada ao definir a meta.
  final int? averageMinutes;

  /// Dia em que a meta foi definida. O XP só vale nos dias seguintes.
  final String? goalDate;

  /// Registros diários já materializados: dateKey, appId, minutos.
  final Map<String, Map<String, int>> records;

  /// Dia em que o XP da pausa já foi creditado, e quanto foi.
  final String? xpDate;
  final int xpGranted;

  bool get hasGoal => goalMinutes != null && goalDate != null;

  factory PauseSettings.fromPrefs(Map<String, Object?> prefs) => PauseSettings(
    selectedApps: ((prefs['pauseApps'] as List?) ?? const [])
        .map((id) => '$id')
        .toList(),
    startDate: prefs['pauseStartDate'] as String?,
    goalPercent: (prefs['pauseGoalPercent'] as num?)?.toInt(),
    goalMinutes: (prefs['pauseGoalMinutes'] as num?)?.toInt(),
    averageMinutes: (prefs['pauseAverageMinutes'] as num?)?.toInt(),
    goalDate: prefs['pauseGoalDate'] as String?,
    records: {
      for (final entry in ((prefs['pauseRecords'] as Map?) ?? const {}).entries)
        '${entry.key}': {
          for (final inner in ((entry.value as Map?) ?? const {}).entries)
            '${inner.key}': (inner.value as num).toInt(),
        },
    },
    xpDate: prefs['pauseXpDate'] as String?,
    xpGranted: (prefs['pauseXp'] as num?)?.toInt() ?? 0,
  );

  Map<String, Object?> toPrefs() => {
    'pauseApps': selectedApps,
    'pauseStartDate': startDate,
    'pauseGoalPercent': goalPercent,
    'pauseGoalMinutes': goalMinutes,
    'pauseAverageMinutes': averageMinutes,
    'pauseGoalDate': goalDate,
    'pauseRecords': records,
    'pauseXpDate': xpDate,
    'pauseXp': xpGranted,
  };

  PauseSettings copyWith({
    List<String>? selectedApps,
    String? startDate,
    int? goalPercent,
    int? goalMinutes,
    int? averageMinutes,
    String? goalDate,
    Map<String, Map<String, int>>? records,
    String? xpDate,
    int? xpGranted,
  }) => PauseSettings(
    selectedApps: selectedApps ?? this.selectedApps,
    startDate: startDate ?? this.startDate,
    goalPercent: goalPercent ?? this.goalPercent,
    goalMinutes: goalMinutes ?? this.goalMinutes,
    averageMinutes: averageMinutes ?? this.averageMinutes,
    goalDate: goalDate ?? this.goalDate,
    records: records ?? this.records,
    xpDate: xpDate ?? this.xpDate,
    xpGranted: xpGranted ?? this.xpGranted,
  );

  /// Liga ou desliga um aplicativo. A observação começa no dia em que
  /// o primeiro aplicativo é escolhido, e o começo nunca muda depois.
  PauseSettings withAppToggled(String appId, bool enabled, String today) {
    final apps = [...selectedApps];
    if (enabled && !apps.contains(appId)) apps.add(appId);
    if (!enabled) apps.remove(appId);
    final ordered = [
      for (final option in PauseService.catalog)
        if (apps.contains(option.id)) option.id,
    ];
    return copyWith(
      selectedApps: ordered,
      startDate: startDate ?? (ordered.isNotEmpty ? today : null),
    );
  }

  /// Define a meta a partir da média observada e da redução escolhida.
  PauseSettings withGoal({
    required int percent,
    required int average,
    required String today,
  }) => copyWith(
    goalPercent: percent,
    averageMinutes: average,
    goalMinutes: PauseService.goalMinutesFor(average, percent),
    goalDate: today,
  );
}

/// Serviço da pausa digital (etapa 7).
///
/// Esta classe cuida só de GERAR os dados da pausa: na web, o uso é
/// simulado por uma regra fixa a partir do aplicativo e da data, sem
/// sorteio a cada abertura; no Android, uma fonte real em Kotlin pode
/// alimentar os mesmos registros sem tocar nas regras de média, meta
/// e XP, igual ao desenho do NoticeService.
///
/// Regras aprovadas: três dias de observação sem julgamento, sem meta
/// e sem XP; depois, meta gradual de redução de 10%, 15% ou 20% sobre
/// a média observada; nos dias seguintes, ficar abaixo da meta gera
/// XP proporcional ao progresso, sempre dentro do teto de 100 XP do
/// dia compartilhado com as missões; passar da meta não pune nada.
class PauseService {
  PauseService._();

  /// Teto de XP que a pausa pode render em um dia. O teto geral do
  /// dia continua sendo o de [MissionRules.dailyXpLimit].
  static const maxDailyPauseXp = 30;

  /// Duração da observação inicial, em dias.
  static const observationLength = 3;

  /// Reduções que o jogador pode escolher ao definir a meta.
  static const goalOptions = [10, 15, 20];

  static const catalog = <PauseAppOption>[
    PauseAppOption(id: 'instagram', name: 'Instagram', baseMinutes: 95),
    PauseAppOption(id: 'tiktok', name: 'TikTok', baseMinutes: 70),
    PauseAppOption(id: 'youtube', name: 'YouTube', baseMinutes: 55),
    PauseAppOption(id: 'x', name: 'X/Twitter', baseMinutes: 35),
    PauseAppOption(id: 'kwai', name: 'Kwai', baseMinutes: 50),
    PauseAppOption(id: 'outros', name: 'Outros aplicativos', baseMinutes: 40),
  ];

  static PauseAppOption? appById(String id) =>
      catalog.where((option) => option.id == id).firstOrNull;

  /// Uso simulado de um aplicativo em um dia, em minutos. É uma função
  /// pura do aplicativo e da data (hash FNV-1a próprio, estável entre
  /// aparelhos e aberturas), variando entre 70% e 130% da base.
  static int usageFor(String appId, String date) {
    final base = appById(appId)?.baseMinutes ?? 40;
    var hash = 0x811c9dc5;
    for (final unit in '$appId@$date'.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    final fraction = (hash % 1000) / 1000;
    return (base * (0.7 + 0.6 * fraction)).round();
  }

  /// Total de um dia somando os aplicativos escolhidos. Usa o registro
  /// materializado quando ele existe e gera na hora quando não existe,
  /// então o número mostrado é sempre o mesmo para aquele dia.
  static int totalForDate(
    PauseSettings settings,
    String date, {
    Map<String, Map<String, int>>? records,
  }) {
    final day = (records ?? settings.records)[date] ?? const {};
    var total = 0;
    for (final appId in settings.selectedApps) {
      total += day[appId] ?? usageFor(appId, date);
    }
    return total;
  }

  /// Os três dias da observação, a partir do começo.
  static List<String> observationDates(PauseSettings settings) {
    final start = settings.startDate;
    if (start == null) return const [];
    final first = DateTime.parse(start);
    return [
      for (var i = 0; i < observationLength; i++)
        dateKey(first.add(Duration(days: i))),
    ];
  }

  /// Quantos dias da observação já chegaram (incluindo hoje).
  static int observationDayNumber(PauseSettings settings, String today) {
    return observationDates(
      settings,
    ).where((date) => date.compareTo(today) <= 0).length;
  }

  /// A observação termina quando os três dias já passaram por completo.
  static bool observationComplete(PauseSettings settings, String today) {
    final dates = observationDates(settings);
    return dates.isNotEmpty && today.compareTo(dates.last) > 0;
  }

  /// Média dos três dias de observação, em minutos por dia.
  static int observedAverage(PauseSettings settings) {
    final dates = observationDates(settings);
    if (dates.isEmpty) return 0;
    final total = dates.fold<int>(
      0,
      (sum, date) => sum + totalForDate(settings, date),
    );
    return (total / dates.length).round();
  }

  /// Média parcial durante a observação, só com os dias que já
  /// fecharam por completo. Null quando nenhum dia fechou ainda.
  static int? partialAverage(PauseSettings settings, String today) {
    final closed = observationDates(
      settings,
    ).where((date) => date.compareTo(today) < 0).toList();
    if (closed.isEmpty) return null;
    final total = closed.fold<int>(
      0,
      (sum, date) => sum + totalForDate(settings, date),
    );
    return (total / closed.length).round();
  }

  /// Meta em minutos para uma redução de [percent] sobre a [average].
  static int goalMinutesFor(int average, int percent) =>
      (average * (1 - percent / 100)).round();

  /// XP bruto da pausa em um dia de fase de meta: proporcional ao
  /// progresso entre a média observada e a meta. Na meta ou abaixo
  /// dela, rende o teto da pausa; na média ou acima dela, rende zero.
  /// Nunca é negativo: dia difícil não tira nada de ninguém.
  static int xpForDay({
    required int usage,
    required int average,
    required int goalMinutes,
  }) {
    if (usage <= goalMinutes) return maxDailyPauseXp;
    if (usage >= average) return 0;
    final progress = (average - usage) / (average - goalMinutes);
    return (progress * maxDailyPauseXp).round();
  }

  /// Mensagem gentil do dia na fase de meta. Antes do nascimento, é
  /// narração sobre o ovo, que nunca fala; depois, é a fala da
  /// criatura na forma atual: comemoração abaixo da meta e acolhida
  /// em dia difícil acima dela.
  static String gentleMessage({
    required GameState game,
    required bool belowGoal,
  }) {
    final species = speciesOf(game);
    if (!game.hatched || species == null) {
      return belowGoal
          ? 'O ovo descansa quentinho no ninho: hoje o tempo nos aplicativos escolhidos ficou abaixo da meta, e essa luz a mais ajuda ele a crescer.'
          : 'O ovo segue quentinho no ninho, sem pressa nenhuma: passar da meta em um dia não apaga nada. Amanhã é outro dia, no seu tempo.';
    }
    final lines = profileOf(species).linesFor(game.creatureStage);
    return belowGoal ? lines.missionDone : lines.hardDay;
  }

  /// Sincroniza a pausa com o dia de hoje: materializa os registros
  /// dos dias que passaram desde o começo da observação e, na fase
  /// de meta, credita o XP de hoje respeitando o teto diário.
  /// Retorna o próprio [game] quando nada mudou.
  static GameState sync(GameState game, DateTime now) {
    final settings = PauseSettings.fromPrefs(game.preferences);
    final start = settings.startDate;
    if (settings.selectedApps.isEmpty || start == null) return game;
    final today = dateKey(now);
    final firstDay = DateTime.parse(start);
    final lastDay = DateTime.parse(today);

    // Materializa os registros de cada dia, do começo até hoje.
    final records = <String, Map<String, int>>{
      for (final entry in settings.records.entries)
        entry.key: {...entry.value},
    };
    var changed = false;
    for (
      var day = firstDay;
      !day.isAfter(lastDay);
      day = day.add(const Duration(days: 1))
    ) {
      final key = dateKey(day);
      final existing = records[key] ?? const <String, int>{};
      final merged = {...existing};
      for (final appId in settings.selectedApps) {
        if (!merged.containsKey(appId)) {
          merged[appId] = usageFor(appId, key);
          changed = true;
        }
      }
      if (merged.length != existing.length) records[key] = merged;
    }
    // Poda gentil: ficam a janela da observação, os dias desde a meta
    // e os últimos 14 dias, para o registro não crescer sem fim.
    final keepAfter = dateKey(lastDay.subtract(const Duration(days: 14)));
    final keep = <String>{
      ...observationDates(settings),
      for (final key in records.keys)
        if (key.compareTo(keepAfter) >= 0 ||
            (settings.goalDate != null &&
                key.compareTo(settings.goalDate!) >= 0))
          key,
    };
    final pruned = <String, Map<String, int>>{
      for (final entry in records.entries)
        if (keep.contains(entry.key)) entry.key: entry.value,
    };
    if (pruned.length != records.length) changed = true;

    // XP de hoje, só na fase de meta e só nos dias seguintes ao dia
    // em que ela foi definida. O crédito usa o mesmo teto diário das
    // missões, então pausa e missões nunca somam além de 100 XP.
    var totalXp = game.totalXp;
    var xpDate = settings.xpDate;
    var xpGranted = settings.xpGranted;
    final goalDate = settings.goalDate;
    final goalMinutes = settings.goalMinutes;
    final average = settings.averageMinutes;
    if (goalDate != null &&
        goalMinutes != null &&
        average != null &&
        game.date == today &&
        settings.xpDate != today &&
        today.compareTo(goalDate) > 0) {
      final usage = totalForDate(
        settings,
        today,
        records: pruned,
      );
      final raw = xpForDay(
        usage: usage,
        average: average,
        goalMinutes: goalMinutes,
      );
      final missionsXp = game.missions.fold<int>(
        0,
        (sum, mission) => sum + mission.earnedXp,
      );
      final granted = MissionRules.capDailyXp(
        alreadyEarned: math.min(missionsXp, MissionRules.dailyXpLimit),
        requested: raw,
      );
      xpDate = today;
      xpGranted = granted;
      totalXp = game.totalXp + granted;
      changed = true;
    }

    if (!changed) return game;
    final updated = settings.copyWith(
      records: pruned,
      xpDate: xpDate,
      xpGranted: xpGranted,
    );
    return game.copyWith(
      preferences: {...game.preferences, ...updated.toPrefs()},
      totalXp: totalXp,
    );
  }

  /// Formata minutos como tempo curto: 45min, 1h, 1h 20min.
  static String formatMinutes(int minutes) {
    if (minutes < 60) return '${minutes}min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (rest == 0) return '${hours}h';
    return '${hours}h ${rest.toString().padLeft(2, '0')}min';
  }
}
