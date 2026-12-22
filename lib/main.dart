import 'package:material_ui/material_ui.dart';

import 'affinity.dart';
import 'celebration_pages.dart';
import 'creature_data.dart';
import 'game_rules.dart';
import 'game_store.dart';
import 'glossary_page.dart';
import 'missions_page.dart';
import 'nest_page.dart';
import 'notice_service.dart';
import 'notices_settings.dart';
import 'onboarding.dart';
import 'sound_cues.dart';
import 'ui_kit.dart';

void main() => runApp(const DawnestApp());

class DawnestApp extends StatelessWidget {
  const DawnestApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Dawnest',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.cream,
      colorScheme: ColorScheme.fromSeed(seedColor: C.lavender),
    ),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int index = 0;
  final store = GameStore();
  GameState? game;
  bool retakingQuestionnaire = false;
  bool showHatch = false;
  String? evolutionTarget;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.load().then((state) {
      SoundCues.enabled = state.preferences['soundsEnabled'] != false;
      if (store.lastLoadBankedCareDay) {
        // O dia virou com missão cumprida ontem: som de dia de cuidado.
        SoundCues.play(SoundCues.careDay);
      }
      if (mounted) {
        setState(() => game = state);
        _checkEvents(state);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Os avisos simulados dependem do relógio (horário que chega, adiado
  /// que volta): ao retomar o app, a fila de pendentes é recalculada.
  /// Nas interações do dia a dia ela já é recalculada a cada rebuild.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted && game != null) {
      setState(() {});
    }
  }

  /// Nascimento e evolução têm prioridade sobre as abas: quando o estado
  /// novo destrava um dos dois, a celebração aparece na hora.
  void _checkEvents(GameState state) {
    if (state.creatureName == null ||
        state.preferences['onboardingComplete'] != true) {
      return;
    }
    if (state.readyToHatch && !showHatch) {
      setState(() => showHatch = true);
    } else if (state.pendingEvolution != null && evolutionTarget == null) {
      setState(() => evolutionTarget = state.pendingEvolution);
    }
  }

  Future<void> _apply(GameState updated) async {
    setState(() => game = updated);
    await store.save(updated);
    _checkEvents(updated);
  }

  Future<void> hatchCreature(String name) async {
    final current = game;
    if (current == null) return;
    final updated = current.hatch(name);
    setState(() {
      game = updated;
      showHatch = false;
      index = 0;
    });
    await store.save(updated);
    _checkEvents(updated);
  }

  Future<void> confirmEvolution() async {
    final current = game;
    if (current == null) return;
    final updated = current.evolve();
    setState(() {
      game = updated;
      evolutionTarget = null;
      index = 0;
    });
    await store.save(updated);
    _checkEvents(updated);
  }

  Future<void> markNestXpSeen(int xp) async {
    final current = game;
    if (current == null) return;
    if ((current.preferences['lastNestXpSeen'] as num?)?.toInt() == xp) return;
    final prefs = <String, Object?>{
      ...current.preferences,
      'lastNestXpSeen': xp,
    };
    final updated = current.copyWith(preferences: prefs);
    setState(() => game = updated);
    await store.save(updated);
  }

  Future<void> toggleMission(String id) async {
    final current = game;
    if (current == null) return;
    final wasComplete =
        current.missions.where((m) => m.id == id).firstOrNull?.isComplete ??
        false;
    final updated = current.toggleMission(id);
    if (!wasComplete && updated.xpToday > current.xpToday) {
      SoundCues.play(SoundCues.missionComplete);
    }
    await _apply(updated);
  }

  Future<void> advanceMission(String id) async {
    final current = game;
    if (current == null) return;
    final updated = current.advanceMission(id);
    final mission = updated.missions.where((m) => m.id == id).firstOrNull;
    if (mission != null && mission.isComplete) {
      SoundCues.play(SoundCues.missionComplete);
    }
    await _apply(updated);
  }

  Future<void> repeatMission(String id) async {
    final current = game;
    if (current == null) return;
    await _apply(current.repeatMission(id));
  }

  Future<void> swapMission(String id, PlannedMission replacement) async {
    final current = game;
    if (current == null) return;
    try {
      await _apply(
        current.emergencySwap(missionId: id, replacement: replacement),
      );
    } on StateError {
      // Troca já usada ou missão concluída: a interface já impede os dois.
    }
  }

  Future<void> saveTemplate(MissionTemplate template) async {
    final current = game;
    if (current == null) return;
    final templates = [...current.templates];
    final index = templates.indexWhere((item) => item.id == template.id);
    if (index >= 0) {
      templates[index] = template;
    } else {
      templates.add(template);
    }
    await _apply(current.copyWith(templates: templates).syncTodayPlan());
  }

  Future<void> deleteTemplate(String id) async {
    final current = game;
    if (current == null) return;
    final templates = current.templates.where((item) => item.id != id).toList();
    await _apply(current.copyWith(templates: templates).syncTodayPlan());
  }

  Future<void> toggleSounds(bool enabled) async {
    final current = game;
    if (current == null) return;
    SoundCues.enabled = enabled;
    final prefs = <String, Object?>{
      ...current.preferences,
      'soundsEnabled': enabled,
    };
    await _apply(current.copyWith(preferences: prefs));
  }

  Future<void> updateNoticeSettings(NoticeSettings settings) async {
    final current = game;
    if (current == null) return;
    final prefs = <String, Object?>{
      ...current.preferences,
      ...settings.toPrefs(),
    };
    await _apply(current.copyWith(preferences: prefs));
  }

  List<SimNotice> _pendingNotices(GameState state) =>
      NoticeService.pendingNotices(
        game: state,
        settings: NoticeSettings.fromPrefs(state.preferences),
        now: DateTime.now(),
      );

  Future<void> _noticeDoNow(SimNotice notice) async {
    final current = game;
    if (current == null) return;
    final doneIds = <Object?>[
      ...((current.preferences['noticeDoneIds'] as List?) ?? const []),
      if (notice.id.isNotEmpty) notice.id,
    ];
    final prefs = <String, Object?>{
      ...current.preferences,
      'noticeDoneIds': doneIds,
    };
    await _apply(current.copyWith(preferences: prefs));
    if (mounted) setState(() => index = 1);
  }

  Future<void> _noticeSnooze(SimNotice notice) async {
    final current = game;
    if (current == null) return;
    final snoozed = <String, Object?>{
      for (final entry
          in ((current.preferences['noticeSnoozed'] as Map?) ?? const {})
              .entries)
        '${entry.key}': entry.value,
      notice.id: DateTime.now()
          .add(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    };
    final prefs = <String, Object?>{
      ...current.preferences,
      'noticeSnoozed': snoozed,
    };
    await _apply(current.copyWith(preferences: prefs));
  }

  Future<void> _noticeSilenceToday() async {
    final current = game;
    if (current == null) return;
    final prefs = <String, Object?>{
      ...current.preferences,
      'noticeSilencedDate': dateKey(DateTime.now()),
    };
    await _apply(current.copyWith(preferences: prefs));
  }

  Future<void> completeOnboarding(GameState updated) async {
    setState(() {
      game = updated;
      retakingQuestionnaire = false;
      index = 0;
    });
    await store.save(updated);
    _checkEvents(updated);
  }

  Future<void> resetGame() async {
    final updated = await store.reset();
    if (mounted) {
      setState(() {
        game = updated;
        showHatch = false;
        evolutionTarget = null;
      });
    }
  }

  Widget _page() {
    final current = game;
    if (current == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (current.preferences['onboardingComplete'] != true ||
        retakingQuestionnaire) {
      return OnboardingPage(
        game: current,
        onComplete: completeOnboarding,
        retake: retakingQuestionnaire,
      );
    }
    if (showHatch) {
      return HatchPage(game: current, onHatch: hatchCreature);
    }
    final target = evolutionTarget;
    if (target != null) {
      return EvolutionPage(
        game: current,
        toStage: target,
        onDone: confirmEvolution,
      );
    }
    return switch (index) {
      0 => NestPage(
        game: current,
        onSeenXp: markNestXpSeen,
        notices: _pendingNotices(current),
        onNoticeDoNow: _noticeDoNow,
        onNoticeSnooze: _noticeSnooze,
        onNoticeSilence: _noticeSilenceToday,
      ),
      1 => MissionsPage(
        game: current,
        onToggle: toggleMission,
        onAdvance: advanceMission,
        onRepeat: repeatMission,
        onSwap: swapMission,
        onSaveTemplate: saveTemplate,
        onDeleteTemplate: deleteTemplate,
      ),
      2 => const PausePage(),
      3 => JourneyPage(
        game: current,
        onReset: resetGame,
        onRetake: () => setState(() => retakingQuestionnaire = true),
        onToggleSounds: toggleSounds,
        onUpdateNotices: updateNoticeSettings,
      ),
      _ => GlossaryPage(game: current),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8DFFB), C.cream, Color(0xFFEAF5EF)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SafeArea(
              child: Column(
                children: [
                  Header(brilhos: game?.brilhos ?? 0),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: KeyedSubtree(key: ValueKey(index), child: _page()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          game == null ||
              game!.preferences['onboardingComplete'] != true ||
              retakingQuestionnaire ||
              showHatch ||
              evolutionTarget != null
          ? null
          : Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (v) => setState(() => index = v),
                  backgroundColor: C.card,
                  indicatorColor: C.lavender.withValues(alpha: .45),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.egg_outlined),
                      selectedIcon: Icon(Icons.egg),
                      label: 'Ninho',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.flag_outlined),
                      selectedIcon: Icon(Icons.flag),
                      label: 'Missões',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.pause_circle_outline),
                      selectedIcon: Icon(Icons.pause_circle),
                      label: 'Pausa',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories),
                      label: 'Jornada',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: 'Glossário',
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class Header extends StatelessWidget {
  const Header({super.key, required this.brilhos});
  final int brilhos;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: C.deep,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.wb_twilight, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dawnest',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: C.ink,
                ),
              ),
              Text(
                'Etapa 6 • Cuide do seu ninho, viva o seu dia.',
                style: TextStyle(fontSize: 13, color: C.deep),
              ),
            ],
          ),
        ),
        Pill(icon: Icons.auto_awesome, label: '$brilhos Brilhos'),
      ],
    ),
  );
}

