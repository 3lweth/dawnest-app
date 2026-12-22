import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'affinity.dart';
import 'creature_data.dart';
import 'game_rules.dart';
import 'notice_service.dart';
import 'ui_kit.dart';

class NestPage extends StatefulWidget {
  const NestPage({
    super.key,
    required this.game,
    required this.onSeenXp,
    this.notices = const [],
    this.onNoticeDoNow,
    this.onNoticeSnooze,
    this.onNoticeSilence,
  });

  final GameState game;

  /// Chamado quando o ninho mostra a comemoração do XP novo, para o
  /// aplicativo guardar até onde o jogador já viu.
  final ValueChanged<int> onSeenXp;

  /// Avisos simulados pendentes do Nidin (etapa 6).
  final List<SimNotice> notices;
  final ValueChanged<SimNotice>? onNoticeDoNow;
  final ValueChanged<SimNotice>? onNoticeSnooze;
  final VoidCallback? onNoticeSilence;

  @override
  State<NestPage> createState() => _NestPageState();
}

class _NestPageState extends State<NestPage> with TickerProviderStateMixin {
  late final AnimationController _sway;
  late final AnimationController _bounce;
  late final AnimationController _sparkles;
  String? _tapLine;
  bool _heartVisible = false;
  bool _celebrated = false;

