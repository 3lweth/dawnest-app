import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'affinity.dart';
import 'creature_data.dart';
import 'game_rules.dart';
import 'sound_cues.dart';
import 'ui_kit.dart';

/// Nascimento: o ovo racha, o filhote aparece e o jogador escolhe o nome.
class HatchPage extends StatefulWidget {
  const HatchPage({super.key, required this.game, required this.onHatch});

  final GameState game;
  final ValueChanged<String> onHatch;

  @override
  State<HatchPage> createState() => _HatchPageState();
}

class _HatchPageState extends State<HatchPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake;
  final _nameController = TextEditingController();
  bool _cracked = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SoundCues.play(SoundCues.eggCrack);
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    )..repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _cracked = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shake.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final species = speciesOf(widget.game);
    if (species == null) return const SizedBox.shrink();
    final name = _nameController.text.trim();
    final canConfirm = name.isNotEmpty && name.length <= 16;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const PageTitle(
          title: 'Algo está acontecendo…',
          subtitle: 'Três missões de cuidado acordaram o ovo do ninho.',
        ),
        const SizedBox(height: 20),
        DawnCard(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
          child: _cracked
              ? Image.asset(
                  'assets/babies/${species.assetKey}.webp',
                  height: 230,
                  fit: BoxFit.contain,
                )
              : AnimatedBuilder(
                  animation: _shake,
                  builder: (context, child) => Transform.rotate(
                    angle: _shake.value * 0.09 - 0.045,
                    alignment: Alignment.bottomCenter,
                    child: child,
                  ),
                  child: Image.asset(
                    'assets/eggs/${species.assetKey}.webp',
                    height: 230,
                    fit: BoxFit.contain,
                  ),
                ),
        ),
        const SizedBox(height: 18),
        if (!_cracked)
          const Text(
            'O ovo está rachando…',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: C.ink,
            ),
          )
        else ...[
          Text(
            'Nasceu! É ${species.name == 'Naiá' || species.name == 'Lumí' || species.name == 'Melim' ? 'uma' : 'um'} ${species.name}!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: C.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            profileOf(species).essence,
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 18),
          const Text(
            'Que nome você dá para o seu Nidin?',
            style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('pet-name-field'),
            controller: _nameController,
            maxLength: 16,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Nome do seu Nidin',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: canConfirm
                ? () {
                    SoundCues.play(SoundCues.hatch);
                    widget.onHatch(name);
                  }
                : null,
            icon: const Icon(Icons.favorite),
            label: const Text('É esse o nome'),
          ),
        ],
      ],
    );
  }
}

/// Evolução: brilho, forma nova e a frase de evolução da ficha.
class EvolutionPage extends StatefulWidget {
  const EvolutionPage({
    super.key,
    required this.game,
    required this.toStage,
    required this.onDone,
  });

  final GameState game;
  final String toStage;
  final VoidCallback onDone;

  @override
  State<EvolutionPage> createState() => _EvolutionPageState();
}

class _EvolutionPageState extends State<EvolutionPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow;
  bool _revealed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SoundCues.play(SoundCues.evolution);
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _revealed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final species = speciesOf(widget.game);
    if (species == null) return const SizedBox.shrink();
    final fromStage = widget.game.creatureStage;
    final fromName = formName(species, fromStage);
    final toName = formName(species, widget.toStage);
    final shownStage = _revealed ? widget.toStage : fromStage;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        PageTitle(
          title: _revealed ? 'Evolução!' : 'Algo está acontecendo…',
          subtitle: _revealed
              ? 'A luz das suas missões transformou o seu Nidin.'
              : 'Seu Nidin está brilhando mais forte…',
        ),
        const SizedBox(height: 20),
        DawnCard(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
          child: AnimatedBuilder(
            animation: _glow,
            builder: (context, child) => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF2B544)
                        .withValues(alpha: 0.25 + 0.35 * _glow.value),
                    blurRadius: 60 + 30 * _glow.value,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: child,
            ),
            child: Transform.scale(
              scale: _revealed ? 1.0 : 0.94,
              child: Image.asset(
                formAsset(species, shownStage),
                height: 240,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (!_revealed)
          const Text(
            'Uma luz quente envolve o ninho…',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: C.ink,
            ),
          )
        else ...[
          Text(
            '$fromName virou $toName!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: C.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            profileOf(species).evolutionLine,
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: widget.onDone,
            icon: const Icon(Icons.auto_awesome),
            label: Text('Que lindo, $toName!'),
          ),
        ],
      ],
    );
  }
}