class PausePage extends StatelessWidget {
  const PausePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
    children: const [
      PageTitle(
        title: 'Pausa digital',
        subtitle: 'Simulação da versão web. No Android, o Dawnest mede só os aplicativos que você escolher.',
      ),
      SizedBox(height: 14),
      InfoCard(
        icon: Icons.visibility_outlined,
        title: 'Três dias de observação',
        text: 'Primeiro o Dawnest aprende sua média sem julgamento. Depois sugere uma meta gentil de redução.',
      ),
      SizedBox(height: 12),
      SimulatedApp(
        name: 'Instagram',
        today: '1h 20min',
        goal: '1h 05min',
        progress: .72,
      ),
      SizedBox(height: 10),
      SimulatedApp(
        name: 'TikTok',
        today: '45min',
        goal: '40min',
        progress: .58,
      ),
      SizedBox(height: 10),
      SimulatedApp(
        name: 'YouTube',
        today: '30min',
        goal: '30min',
        progress: .42,
      ),
      SizedBox(height: 14),
      InfoCard(
        icon: Icons.lock_outline,
        title: 'Privacidade',
        text: 'Nada de ler mensagens ou vídeos. Só tempo total nos aplicativos escolhidos, processado no aparelho na fase Android.',
      ),
    ],
  );
}

