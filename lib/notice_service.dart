import 'affinity.dart';
import 'creature_data.dart';
import 'game_rules.dart';

/// Ritmo dos avisos do Nidin: quantos avisos cabem no dia.
enum NoticeRhythm {
  leve('leve', 'Leve', 2),
  equilibrado('equilibrado', 'Equilibrado', 4),
  intenso('intenso', 'Intenso', 6);

  const NoticeRhythm(this.id, this.label, this.maxPerDay);

  final String id;
  final String label;
  final int maxPerDay;

  static NoticeRhythm fromId(Object? id) => NoticeRhythm.values.firstWhere(
    (rhythm) => rhythm.id == id,
    orElse: () => NoticeRhythm.equilibrado,
  );
}

/// Ajustes dos avisos, salvos nas preferências do jogo.
class NoticeSettings {
  const NoticeSettings({
    this.enabled = true,
    this.rhythm = NoticeRhythm.equilibrado,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
  });

  final bool enabled;
  final NoticeRhythm rhythm;

  /// Horário de silêncio: não incomodar das [quietStartHour]h às
  /// [quietEndHour]h (pode atravessar a meia-noite, como 22h às 7h).
  final int quietStartHour;
  final int quietEndHour;

  factory NoticeSettings.fromPrefs(Map<String, Object?> prefs) =>
      NoticeSettings(
        enabled: prefs['noticesEnabled'] != false,
        rhythm: NoticeRhythm.fromId(prefs['noticeRhythm']),
        quietStartHour: (prefs['noticeQuietStart'] as num?)?.toInt() ?? 22,
        quietEndHour: (prefs['noticeQuietEnd'] as num?)?.toInt() ?? 7,
      );

  Map<String, Object?> toPrefs() => {
    'noticesEnabled': enabled,
    'noticeRhythm': rhythm.id,
    'noticeQuietStart': quietStartHour,
    'noticeQuietEnd': quietEndHour,
  };

  NoticeSettings copyWith({
    bool? enabled,
    NoticeRhythm? rhythm,
    int? quietStartHour,
    int? quietEndHour,
  }) => NoticeSettings(
    enabled: enabled ?? this.enabled,
    rhythm: rhythm ?? this.rhythm,
    quietStartHour: quietStartHour ?? this.quietStartHour,
    quietEndHour: quietEndHour ?? this.quietEndHour,
  );

  /// A hora cai dentro do horário de silêncio?
  bool isQuietHour(int hour) {
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    return hour >= quietStartHour || hour < quietEndHour;
  }
}

/// Um aviso simulado do Nidin. Depois do nascimento, a mensagem tem a
/// voz da criatura na forma atual; antes, é narração sobre o ovo.
class SimNotice {
  const SimNotice({
    required this.id,
    required this.time,
    required this.message,
    this.missionId,
    this.missionTitle,
    this.isCongrats = false,
  });

  final String id;
  final DateTime time;
  final String message;

  /// Missão sugerida (null no aviso de parabéns).
  final String? missionId;
  final String? missionTitle;
  final bool isCongrats;
}

/// Serviço de avisos do Dawnest (etapa 6).
///
/// Esta classe cuida só de GERAR avisos: horários do dia, mensagens na
/// voz da criatura e a fila de pendentes a partir do estado salvo.
/// A ENTREGA na web é simulada, com cartões dentro do app; no Android,
/// uma camada de entrega real (notificações locais) pode consumir os
/// mesmos [SimNotice] sem tocar nesta lógica.
class NoticeService {
  NoticeService._();

  /// Janela do dia em que avisos podem nascer: 8h às 21h.
  static const windowStartMinutes = 8 * 60;
  static const windowEndMinutes = 21 * 60;

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _dateOf(DateTime moment) =>
      '${moment.year}-${_two(moment.month)}-${_two(moment.day)}';

  /// Horários dos avisos de um dia, espalhados entre 8h e 21h e sempre
  /// fora do horário de silêncio.
  static List<DateTime> scheduleTimes(DateTime day, NoticeSettings settings) {
    final count = settings.rhythm.maxPerDay;
    final span = windowEndMinutes - windowStartMinutes;
    final times = <DateTime>[];
    for (var i = 0; i < count; i++) {
      final minutes = windowStartMinutes + ((i + 0.5) * span / count).round();
      final time = DateTime(
        day.year,
        day.month,
        day.day,
      ).add(Duration(minutes: minutes));
      if (settings.isQuietHour(time.hour)) continue;
      times.add(time);
    }
    return times;
  }

