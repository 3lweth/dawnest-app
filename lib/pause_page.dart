import 'package:material_ui/material_ui.dart';

import 'creature_data.dart';
import 'game_rules.dart';
import 'pause_service.dart';
import 'ui_kit.dart';

/// Aba Pausa (etapa 7): pausa digital simulada na web.
///
/// Os tempos exibidos são fictícios, gerados por regra fixa no
/// [PauseService], e a tela marca isso o tempo todo. No Android, a
/// mesma tela recebe a medição real dos aplicativos escolhidos.
class PausePage extends StatelessWidget {
  const PausePage({super.key, required this.game, required this.onUpdatePause});

  final GameState game;
  final ValueChanged<PauseSettings> onUpdatePause;

  @override
  Widget build(BuildContext context) {
    final settings = PauseSettings.fromPrefs(game.preferences);
    final today = dateKey(DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        const PageTitle(
          title: 'Pausa digital',
          subtitle:
              'Na versão web, os tempos são simulados para você conhecer a experiência. No Android, a medição é real e vale só para os aplicativos que você escolher.',
        ),
        const SizedBox(height: 14),
        const DawnCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pill(icon: Icons.science_outlined, label: 'Simulação'),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Estes números são fictícios, gerados para testar o fluxo. A medição de verdade chega na fase Android, com a sua permissão.',
                  style: TextStyle(color: C.deep, height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const InfoCard(
          icon: Icons.lock_outline,
          title: 'Sua privacidade',
          text: 'O Dawnest olha só o tempo total nos aplicativos que você escolher. Nada de mensagens, vídeos ou conteúdo de dentro deles, e tudo fica guardado só neste aparelho.',
        ),
        const SizedBox(height: 12),
        _appsCard(settings, today),
        const SizedBox(height: 12),
        _phaseCard(settings, today),
      ],
    );
  }

