import 'package:material_ui/material_ui.dart';

import 'affinity.dart';
import 'creature_data.dart';
import 'game_rules.dart';
import 'sound_cues.dart';
import 'ui_kit.dart';

/// Silhueta de uma imagem: mantém o formato (alfa) e pinta tudo de escuro.
Widget silhouetteImage(String asset, {double height = 90}) => ColorFiltered(
  colorFilter: const ColorFilter.mode(Color(0xFF55496E), BlendMode.srcIn),
  child: Image.asset(asset, height: height, fit: BoxFit.contain),
);

class GlossaryPage extends StatelessWidget {
  const GlossaryPage({super.key, required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final mine = speciesOf(game);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        const PageTitle(
          title: 'Glossário',
          subtitle: 'Os Nidins que você já conhece e os que ainda dormem na Névoa do Feed. Cada forma nova se revela quando a sua criatura chega lá.',
        ),
        const SizedBox(height: 14),
        for (final species in CreatureSpecies.values) ...[
          if (species == mine)
            _MySpeciesCard(game: game, species: species)
          else
            _LockedSpeciesCard(species: species),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _MySpeciesCard extends StatelessWidget {
  const _MySpeciesCard({required this.game, required this.species});
  final GameState game;
  final CreatureSpecies species;

  @override
  Widget build(BuildContext context) {
    final profile = profileOf(species);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          SoundCues.play(SoundCues.glossaryUnlock);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SpeciesDetailPage(game: game, species: species),
            ),
          );
        },
        child: DawnCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                formAsset(species, game.creatureStage),
                height: 92,
                width: 92,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            species.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: C.ink,
                            ),
                          ),
                        ),
                        const Pill(icon: Icons.favorite, label: 'Seu Nidin'),
                      ],
                    ),
                    Text(
                      species.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: C.deep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.essence,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: C.deep, height: 1.35),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Toque para abrir a ficha completa',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: C.deep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockedSpeciesCard extends StatelessWidget {
  const _LockedSpeciesCard({required this.species});
  final CreatureSpecies species;

  @override
  Widget build(BuildContext context) {
    final profile = profileOf(species);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Um ovo misterioso'),
            content: Text(
              '${profile.affinityHint}\n\nO que sai deste ovo continua segredo. '
              'Nidins de outras afinidades aparecem mais adiante na jornada.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Voltar ao ninho'),
              ),
            ],
          ),
        ),
        child: DawnCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              silhouetteImage(
                'assets/eggs/${species.assetKey}.webp',
                height: 92,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '???',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: C.ink,
                      ),
                    ),
                    SizedBox(height: 6),
                    _HintText(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText();
  @override
  Widget build(BuildContext context) => const Text(
    'Ainda dorme na névoa. Toque para sentir a pista deste ovo.',
    style: TextStyle(color: C.deep, height: 1.35),
  );
}

class SpeciesDetailPage extends StatelessWidget {
  const SpeciesDetailPage({
    super.key,
    required this.game,
    required this.species,
  });

  final GameState game;
  final CreatureSpecies species;

  @override
  Widget build(BuildContext context) {
    final profile = profileOf(species);
    final currentIndex = stageIndex(game.creatureStage);
    return Scaffold(
      appBar: AppBar(
        title: Text(species.name),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                DawnCard(
                  child: Column(
                    children: [
                      Image.asset(
                        formAsset(species, game.creatureStage),
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        game.petName ?? species.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: C.ink,
                        ),
                      ),
                      Text(
                        '${species.name} • ${species.title} • ${stageLabel(game.creatureStage)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: C.deep,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                InfoCard(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Essência',
                  text: profile.essence,
                ),
                const SizedBox(height: 10),
                InfoCard(
                  icon: Icons.psychology_outlined,
                  title: 'Personalidade',
                  text: profile.personality,
                ),
                const SizedBox(height: 10),
                InfoCard(
                  icon: Icons.flag_outlined,
                  title: 'Missões favoritas',
                  text: '${profile.favoriteMissions}. ${species.passive}',
                ),
                const SizedBox(height: 10),
                if (!game.hatched)
                  InfoCard(
                    icon: Icons.egg_outlined,
                    title: 'Sobre o ovo',
                    text: profile.eggNarrations.calm,
                  )
                else
                  InfoCard(
                    icon: Icons.chat_bubble_outline,
                    title: 'Frase típica',
                    text:
                        '“${profile.linesFor(game.creatureStage).goodMorning}”',
                  ),
                const SizedBox(height: 16),
                const Text(
                  'Linha evolutiva',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: C.ink,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < 3; i++) ...[
                  _EvolutionEntry(
                    species: species,
                    formIndex: i,
                    unlocked: currentIndex >= i + 1,
                    description: profile.formDescriptions[i],
                    current: currentIndex == i + 1,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EvolutionEntry extends StatelessWidget {
  const _EvolutionEntry({
    required this.species,
    required this.formIndex,
    required this.unlocked,
    required this.description,
    required this.current,
  });

  final CreatureSpecies species;

  /// 0 filhote, 1 jovem, 2 guardiã.
  final int formIndex;
  final bool unlocked;
  final String description;
  final bool current;

  String get _stage => switch (formIndex) {
    0 => CreatureStage.filhote,
    1 => CreatureStage.jovem,
    _ => CreatureStage.guardia,
  };

  String get _requirement => switch (formIndex) {
    0 => 'Nasce após as três primeiras missões.',
    1 => 'Evolui no nível ${CreatureStage.levelToYoung}.',
    _ => 'Evolui no nível ${CreatureStage.levelToGuardian}.',
  };

  @override
  Widget build(BuildContext context) {
    final asset = formAsset(species, _stage);
    return DawnCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          unlocked
              ? Image.asset(asset, height: 84, width: 84, fit: BoxFit.contain)
              : silhouetteImage(asset, height: 84),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        unlocked ? species.evolutions[formIndex] : '???',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: C.ink,
                        ),
                      ),
                    ),
                    if (current)
                      const Pill(icon: Icons.place, label: 'Forma atual'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  unlocked ? description : _requirement,
                  style: const TextStyle(color: C.deep, height: 1.35),
                ),
                if (unlocked) ...[
                  const SizedBox(height: 6),
                  Text(
                    '“${profileOf(species).linesFor(_stage).goodMorning}”',
                    style: const TextStyle(
                      color: C.ink,
                      height: 1.35,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