  /// Antes do nascimento, o aviso é narração sobre o ovo, nunca uma
  /// fala dele. Sem espécie definida, usa uma narração genérica.
  static const _genericEggLine =
      'Um brilho vem do ninho: o ovo descansa quentinho, e "{mission}" o deixa um pouco mais perto de nascer.';

  /// Parabéns antes do nascimento, também em narração.
  static const _eggCongratsLine =
      'O ovo descansa quentinho no ninho, com as missões de hoje concluídas.';

  /// Voz da criatura nos avisos, por espécie e por forma: a fala
  /// amadurece junto com ela, igual às falas do ninho.
  static const _voiceLines = <CreatureSpecies, Map<String, List<String>>>{
    CreatureSpecies.lumi: {
      CreatureStage.filhote: [
        'Uma ideia brilhou aqui! Que tal "{mission}"? Minha lanterna já acendeu.',
        'Senti uma faísca: "{mission}" pode acender o seu dia.',
      ],
      CreatureStage.jovem: [
        'Tem uma ideia esperando o meio do caminho: "{mission}" ajuda a atravessar.',
        'Um pedacinho de cada vez: que tal "{mission}" agora?',
      ],
      CreatureStage.guardia: [
        'Sua luz ilumina o caminho: "{mission}" é o próximo passo dele.',
        'Sem pressa de amanhecer: "{mission}", quando você estiver pronto.',
      ],
    },
    CreatureSpecies.naia: {
      CreatureStage.filhote: [
        'Sem pressa… que tal "{mission}"? Um gole de cuidado de cada vez.',
        'A maré trouxe um lembrete: "{mission}", no seu ritmo.',
      ],
      CreatureStage.jovem: [
        'Percebi seu ritmo pedindo cuidado: "{mission}", antes do limite.',
        'Trouxe água e um lembrete: "{mission}", no seu tempo.',
      ],
      CreatureStage.guardia: [
        'O rio lembra baixinho: "{mission}".',
        'Você já sabe se cuidar; só um empurrãozinho de maré: "{mission}".',
      ],
    },
    CreatureSpecies.brotim: {
      CreatureStage.filhote: [
        'O vento chamou! Bora de "{mission}"? Nem que seja uma voltinha.',
        'Senti cheiro de aventura: "{mission}" está te esperando lá fora.',
      ],
      CreatureStage.jovem: [
        'Li o vento: a aventura do tamanho certo hoje é "{mission}". Bora?',
        'Trilha curta e boa: "{mission}". Eu acompanho no seu passo.',
      ],
      CreatureStage.guardia: [
        'O mundo espera, sem prazo: quando quiser, "{mission}".',
        'Um sopro de lembrança: "{mission}" está lá fora te esperando.',
      ],
    },
    CreatureSpecies.dormim: {
      CreatureStage.filhote: [
        'Devagarinho… "{mission}" agora, e depois a gente descansa.',
        'Sonhei com "{mission}"… acho que era um sinal.',
      ],
      CreatureStage.jovem: [
        'Deixei no ritual de hoje: "{mission}" agora, descanso garantido depois.',
        'Um passinho antes da noite: "{mission}", devagarinho.',
      ],
      CreatureStage.guardia: [
        'Só um sussurro: "{mission}". Depois, silêncio e descanso.',
        '"{mission}". E então a noite cuida do resto.',
      ],
    },
    CreatureSpecies.brasim: {
      CreatureStage.filhote: [
        'A fogueira está acesa e o seu lugar está guardado. Que tal "{mission}"?',
        'Guardei um espacinho ao lado… e uma missão para você: "{mission}".',
      ],
      CreatureStage.jovem: [
        'A roda está montada e falta um nome: "{mission}" aproxima você dele.',
        'Presença que aparece: que tal "{mission}"?',
      ],
      CreatureStage.guardia: [
        'Meu calor alcança de longe: "{mission}" leva o seu junto.',
        'Mesmo à distância, ninguém fica no frio: "{mission}".',
      ],
    },
    CreatureSpecies.melim: {
      CreatureStage.filhote: [
        'Um favo de cada vez: que tal "{mission}" agora?',
        'Na listinha de hoje ainda falta "{mission}". Passo pequenininho, prometo.',
      ],
      CreatureStage.jovem: [
        'Na rotina de hoje, o próximo favo é "{mission}".',
        'Um favo de cada vez: "{mission}", e a rotina segura o resto.',
      ],
      CreatureStage.guardia: [
        'Um lembrete da colmeia: "{mission}", sem cobrança nenhuma.',
        'Cada coisa no seu lugar, inclusive esta: "{mission}".',
      ],
    },
  };