  Widget _appsCard(PauseSettings settings, String today) {
    return DawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aplicativos observados',
            style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
          ),
          const SizedBox(height: 4),
          const Text(
            'Escolha os que você quer reduzir. A observação começa com a primeira escolha.',
            style: TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 6),
          Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (final option in PauseService.catalog)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: C.ink,
                      ),
                    ),
                    subtitle: settings.selectedApps.contains(option.id)
                        ? Text(
                            'Hoje: ${PauseService.formatMinutes(PauseService.usageFor(option.id, today))} (simulado)',
                            style: const TextStyle(color: C.deep),
                          )
                        : null,
                    value: settings.selectedApps.contains(option.id),
                    onChanged: (enabled) => onUpdatePause(
                      settings.withAppToggled(option.id, enabled, today),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phaseCard(PauseSettings settings, String today) {
    if (settings.selectedApps.isEmpty || settings.startDate == null) {
      return const InfoCard(
        icon: Icons.hourglass_empty,
        title: 'Comece escolhendo um aplicativo',
        text: 'Com a primeira escolha, o Dawnest observa três dias em silêncio, sem meta e sem julgamento, só para aprender a sua média.',
      );
    }
    if (!settings.hasGoal) {
      if (PauseService.observationComplete(settings, today)) {
        return _goalChoiceCard(settings, today);
      }
      return _observationCard(settings, today);
    }
    return _goalCard(settings, today);
  }

  Widget _observationCard(PauseSettings settings, String today) {
    final dayNumber = PauseService.observationDayNumber(settings, today);
    final partial = PauseService.partialAverage(settings, today);
    final dates = PauseService.observationDates(settings)
        .where((date) => date.compareTo(today) <= 0)
        .toList();
    return DawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Observação sem julgamento',
                  style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
                ),
              ),
              Pill(
                icon: Icons.visibility_outlined,
                label: 'Dia $dayNumber de ${PauseService.observationLength}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Por enquanto não tem meta nem XP aqui: o Dawnest só aprende a sua média, no seu ritmo.',
            style: TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 12),
          Progress(value: dayNumber / PauseService.observationLength),
          const SizedBox(height: 12),
          for (final date in dates)
            _dayRow(
              date,
              PauseService.totalForDate(settings, date),
              date == today ? 'hoje' : null,
            ),
          if (partial != null) ...[
            const SizedBox(height: 8),
            Text(
              'Média dos dias já fechados: ${PauseService.formatMinutes(partial)} por dia.',
              style: const TextStyle(color: C.deep, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }

  Widget _goalChoiceCard(PauseSettings settings, String today) {
    final average = PauseService.observedAverage(settings);
    return DawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hora de escolher uma meta gentil',
            style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
          ),
          const SizedBox(height: 8),
          Text(
            'Nos três dias de observação, sua média foi de ${PauseService.formatMinutes(average)} por dia nos aplicativos escolhidos. Escolha uma redução pequena para começar: nada de cortar tudo de uma vez.',
            style: const TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 12),
          for (final percent in PauseService.goalOptions) ...[
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_outlined, color: C.deep),
                title: Text(
                  'Reduzir $percent%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: C.ink,
                  ),
                ),
                subtitle: Text(
                  'Meta: ${PauseService.formatMinutes(PauseService.goalMinutesFor(average, percent))} por dia',
                  style: const TextStyle(color: C.deep),
                ),
                trailing: const Icon(Icons.chevron_right, color: C.deep),
                onTap: () => onUpdatePause(
                  settings.withGoal(
                    percent: percent,
                    average: average,
                    today: today,
                  ),
                ),
              ),
            ),
            if (percent != PauseService.goalOptions.last)
              const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Widget _goalCard(PauseSettings settings, String today) {
    final goal = settings.goalMinutes!;
    final average = settings.averageMinutes!;
    final usageToday = PauseService.totalForDate(settings, today);
    final belowGoal = usageToday <= goal;
    final xpToday = settings.xpDate == today ? settings.xpGranted : 0;
    final species = speciesOf(game);
    final voiceName = game.hatched
        ? (game.petName ??
              (species != null
                  ? formName(species, game.creatureStage)
                  : 'Seu Nidin'))
        : 'Do ninho';
    final pastDates =
        settings.records.keys
            .where(
              (date) =>
                  date.compareTo(settings.goalDate!) > 0 &&
                  date.compareTo(today) < 0,
            )
            .toList()
          ..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DawnCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Hoje',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: C.ink,
                      ),
                    ),
                  ),
                  Pill(
                    icon: Icons.flag_outlined,
                    label: 'Meta: ${PauseService.formatMinutes(goal)}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Tempo simulado de hoje: ${PauseService.formatMinutes(usageToday)} de um limite gentil de ${PauseService.formatMinutes(goal)}. Sua média observada era ${PauseService.formatMinutes(average)}.',
                style: const TextStyle(color: C.deep, height: 1.35),
              ),
              const SizedBox(height: 10),
              Progress(
                value: goal == 0
                    ? 0
                    : (usageToday / goal).clamp(0.0, 1.0).toDouble(),
              ),
              const SizedBox(height: 10),
              Text(
                today.compareTo(settings.goalDate!) > 0
                    ? 'XP da pausa hoje: $xpToday. Ele divide o mesmo teto de ${MissionRules.dailyXpLimit} XP do dia com as missões.'
                    : 'A meta começa a valer amanhã. Hoje é só conhecer o número, sem cobrança.',
                style: const TextStyle(color: C.deep, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        DawnCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: C.lavender.withValues(alpha: .35),
                child: Icon(
                  game.hatched ? Icons.pets_outlined : Icons.egg_outlined,
                  color: C.deep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voiceName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: C.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PauseService.gentleMessage(
                        game: game,
                        belowGoal: belowGoal,
                      ),
                      style: const TextStyle(color: C.deep, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (pastDates.isNotEmpty) ...[
          const SizedBox(height: 12),
          DawnCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dias com a meta',
                  style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
                ),
                const SizedBox(height: 10),
                for (final date in pastDates)
                  _dayRow(
                    date,
                    PauseService.totalForDate(settings, date),
                    PauseService.totalForDate(settings, date) <= goal
                        ? 'abaixo da meta'
                        : 'passou da meta, sem problema',
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _dayRow(String date, int minutes, String? note) {
    final parts = date.split('-');
    final label = parts.length == 3 ? '${parts[2]}/${parts[1]}' : date;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: C.ink,
              ),
            ),
          ),
          Expanded(
            child: Text(
              PauseService.formatMinutes(minutes),
              style: const TextStyle(color: C.deep),
            ),
          ),
          if (note != null)
            Text(
              note,
              style: const TextStyle(fontSize: 12, color: C.deep),
            ),
        ],
      ),
    );
  }
}