  @override
  void initState() {
    super.initState();
    _sway = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _sparkles = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    final seen =
        (widget.game.preferences['lastNestXpSeen'] as num?)?.toInt() ?? 0;
    if (widget.game.xpToday > seen && widget.game.xpToday > 0) {
      _celebrated = true;
      _sparkles.forward();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSeenXp(widget.game.xpToday);
      });
    }
  }

  @override
  void didUpdateWidget(NestPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.game.xpToday != widget.game.xpToday) {
      _tapLine = null;
      final seen =
          (widget.game.preferences['lastNestXpSeen'] as num?)?.toInt() ?? 0;
      if (widget.game.xpToday > seen && !_celebrated) {
        _celebrated = true;
        _sparkles.forward(from: 0);
        widget.onSeenXp(widget.game.xpToday);
      }
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    _bounce.dispose();
    _sparkles.dispose();
    super.dispose();
  }

  void _onTapCreature() {
    final species = speciesOf(widget.game);
    if (species == null) return;
    // No ovo, nada de fala: tocar mostra uma narração sobre ele.
    final pick = !widget.game.hatched
        ? eggNarrationFor(game: widget.game, species: species)
        : () {
            final lines = profileOf(species)
                .linesFor(widget.game.creatureStage)
                .tapLines;
            return lines[math.Random().nextInt(lines.length)];
          }();
    setState(() {
      _tapLine = pick;
      _heartVisible = true;
    });
    _bounce.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _heartVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final species = speciesOf(game);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        if (widget.notices.isNotEmpty) ...[
          NoticeArea(
            notices: widget.notices,
            onDoNow: widget.onNoticeDoNow,
            onSnooze: widget.onNoticeSnooze,
            onSilence: widget.onNoticeSilence,
          ),
          const SizedBox(height: 16),
        ],
        LevelCard(game: game),
        const SizedBox(height: 16),
        _scene(context, species),
        const SizedBox(height: 16),
        if (!game.hatched)
          InfoCard(
            icon: Icons.egg_outlined,
            title: 'Rumo ao nascimento',
            text:
                '${game.totalMissionsCompleted} de ${CreatureStage.missionsToHatch} missões concluídas. '
                'A cada missão, o ovo brilha e balança um pouco mais.',
          )
        else if (species != null)
          InfoCard(
            icon: Icons.favorite_border,
            title: '${game.petName} • ${formName(species, game.creatureStage)}',
            text: species.passive,
          ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.flag_outlined,
          title: 'Próxima missão',
          text: () {
            final next = game.missions
                .where((mission) => !mission.isComplete)
                .firstOrNull;
            if (next != null) {
              return '${next.title}. Vale ${next.xp} XP no seu plano de hoje.';
            }
            if (game.missions.isNotEmpty) {
              return 'Plano de hoje completo. Seu ninho sentiu cada cuidado.';
            }
            return 'Crie suas missões na aba Missões e marque os dias em que elas aparecem.';
          }(),
        ),
      ],
    );
  }

  Widget _scene(BuildContext context, CreatureSpecies? species) {
    final game = widget.game;
    final hour = DateTime.now().hour;
    final line =
        _tapLine ??
        (species == null
            ? 'Seis ovos possíveis dormem na Névoa do Feed.'
            : creatureLine(game: game, species: species, hour: hour));
    final hatchProgress =
        (game.totalMissionsCompleted / CreatureStage.missionsToHatch).clamp(
          0.0,
          1.0,
        );
    return DawnCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const SizedBox(height: 356, width: double.infinity),
            // Brilho atrás do ovo, que cresce rumo ao nascimento.
            if (!game.hatched && species != null)
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: 190 + 60 * hatchProgress,
                    height: 190 + 60 * hatchProgress,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFE9A8)
                              .withValues(alpha: 0.25 + 0.45 * hatchProgress),
                          const Color(0xFFFFE9A8).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 16,
              left: 10,
              right: 10,
              child: species == null
                  ? Image.asset(
                      'assets/ovos-sem-fundo.webp',
                      height: 210,
                      fit: BoxFit.contain,
                    )
                  : GestureDetector(
                      onTap: _onTapCreature,
                      child: _creatureImage(species),
                    ),
            ),
            // Névoa do Feed: véu claro, quase branco acinzentado,
            // concentrado nas bordas e nos cantos, com o centro
            // transparente para nunca tingir a cena nem a criatura.
            // Clareia com o progresso, nunca escurece.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.05,
                      stops: const [0.0, 0.55, 1.0],
                      colors: [
                        const Color(0xFFF4F2F7).withValues(alpha: 0),
                        const Color(0xFFF4F2F7).withValues(alpha: 0),
                        const Color(0xFFF4F2F7)
                            .withValues(alpha: game.nestFogOpacity),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_celebrated)
              Positioned.fill(
                child: IgnorePointer(child: _Sparkles(animation: _sparkles)),
              ),
            Positioned(
              top: 88,
              right: 52,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _heartVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(
                    Icons.favorite,
                    color: Color(0xFFE86A92),
                    size: 30,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: C.ink,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _creatureImage(CreatureSpecies species) {
    final game = widget.game;
    final asset = formAsset(species, game.creatureStage);
    final Widget image;
    if (!game.hatched) {
      // O ovo balança mais conforme as missões o aproximam do nascimento.
      final amplitude =
          0.012 + 0.028 * (game.totalMissionsCompleted.clamp(0, 3) / 3);
      image = AnimatedBuilder(
        animation: _sway,
        builder: (context, child) => Transform.rotate(
          angle: math.sin(_sway.value * math.pi * 2) * amplitude,
          alignment: Alignment.bottomCenter,
          child: child,
        ),
        child: Image.asset(asset, height: 215, fit: BoxFit.contain),
      );
    } else if (game.creatureStage == CreatureStage.filhote) {
      image = Image.asset(asset, height: 215, fit: BoxFit.contain);
    } else {
      // Formas jovem e guardiã são arte estática: respiração por escala.
      image = AnimatedBuilder(
        animation: _sway,
        builder: (context, child) => Transform.scale(
          scale: 1 + 0.018 * math.sin(_sway.value * math.pi * 2),
          child: child,
        ),
        child: Image.asset(asset, height: 225, fit: BoxFit.contain),
      );
    }
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, child) {
        final t = _bounce.value;
        final lift = math.sin(t * math.pi) * -12.0;
        return Transform.translate(offset: Offset(0, lift), child: child);
      },
      child: image,
    );
  }
}

class LevelCard extends StatelessWidget {
  const LevelCard({super.key, required this.game});
  final GameState game;
  @override
  Widget build(BuildContext context) {
    final progress = game.levelProgress;
    final species = speciesOf(game);
    final title =
        game.petName ??
        (game.creatureName == null
            ? 'Seu ninho'
            : 'Ovo da ${game.creatureName}');
    final subtitle = species == null
        ? 'O questionário vai indicar qual ovo combina com você.'
        : game.hatched
        ? '${formName(species, game.creatureStage)} • ${stageLabel(game.creatureStage)} da espécie ${species.name}. Cresce com o seu cuidado, um dia de cada vez.'
        : 'Sua criatura cresce com o seu cuidado, um dia de cada vez.';
    return DawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: C.ink,
                  ),
                ),
              ),
              Pill(icon: Icons.star, label: 'Nível ${progress.level}'),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: C.deep)),
          const SizedBox(height: 14),
          Progress(value: progress.fraction),
          const SizedBox(height: 8),
          Text(
            '${game.xpToday} de 100 XP hoje  •  ${progress.xpInLevel} de ${progress.xpForNextLevel} XP para o nível ${progress.level + 1}',
            style: const TextStyle(fontWeight: FontWeight.w700, color: C.ink),
          ),
        ],
      ),
    );
  }
}

