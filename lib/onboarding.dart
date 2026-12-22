import 'package:material_ui/material_ui.dart';

import 'affinity.dart';
import 'game_rules.dart';

typedef OnboardingComplete = void Function(GameState state);

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.game,
    required this.onComplete,
    this.retake = false,
  });

  final GameState game;
  final OnboardingComplete onComplete;
  final bool retake;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late int step;

  String? reason;
  final activities = <String>{};
  final distribution = <String, int>{
    'criar': 20,
    'cuidar': 20,
    'mover': 20,
    'organizar': 15,
    'pausa': 10,
    'conectar': 15,
  };
  String? obstacle;
  String? feeling;
  String? rhythm;
  String? phoneMoment;
  CreatureSpecies? tieBreaker;

  @override
  void initState() {
    super.initState();
    step = widget.retake ? 1 : 0;
  }

  QuestionnaireAnswers get answers => QuestionnaireAnswers(
    reason: reason ?? 'videos',
    activities: activities.toList(),
    xpDistribution: distribution,
    obstacle: obstacle ?? 'constancia',
    feeling: feeling ?? 'orgulhoso',
    rhythm: rhythm ?? 'equilibrado',
    phoneMoment: phoneMoment ?? 'noite',
    tieBreaker: tieBreaker,
  );

  AffinityResult get result => calculateAffinity(answers);
  int get distributionTotal =>
      distribution.values.fold(0, (sum, value) => sum + value);

  bool get canContinue => switch (step) {
    1 => reason != null,
    2 => activities.isNotEmpty && activities.length <= 3,
    3 => distributionTotal == 100,
    4 => obstacle != null,
    5 => feeling != null,
    6 => rhythm != null,
    7 => phoneMoment != null,
    8 => tieBreaker != null,
    _ => true,
  };

  void next() {
    if (!canContinue) return;
    setState(() {
      if (step == 7) {
        step = result.needsTieBreaker ? 8 : 9;
      } else if (step == 8) {
        step = 9;
      } else {
        step++;
      }
    });
  }

  void back() {
    if (step == 0 || (widget.retake && step == 1)) return;
    setState(() {
      if (step == 9 && !result.needsTieBreaker) {
        step = 7;
      } else {
        step--;
      }
    });
  }

  void finish() {
    final affinity = result;
    final prefs = <String, Object?>{
      ...widget.game.preferences,
      'onboardingComplete': true,
      'species': affinity.species.name,
      'affinityLumi': affinity.percentages[CreatureSpecies.lumi],
      'affinityNaia': affinity.percentages[CreatureSpecies.naia],
      'affinityBrotim': affinity.percentages[CreatureSpecies.brotim],
      'affinityDormim': affinity.percentages[CreatureSpecies.dormim],
      'affinityBrasim': affinity.percentages[CreatureSpecies.brasim],
      'affinityMelim': affinity.percentages[CreatureSpecies.melim],
      'rhythm': rhythm,
      'phoneMoment': phoneMoment,
      'xpDistribution': distribution,
      'questionnaireRetakeUsed':
          widget.retake ||
          (widget.game.preferences['questionnaireRetakeUsed'] as bool? ??
              false),
    };
    // Campos antigos de personagem e classe nao fazem mais parte do fluxo.
    prefs.remove('presentation');
    prefs.remove('palette');
    prefs.remove('hairStyle');
    prefs.remove('blush');
    prefs.remove('freckles');
    prefs.remove('suggestedClass');
    widget.onComplete(
      widget.game.copyWith(
        creatureName: affinity.species.name,
        preferences: prefs,
      ),
    );
  }

  Widget _navigationButtons() => Row(
    children: [
      if (step > 0 && !(widget.retake && step == 1))
        OutlinedButton(onPressed: back, child: const Text('Voltar')),
      const SizedBox(width: 12),
      Expanded(
        child: FilledButton(
          onPressed: canContinue ? (step == 9 ? finish : next) : null,
          child: Text(switch (step) {
            0 => 'Começar minha jornada',
            7 => result.needsTieBreaker ? 'Continuar' : 'Revelar meu ovo',
            8 => 'Revelar meu ovo',
            9 => 'Entrar no ninho',
            _ => 'Continuar',
          }),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        LinearProgressIndicator(
          value: (step + 1) / 10,
          minHeight: 8,
          borderRadius: BorderRadius.circular(99),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: KeyedSubtree(key: ValueKey(step), child: _stepContent()),
        ),
        const SizedBox(height: 20),
        _navigationButtons(),
      ],
    );
  }

  Widget _stepContent() {
    return switch (step) {
      0 => _welcome(),
      1 => _singleChoice(
        title: 'Por que você chegou ao Dawnest?',
        subtitle: 'Sem resposta certa. É só o ninho conhecendo você.',
        value: reason,
        options: const {
          'aprender': 'Quero aprender e criar mais',
          'cuidar': 'Quero cuidar melhor de mim',
          'mover': 'Quero me movimentar e sair mais',
          'dormir': 'Quero dormir melhor e largar o celular à noite',
          'conectar': 'Quero conviver mais com quem eu gosto',
          'videos': 'Quero sair dos vídeos curtos',
          'rotina': 'Quero organizar minha rotina',
        },
        onChanged: (value) => setState(() => reason = value),
      ),
      2 => _activities(),
      3 => _distribution(),
      4 => _singleChoice(
        title: 'O que mais atrapalha hoje?',
        subtitle: 'Isso ajuda o Dawnest a sugerir missões do tamanho certo.',
        value: obstacle,
        options: const {
          'mente': 'Minha mente fica presa e distraída',
          'ansiedade': 'Ansiedade, cansaço ou dificuldade para descansar',
          'energia': 'Falta de energia para começar a me mexer',
          'noite': 'Não consigo largar o celular à noite',
          'sozinho': 'Fico no celular porque me sinto sozinho',
          'bagunca': 'A bagunça ao meu redor me trava',
          'constancia': 'Falta de constância',
          'tempo': 'Falta de tempo',
        },
        onChanged: (value) => setState(() => obstacle = value),
      ),
      5 => _singleChoice(
        title: 'Como você quer se sentir no fim do dia?',
        subtitle: 'Escolha a sensação que mais chama você.',
        value: feeling,
        options: const {
          'inspirado': 'Inspirado',
          'calmo': 'Calmo e leve',
          'energizado': 'Energizado',
          'descansado': 'Descansado, depois de uma noite boa',
          'conectado': 'Perto de quem eu gosto',
          'organizado': 'Com tudo organizado e no lugar',
          'orgulhoso': 'Orgulhoso por ter cuidado de mim',
        },
        onChanged: (value) => setState(() => feeling = value),
      ),
      6 => _singleChoice(
        title: 'Qual ritmo combina com você?',
        subtitle: 'Você pode mudar depois, sem perder progresso.',
        value: rhythm,
        options: const {
          'leve': 'Leve, missões de 5 a 15 minutos',
          'equilibrado': 'Equilibrado, missões de 15 a 30 minutos',
          'intenso': 'Intenso, missões de 30 a 60 minutos',
        },
        onChanged: (value) => setState(() => rhythm = value),
      ),
      7 => _singleChoice(
        title: 'Quando o celular mais te prende?',
        subtitle: 'O Dawnest vai sugerir pausas nesses momentos.',
        value: phoneMoment,
        options: const {
          'acordar': 'Ao acordar',
          'trabalho': 'Durante o trabalho ou estudo',
          'transporte': 'No transporte ou em filas',
          'noite': 'À noite',
          'dormir': 'Antes de dormir',
        },
        onChanged: (value) => setState(() => phoneMoment = value),
      ),
      8 => _tieBreaker(),
      _ => _eggReveal(),
    };
  }

  Widget _welcome() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Bem-vindo ao Dawnest',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Color(0xFF352A4D),
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Responda ao questionário de afinidade, receba o ovo que ouviu o seu chamado e cuide da sua criatura cumprindo missões fora do celular.',
        style: TextStyle(fontSize: 17, height: 1.45, color: Color(0xFF6F5AA8)),
      ),
      const SizedBox(height: 18),
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/ovos-ninho.webp',
          height: 320,
          width: double.infinity,
          fit: BoxFit.cover,
          alignment: const Alignment(0, 0.4),
        ),
      ),
    ],
  );

  Widget _activities() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _Title(
        'O que você gostaria de fazer mais?',
        'Escolha até três atividades.',
      ),
      for (final activity in activityOptions)
        Card(
          child: CheckboxListTile(
            title: Text(activity.label),
            value: activities.contains(activity.id),
            onChanged: (checked) {
              setState(() {
                if (checked == true && activities.length < 3) {
                  activities.add(activity.id);
                } else {
                  activities.remove(activity.id);
                }
              });
            },
          ),
        ),
      Text(
        '${activities.length} de 3 escolhidas',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ],
  );

  Widget _distribution() {
    const labels = {
      'criar': 'Criar e aprender',
      'cuidar': 'Cuidar de mim',
      'mover': 'Mover e sair',
      'organizar': 'Organizar minha vida',
      'pausa': 'Pausa digital',
      'conectar': 'Conectar e conviver',
    };
    const presets = {
      'Equilibrado': {
        'criar': 20,
        'cuidar': 20,
        'mover': 20,
        'organizar': 15,
        'pausa': 10,
        'conectar': 15,
      },
      'Criativo': {
        'criar': 45,
        'cuidar': 15,
        'mover': 10,
        'organizar': 10,
        'pausa': 10,
        'conectar': 10,
      },
      'Autocuidado': {
        'criar': 10,
        'cuidar': 40,
        'mover': 10,
        'organizar': 15,
        'pausa': 15,
        'conectar': 10,
      },
      'Movimento': {
        'criar': 10,
        'cuidar': 15,
        'mover': 45,
        'organizar': 10,
        'pausa': 10,
        'conectar': 10,
      },
      'Boa noite': {
        'criar': 10,
        'cuidar': 20,
        'mover': 10,
        'organizar': 10,
        'pausa': 40,
        'conectar': 10,
      },
      'Pessoas queridas': {
        'criar': 10,
        'cuidar': 15,
        'mover': 15,
        'organizar': 10,
        'pausa': 10,
        'conectar': 40,
      },
      'Casa em ordem': {
        'criar': 10,
        'cuidar': 15,
        'mover': 15,
        'organizar': 40,
        'pausa': 10,
        'conectar': 10,
      },
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Title(
          'Como você quer dividir seus 100 XP?',
          'Use os botões em passos de 5 XP ou escolha um modelo.',
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final preset in presets.entries)
              ActionChip(
                label: Text(preset.key),
                onPressed: () => setState(() {
                  distribution
                    ..clear()
                    ..addAll(preset.value);
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final entry in labels.entries)
          Card(
            child: ListTile(
              title: Text(entry.value),
              subtitle: LinearProgressIndicator(
                value: distribution[entry.key]! / 100,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: distribution[entry.key]! >= 5
                        ? () => setState(
                            () => distribution[entry.key] =
                                distribution[entry.key]! - 5,
                          )
                        : null,
                  ),
                  Text(
                    '${distribution[entry.key]} XP',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(
                      () => distribution[entry.key] =
                          distribution[entry.key]! + 5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Text(
          distributionTotal == 100
              ? 'Perfeito, fechou 100 XP.'
              : 'Total atual: $distributionTotal de 100 XP.',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: distributionTotal == 100
                ? Colors.green.shade700
                : Colors.red.shade700,
          ),
        ),
      ],
    );
  }

  Widget _singleChoice({
    required String title,
    required String subtitle,
    required String? value,
    required Map<String, String> options,
    required ValueChanged<String> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _Title(title, subtitle),
      for (final option in options.entries)
        Card(
          color: value == option.key ? const Color(0xFFE8DFFB) : null,
          child: ListTile(
            title: Text(option.value),
            trailing: Icon(
              value == option.key ? Icons.check_circle : Icons.circle_outlined,
            ),
            onTap: () => onChanged(option.key),
          ),
        ),
    ],
  );

  Widget _tieBreaker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _Title(
        'Você ganhou 20 minutos livres',
        'O que parece mais gostoso agora?',
      ),
      for (final species in result.tied)
        Card(
          color: tieBreaker == species ? const Color(0xFFE8DFFB) : null,
          child: ListTile(
            title: Text(species.tieBreakerScene),
            trailing: Icon(
              tieBreaker == species
                  ? Icons.check_circle
                  : Icons.circle_outlined,
            ),
            onTap: () => setState(() => tieBreaker = species),
          ),
        ),
    ],
  );

  Widget _eggReveal() {
    final affinity = result;
    final species = affinity.species;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(
          'Um ovo ouviu o seu chamado',
          'O ninho escolheu uma companheira para você.',
        ),
        Center(
          child: Image.asset(
            'assets/eggs/${species.assetKey}.webp',
            height: 230,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Ovo da ${species.name}',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFF352A4D),
          ),
        ),
        Text(
          species.title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6F5AA8),
          ),
        ),
        const SizedBox(height: 10),
        Text(species.eggDescription, style: const TextStyle(height: 1.45)),
        const SizedBox(height: 8),
        Text(
          species.passive,
          style: const TextStyle(height: 1.45, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 18),
        for (final item in CreatureSpecies.values) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text('${affinity.percentages[item]}%'),
            ],
          ),
          LinearProgressIndicator(
            value: affinity.percentages[item]! / 100,
            minHeight: 10,
            borderRadius: BorderRadius.circular(99),
          ),
          const SizedBox(height: 12),
        ],
        const Text(
          'O ovo nasce depois das suas três primeiras missões. As outras afinidades ficam guardadas para desbloquear os outros ovos depois.',
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, this.subtitle);
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: Color(0xFF352A4D),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 16,
            height: 1.4,
            color: Color(0xFF6F5AA8),
          ),
        ),
      ],
    ),
  );
}