  static String _messageFor({
    required GameState game,
    required CreatureSpecies? species,
    required PlannedMission mission,
    required int index,
  }) {
    if (species == null) {
      return _genericEggLine.replaceAll('{mission}', mission.title);
    }
    if (!game.hatched) {
      // O ovo não fala: o aviso narra a reação dele à missão.
      return profileOf(species).eggNarrations.missionReaction
          .replaceAll('{mission}', mission.title);
    }
    final byStage = _voiceLines[species]!;
    final lines =
        byStage[game.creatureStage] ?? byStage[CreatureStage.filhote]!;
    return lines[index % lines.length].replaceAll('{mission}', mission.title);
  }

  /// Monta os avisos de um dia a partir do plano: cada aviso sugere uma
  /// missão concreta ainda não concluída. Se o plano inteiro já foi
  /// concluído, nasce no máximo um aviso de parabéns.
  static List<SimNotice> buildDailyNotices({
    required GameState game,
    required NoticeSettings settings,
    required DateTime day,
  }) {
    final times = scheduleTimes(day, settings);
    if (times.isEmpty) return const [];
    final species = speciesOf(game);
    final pending = game.missions
        .where((mission) => !mission.isComplete)
        .toList();
    final date = _dateOf(day);
    if (pending.isEmpty) {
      if (game.missions.isEmpty) return const [];
      return [
        SimNotice(
          id: '$date-parabens',
          time: times.last,
          message: game.hatched && species != null
              ? profileOf(species).linesFor(game.creatureStage).missionDone
              : _eggCongratsLine,
          isCongrats: true,
        ),
      ];
    }
    return [
      for (var i = 0; i < times.length; i++)
        SimNotice(
          id: '$date-aviso-$i',
          time: times[i],
          message: _messageFor(
            game: game,
            species: species,
            mission: pending[i % pending.length],
            index: i,
          ),
          missionId: pending[i % pending.length].id,
          missionTitle: pending[i % pending.length].title,
        ),
    ];
  }

  /// Aviso de exemplo para o jogador testar a experiência na hora,
  /// ignorando horários e silêncio.
  static SimNotice previewNotice({
    required GameState game,
    required DateTime now,
  }) {
    final species = speciesOf(game);
    final pending = game.missions
        .where((mission) => !mission.isComplete)
        .toList();
    if (pending.isEmpty) {
      return SimNotice(
        id: 'exemplo-parabens',
        time: now,
        message: game.hatched && species != null
            ? profileOf(species).linesFor(game.creatureStage).missionDone
            : _eggCongratsLine,
        isCongrats: true,
      );
    }
    return SimNotice(
      id: 'exemplo',
      time: now,
      message: _messageFor(
        game: game,
        species: species,
        mission: pending.first,
        index: 0,
      ),
      missionId: pending.first.id,
      missionTitle: pending.first.title,
    );
  }

  /// Avisos que devem aparecer agora dentro do app: horário já passou,
  /// ainda não foram resolvidos, não estão adiados e hoje não foi
  /// silenciado. O estado de entrega vive nas preferências do jogo:
  /// noticeDoneIds (resolvidos), noticeSnoozed (id e instante em ms para
  /// reaparecer) e noticeSilencedDate (dia silenciado).
  static List<SimNotice> pendingNotices({
    required GameState game,
    required NoticeSettings settings,
    required DateTime now,
  }) {
    if (!settings.enabled) return const [];
    final prefs = game.preferences;
    if (prefs['noticeSilencedDate'] == _dateOf(now)) return const [];
    final doneIds = ((prefs['noticeDoneIds'] as List?) ?? const [])
        .map((id) => '$id')
        .toSet();
    final snoozed = <String, int>{
      for (final entry
          in ((prefs['noticeSnoozed'] as Map?) ?? const {}).entries)
        '${entry.key}': (entry.value as num).toInt(),
    };
    final daily = buildDailyNotices(game: game, settings: settings, day: now);
    return [
      for (final notice in daily)
        if (!notice.time.isAfter(now) &&
            !doneIds.contains(notice.id) &&
            (snoozed[notice.id] ?? 0) <= now.millisecondsSinceEpoch)
          notice,
    ];
  }
}