class SimulatedApp extends StatelessWidget {
  const SimulatedApp({
    super.key,
    required this.name,
    required this.today,
    required this.goal,
    required this.progress,
  });
  final String name;
  final String today;
  final String goal;
  final double progress;
  @override
  Widget build(BuildContext context) => DawnCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: C.ink,
                ),
              ),
            ),
            const Pill(icon: Icons.science_outlined, label: 'Simulação'),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Hoje: $today   Meta: $goal',
          style: const TextStyle(color: C.deep),
        ),
        const SizedBox(height: 10),
        Progress(value: progress),
      ],
    ),
  );
}

class JourneyPage extends StatelessWidget {
  const JourneyPage({
    super.key,
    required this.game,
    required this.onReset,
    required this.onRetake,
    required this.onToggleSounds,
    required this.onUpdateNotices,
  });
  final GameState game;
  final VoidCallback onReset;
  final VoidCallback onRetake;
  final ValueChanged<bool> onToggleSounds;
  final ValueChanged<NoticeSettings> onUpdateNotices;
  @override
  Widget build(BuildContext context) {
    final indicatedSpecies = speciesOf(game);
    final evolutions = indicatedSpecies?.evolutions;
    final stageIdx = stageIndex(game.creatureStage);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        const PageTitle(
          title: 'Jornada',
          subtitle:
              'Sua criatura, suas afinidades e a evolução em um só caminho.',
        ),
        const SizedBox(height: 14),
        DawnCard(
          child: indicatedSpecies == null
              ? const Column(
                  children: [
                    Icon(Icons.egg_outlined, size: 72, color: C.deep),
                    SizedBox(height: 10),
                    Text(
                      'Seu ovo ainda não foi revelado.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: C.ink,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Image.asset(
                      formAsset(indicatedSpecies, game.creatureStage),
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      game.petName ?? indicatedSpecies.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: C.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      game.hatched
                          ? '${formName(indicatedSpecies, game.creatureStage)} • ${stageLabel(game.creatureStage)}'
                          : indicatedSpecies.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: C.deep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      game.hatched
                          ? indicatedSpecies.passive
                          : 'Seu ovo dorme no ninho, esperando as três primeiras missões (${game.totalMissionsCompleted} de ${CreatureStage.missionsToHatch}).',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: C.deep),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          icon: Icons.egg_outlined,
          title: 'Ovo',
          text: game.hatched
              ? 'Concluído: o ovo chocou depois das três primeiras missões.'
              : 'Nasce após as três primeiras missões (${game.totalMissionsCompleted} de ${CreatureStage.missionsToHatch}).',
        ),
        const SizedBox(height: 10),
        InfoCard(
          icon: Icons.pets_outlined,
          title: 'Filhote',
          text: evolutions == null
              ? 'Níveis 1 a 9, aprendendo com você.'
              : stageIdx >= 2
              ? 'Concluído: ${evolutions[0]} cresceu com você nos níveis 1 a 9.'
              : stageIdx == 1
              ? '${game.petName ?? evolutions[0]} está aqui, crescendo com você nos níveis 1 a 9.'
              : '${evolutions[0]} cresce com você nos níveis 1 a 9.',
        ),
        const SizedBox(height: 10),
        InfoCard(
          icon: Icons.auto_awesome_outlined,
          title: 'Primeira evolução',
          text: evolutions == null
              ? 'Nível 10, com 648 XP acumulados.'
              : stageIdx >= 2
              ? 'Concluído: ${evolutions[0]} virou ${evolutions[1]} no nível 10.'
              : 'Nível 10, com 648 XP acumulados: ${evolutions[0]} vira ${evolutions[1]}.',
        ),
        const SizedBox(height: 10),
        InfoCard(
          icon: Icons.shield_outlined,
          title: 'Forma guardiã',
          text: evolutions == null
              ? 'Nível 25, com 3.168 XP acumulados e o próximo ovo liberado.'
              : stageIdx >= 3
              ? 'Concluído: ${evolutions[1]} virou ${evolutions[2]}, a forma guardiã, e o próximo ovo foi liberado.'
              : 'Nível 25, com 3.168 XP acumulados: ${evolutions[1]} vira ${evolutions[2]}, a forma guardiã, e o próximo ovo é liberado.',
        ),
        const SizedBox(height: 14),
        InfoCard(
          icon: Icons.favorite_border,
          title: 'Dias de cuidado',
          text:
              '${game.careDays} dia(s) acumulados. Qualquer XP no dia conta, sem punição por dia difícil.',
        ),
        const SizedBox(height: 10),
        InfoCard(
          icon: Icons.history,
          title: 'Histórico de 14 dias',
          text: game.history.isEmpty
              ? 'Seu histórico aparece aqui depois do primeiro dia concluído.'
              : game.history
                    .map((day) => '${day.date}: ${day.xp} XP')
                    .join('  •  '),
        ),
        const SizedBox(height: 14),
        InfoCard(
          icon: Icons.egg_outlined,
          title: 'Companheira do ninho',
          text: game.creatureName == null
              ? 'O questionário ainda vai indicar seu ovo.'
              : '${game.petName == null ? 'Ovo' : 'Nidin'} da ${game.creatureName}${game.petName == null ? '' : ', que você chamou de ${game.petName}'}, na forma ${formName(indicatedSpecies!, game.creatureStage)}. Afinidades: Lumí ${game.preferences['affinityLumi'] ?? 0}% • Naiá ${game.preferences['affinityNaia'] ?? 0}% • Brotim ${game.preferences['affinityBrotim'] ?? 0}% • Dormim ${game.preferences['affinityDormim'] ?? 0}% • Brasim ${game.preferences['affinityBrasim'] ?? 0}% • Melim ${game.preferences['affinityMelim'] ?? 0}%.',
        ),
        const SizedBox(height: 10),
        DawnCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.music_note_outlined, color: C.deep),
              title: const Text(
                'Sons',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              subtitle: const Text(
                'Soninhos curtos ao concluir missão, nascer e evoluir.',
                style: TextStyle(color: C.deep),
              ),
              value: game.preferences['soundsEnabled'] != false,
              onChanged: onToggleSounds,
            ),
          ),
        ),
        const SizedBox(height: 10),
        NoticesSettingsCard(
          game: game,
          settings: NoticeSettings.fromPrefs(game.preferences),
          onChanged: onUpdateNotices,
        ),
        const SizedBox(height: 10),
        if (game.preferences['questionnaireRetakeUsed'] != true)
          OutlinedButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.replay),
            label: const Text('Refazer questionário uma vez'),
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Reiniciar progresso de teste'),
        ),
      ],
    );
  }
}