/// Chuva curta de brilhos quando o jogador volta ao ninho com XP novo.
class _Sparkles extends StatelessWidget {
  const _Sparkles({required this.animation});
  final Animation<double> animation;

  static const _dots = <(double, double, double, double)>[
    // (ângulo, distância, tamanho, atraso)
    (0.2, 90, 7, 0.0),
    (0.7, 120, 5, 0.08),
    (1.2, 80, 6, 0.04),
    (1.8, 130, 7, 0.12),
    (2.4, 95, 5, 0.02),
    (2.9, 115, 6, 0.1),
    (3.5, 85, 7, 0.06),
    (4.0, 125, 5, 0.0),
    (4.5, 100, 6, 0.14),
    (5.0, 80, 5, 0.05),
    (5.5, 118, 7, 0.09),
    (6.0, 92, 6, 0.03),
  ];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = animation.value;
      if (t == 0 || t == 1) return const SizedBox.shrink();
      return Stack(
        children: [
          for (final (angle, dist, size, delay) in _dots)
            Positioned(
              left: 0,
              right: 0,
              top: 120,
              child: Center(
                child: Transform.translate(
                  offset: Offset(
                    math.cos(angle) * dist * ((t - delay).clamp(0.0, 1.0)),
                    math.sin(angle) * dist * ((t - delay).clamp(0.0, 1.0)) -
                        30 * t,
                  ),
                  child: Opacity(
                    opacity: (1 - t).clamp(0.0, 1.0),
                    child: Icon(
                      Icons.auto_awesome,
                      size: size * 2.2,
                      color: const Color(0xFFF2B544),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Área de avisos simulados no topo do ninho (etapa 6). Na web, a
/// entrega é simulada: os avisos viram cartões aqui dentro do app.
class NoticeArea extends StatelessWidget {
  const NoticeArea({
    super.key,
    required this.notices,
    required this.onDoNow,
    required this.onSnooze,
    required this.onSilence,
  });

  final List<SimNotice> notices;
  final ValueChanged<SimNotice>? onDoNow;
  final ValueChanged<SimNotice>? onSnooze;
  final VoidCallback? onSilence;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Icon(Icons.notifications_active_outlined, color: C.deep),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Avisos do seu Nidin',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: C.ink,
              ),
            ),
          ),
          Pill(
            icon: Icons.notifications,
            label: notices.length == 1 ? '1 aviso' : '${notices.length} avisos',
          ),
        ],
      ),
      const SizedBox(height: 10),
      for (final notice in notices) ...[
        NoticeCard(
          notice: notice,
          onDoNow: onDoNow,
          onSnooze: onSnooze,
          onSilence: onSilence,
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

/// Cartão de um aviso simulado, com as ações do jogador.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    this.onDoNow,
    this.onSnooze,
    this.onSilence,
  });

  final SimNotice notice;
  final ValueChanged<SimNotice>? onDoNow;
  final ValueChanged<SimNotice>? onSnooze;
  final VoidCallback? onSilence;

  @override
  Widget build(BuildContext context) {
    final hour = notice.time.hour.toString().padLeft(2, '0');
    final minute = notice.time.minute.toString().padLeft(2, '0');
    return DawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Pill(
                icon: Icons.science_outlined,
                label: 'Simulação de aviso',
              ),
              Text(
                '$hour:$minute',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: C.deep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notice.message,
            style: const TextStyle(color: C.ink, height: 1.4),
          ),
          if (notice.missionTitle != null) ...[
            const SizedBox(height: 8),
            Text(
              'Missão sugerida: ${notice.missionTitle}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: C.deep,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!notice.isCongrats)
                FilledButton.icon(
                  onPressed: onDoNow == null ? null : () => onDoNow!(notice),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Fazer agora'),
                ),
              OutlinedButton.icon(
                onPressed: onSnooze == null ? null : () => onSnooze!(notice),
                icon: const Icon(Icons.snooze, size: 18),
                label: const Text('Adiar'),
              ),
              TextButton.icon(
                onPressed: onSilence,
                icon: const Icon(Icons.notifications_off_outlined, size: 18),
                label: const Text('Silenciar hoje'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
