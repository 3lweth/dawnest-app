enum CreatureSpecies { lumi, naia, brotim, dormim, brasim, melim }

extension CreatureSpeciesInfo on CreatureSpecies {
  String get name => switch (this) {
    CreatureSpecies.lumi => 'Lumí',
    CreatureSpecies.naia => 'Naiá',
    CreatureSpecies.brotim => 'Brotim',
    CreatureSpecies.dormim => 'Dormim',
    CreatureSpecies.brasim => 'Brasim',
    CreatureSpecies.melim => 'Melim',
  };

  String get assetKey => switch (this) {
    CreatureSpecies.lumi => 'lumi',
    CreatureSpecies.naia => 'naia',
    CreatureSpecies.brotim => 'brotim',
    CreatureSpecies.dormim => 'dormim',
    CreatureSpecies.brasim => 'brasim',
    CreatureSpecies.melim => 'melim',
  };

  String get title => switch (this) {
    CreatureSpecies.lumi => 'Luz e Criatividade',
    CreatureSpecies.naia => 'Água e Autocuidado',
    CreatureSpecies.brotim => 'Natureza e Movimento',
    CreatureSpecies.dormim => 'Sono e Pausa Digital',
    CreatureSpecies.brasim => 'Fogo e Conexão',
    CreatureSpecies.melim => 'Terra e Organização',
  };

  String get eggDescription => switch (this) {
    CreatureSpecies.lumi => 'Um ovo lavanda e creme, com estrelas douradas e uma lanterninha brilhando no centro.',
    CreatureSpecies.naia => 'Um ovo azul água e creme, com bolhas, flores de lótus e um botão de lótus no topo.',
    CreatureSpecies.brotim => 'Um ovo verde menta e creme, com folhas na casca, manchas pêssego e um brotinho no topo.',
    CreatureSpecies.dormim => 'Um ovo azul noite e creme, com estrelas pequenas e uma lua crescente dourada brilhando na casca.',
    CreatureSpecies.brasim => 'Um ovo laranja e creme, com uma chama dourada desenhada na casca que parece sempre quentinha.',
    CreatureSpecies.melim => 'Um ovo dourado e creme, com desenhos de favo de mel e uma abelhinha bordada no topo.',
  };

  String get passive => switch (this) {
    CreatureSpecies.lumi =>
      'Clarão Gentil: missões de criar e aprender rendem Brilhos extras.',
    CreatureSpecies.naia =>
      'Maré Calma: autocuidado e dias leves rendem Brilhos extras.',
    CreatureSpecies.brotim =>
      'Passo Leve: missões ao ar livre rendem Brilhos extras.',
    CreatureSpecies.dormim => 'Noite Serena: missões de pausa digital e de noite rendem Brilhos extras.',
    CreatureSpecies.brasim =>
      'Brasa Amiga: missões de conexão com pessoas rendem Brilhos extras.',
    CreatureSpecies.melim =>
      'Favo em Ordem: missões de organizar rendem Brilhos extras.',
  };

  /// Filhote, forma jovem e forma guardiã, nesta ordem.
  List<String> get evolutions => switch (this) {
    CreatureSpecies.lumi => const ['Lumí', 'Lumeia', 'Aurorina'],
    CreatureSpecies.naia => const ['Naiá', 'Maré', 'Serenata'],
    CreatureSpecies.brotim => const ['Brotim', 'Brisal', 'Ventania'],
    CreatureSpecies.dormim => const ['Dormim', 'Luarina', 'Noctilua'],
    CreatureSpecies.brasim => const ['Brasim', 'Chamim', 'Solara'],
    CreatureSpecies.melim => const ['Melim', 'Melissa', 'Aurimel'],
  };

  String get tieBreakerScene => switch (this) {
    CreatureSpecies.lumi => 'Abrir um livro, desenhar ou aprender algo',
    CreatureSpecies.naia => 'Tomar um banho, respirar e descansar',
    CreatureSpecies.brotim => 'Sair para caminhar e pegar um pouco de sol',
    CreatureSpecies.dormim => 'Apagar as luzes, desacelerar e preparar o sono',
    CreatureSpecies.brasim => 'Chamar alguém querido para conversar ou sair',
    CreatureSpecies.melim => 'Arrumar um cantinho e deixar tudo no lugar',
  };
}

class DawnClass {
  const DawnClass({
    required this.id,
    required this.name,
    required this.path,
    required this.attribute,
    required this.active,
    required this.passive,
  });

  final String id;
  final String name;
  final String path;
  final String attribute;
  final String active;
  final String passive;
}

const dawnClasses = <DawnClass>[
  DawnClass(
    id: 'sabio',
    name: 'Sábio ou Sábia',
    path: 'Leitura, estudo, foco e aprendizado',
    attribute: 'Mente',
    active: 'Recuperação Serena',
    passive: 'Grimório do Amanhecer',
  ),
  DawnClass(
    id: 'bardo',
    name: 'Bardo ou Barda',
    path: 'Música, desenho, escrita, dança e expressão',
    attribute: 'Expressão',
    active: 'Inspiração do Amanhecer',
    passive: 'Pau para Toda Obra',
  ),
  DawnClass(
    id: 'guardiao',
    name: 'Guardião ou Guardiã',
    path: 'Natureza, calma, autocuidado e descanso',
    attribute: 'Calma e Fôlego',
    active: 'Forma do Amanhecer',
    passive: 'Linguagem do Ninho',
  ),
  DawnClass(
    id: 'guerreiro',
    name: 'Guerreiro ou Guerreira',
    path: 'Movimento, exercício, organização e constância',
    attribute: 'Corpo e Fôlego',
    active: 'Segundo Fôlego',
    passive: 'Estilo de Jornada',
  ),
  DawnClass(
    id: 'cuidador',
    name: 'Cuidador ou Cuidadora',
    path: 'Autocuidado, descanso, saúde e pessoas queridas',
    attribute: 'Calma',
    active: 'Canalizar Cuidado',
    passive: 'Presença Serena',
  ),
  DawnClass(
    id: 'monge',
    name: 'Monge ou Monja',
    path: 'Corpo, respiração, disciplina e pausa digital',
    attribute: 'Agilidade e Calma',
    active: 'Foco Interior',
    passive: 'Movimento sem Pressa',
  ),
];

class ActivityOption {
  const ActivityOption(this.id, this.label, this.affinity, this.classId);
  final String id;
  final String label;
  final Map<CreatureSpecies, double> affinity;
  final String classId;
}

const activityOptions = <ActivityOption>[
  ActivityOption('ler', 'Ler', {CreatureSpecies.lumi: 2}, 'sabio'),
  ActivityOption('criar', 'Desenhar, escrever ou fazer música', {
    CreatureSpecies.lumi: 2,
  }, 'bardo'),
  ActivityOption('estudar', 'Estudar ou aprender algo novo', {
    CreatureSpecies.lumi: 2,
  }, 'sabio'),
  ActivityOption('agua', 'Beber água e alongar', {
    CreatureSpecies.naia: 2,
  }, 'monge'),
  ActivityOption('respirar', 'Respirar, meditar ou desacelerar', {
    CreatureSpecies.naia: 2,
  }, 'monge'),
  ActivityOption('descansar', 'Tomar banho e descansar', {
    CreatureSpecies.naia: 2,
  }, 'cuidador'),
  ActivityOption('dormir', 'Dormir melhor e desacelerar à noite', {
    CreatureSpecies.dormim: 2,
  }, 'monge'),
  ActivityOption('caminhar', 'Caminhar', {
    CreatureSpecies.brotim: 2,
  }, 'guerreiro'),
  ActivityOption('exercicio', 'Fazer exercício', {
    CreatureSpecies.brotim: 2,
  }, 'guerreiro'),
  ActivityOption('natureza', 'Ficar ao ar livre e perto da natureza', {
    CreatureSpecies.brotim: 2,
  }, 'guardiao'),
  ActivityOption('organizar', 'Organizar minhas coisas', {
    CreatureSpecies.melim: 2,
  }, 'guerreiro'),
  ActivityOption('pessoas', 'Conversar e sair com pessoas queridas', {
    CreatureSpecies.brasim: 2,
  }, 'cuidador'),
];

class QuestionnaireAnswers {
  const QuestionnaireAnswers({
    required this.reason,
    required this.activities,
    required this.xpDistribution,
    required this.obstacle,
    required this.feeling,
    required this.rhythm,
    required this.phoneMoment,
    this.tieBreaker,
  });

  final String reason;
  final List<String> activities;
  final Map<String, int> xpDistribution;
  final String obstacle;
  final String feeling;
  final String rhythm;
  final String phoneMoment;
  final CreatureSpecies? tieBreaker;
}

class AffinityResult {
  const AffinityResult({
    required this.scores,
    required this.percentages,
    required this.species,
    required this.suggestedClass,
    required this.tied,
  });

  final Map<CreatureSpecies, double> scores;
  final Map<CreatureSpecies, int> percentages;
  final CreatureSpecies species;
  final DawnClass suggestedClass;
  final List<CreatureSpecies> tied;

  bool get needsTieBreaker => tied.length > 1;
}

AffinityResult calculateAffinity(QuestionnaireAnswers answers) {
  final scores = {for (final species in CreatureSpecies.values) species: 0.0};
  void add(Map<CreatureSpecies, double> points) {
    points.forEach(
      (species, value) => scores[species] = scores[species]! + value,
    );
  }

  const neutral = {
    CreatureSpecies.lumi: 1.0,
    CreatureSpecies.naia: 1.0,
    CreatureSpecies.brotim: 1.0,
    CreatureSpecies.dormim: 1.0,
    CreatureSpecies.brasim: 1.0,
    CreatureSpecies.melim: 1.0,
  };

  add(switch (answers.reason) {
    'aprender' => {CreatureSpecies.lumi: 3},
    'cuidar' => {CreatureSpecies.naia: 3},
    'mover' => {CreatureSpecies.brotim: 3},
    'dormir' => {CreatureSpecies.dormim: 3},
    'conectar' => {CreatureSpecies.brasim: 3},
    'rotina' || 'organizar' => {CreatureSpecies.melim: 3},
    _ => neutral,
  });

  final classScores = {for (final dawnClass in dawnClasses) dawnClass.id: 0.0};
  for (final activityId in answers.activities.take(3)) {
    final activity = activityOptions
        .where((item) => item.id == activityId)
        .firstOrNull;
    if (activity == null) continue;
    add(activity.affinity);
    classScores[activity.classId] = classScores[activity.classId]! + 3;
  }

  final distribution = answers.xpDistribution;
  scores[CreatureSpecies.lumi] =
      scores[CreatureSpecies.lumi]! + (distribution['criar'] ?? 0) / 10;
  scores[CreatureSpecies.naia] =
      scores[CreatureSpecies.naia]! + (distribution['cuidar'] ?? 0) / 10;
  scores[CreatureSpecies.brotim] =
      scores[CreatureSpecies.brotim]! + (distribution['mover'] ?? 0) / 10;
  scores[CreatureSpecies.dormim] =
      scores[CreatureSpecies.dormim]! + (distribution['pausa'] ?? 0) / 10;
  scores[CreatureSpecies.brasim] =
      scores[CreatureSpecies.brasim]! + (distribution['conectar'] ?? 0) / 10;
  scores[CreatureSpecies.melim] =
      scores[CreatureSpecies.melim]! + (distribution['organizar'] ?? 0) / 10;

  classScores['sabio'] =
      classScores['sabio']! + (distribution['criar'] ?? 0) / 20;
  classScores['bardo'] =
      classScores['bardo']! + (distribution['criar'] ?? 0) / 25;
  classScores['cuidador'] =
      classScores['cuidador']! + (distribution['cuidar'] ?? 0) / 20;
  classScores['monge'] =
      classScores['monge']! +
      (distribution['cuidar'] ?? 0) / 25 +
      (distribution['pausa'] ?? 0) / 15;
  classScores['guerreiro'] =
      classScores['guerreiro']! +
      (distribution['mover'] ?? 0) / 20 +
      (distribution['organizar'] ?? 0) / 20;
  classScores['bardo'] =
      classScores['bardo']! + (distribution['conectar'] ?? 0) / 20;
  classScores['cuidador'] =
      classScores['cuidador']! + (distribution['conectar'] ?? 0) / 25;
  classScores['guardiao'] =
      classScores['guardiao']! +
      (distribution['mover'] ?? 0) / 25 +
      (distribution['cuidar'] ?? 0) / 30;

  add(switch (answers.obstacle) {
    'mente' => {CreatureSpecies.lumi: 2},
    'ansiedade' => {CreatureSpecies.naia: 2},
    'energia' => {CreatureSpecies.brotim: 2},
    'noite' => {CreatureSpecies.dormim: 2},
    'sozinho' => {CreatureSpecies.brasim: 2},
    'bagunca' => {CreatureSpecies.melim: 2},
    _ => neutral,
  });

  add(switch (answers.feeling) {
    'inspirado' => {CreatureSpecies.lumi: 2},
    'calmo' => {CreatureSpecies.naia: 2},
    'energizado' => {CreatureSpecies.brotim: 2},
    'descansado' => {CreatureSpecies.dormim: 2},
    'conectado' => {CreatureSpecies.brasim: 2},
    'organizado' => {CreatureSpecies.melim: 2},
    _ => neutral,
  });

  final maxScore = scores.values.reduce((a, b) => a > b ? a : b);
  final tied = scores.entries
      .where((entry) => (entry.value - maxScore).abs() < 0.001)
      .map((entry) => entry.key)
      .toList();

  CreatureSpecies species;
  if (tied.length == 1) {
    species = tied.single;
  } else if (answers.tieBreaker != null && tied.contains(answers.tieBreaker)) {
    species = answers.tieBreaker!;
  } else {
    final xpBySpecies = {
      CreatureSpecies.lumi: distribution['criar'] ?? 0,
      CreatureSpecies.naia: distribution['cuidar'] ?? 0,
      CreatureSpecies.brotim: distribution['mover'] ?? 0,
      CreatureSpecies.dormim: distribution['pausa'] ?? 0,
      CreatureSpecies.brasim: distribution['conectar'] ?? 0,
      CreatureSpecies.melim: distribution['organizar'] ?? 0,
    };
    final maxXp = tied
        .map((item) => xpBySpecies[item]!)
        .reduce((a, b) => a > b ? a : b);
    final xpTied = tied.where((item) => xpBySpecies[item] == maxXp).toList();
    if (xpTied.length == 1) {
      species = xpTied.single;
    } else {
      species = xpTied.first;
      for (final activityId in answers.activities) {
        final activity = activityOptions
            .where((item) => item.id == activityId)
            .firstOrNull;
        if (activity == null) continue;
        final match = xpTied
            .where((item) => activity.affinity.containsKey(item))
            .firstOrNull;
        if (match != null) {
          species = match;
          break;
        }
      }
    }
  }

  final total = scores.values.fold<double>(0, (sum, value) => sum + value);
  final percentages = {
    for (final entry in scores.entries)
      entry.key: total == 0 ? 0 : (entry.value / total * 100).round(),
  };
  final percentageTotal = percentages.values.fold<int>(
    0,
    (sum, value) => sum + value,
  );
  if (percentageTotal != 100) {
    percentages[species] = percentages[species]! + 100 - percentageTotal;
  }

  final suggestedClass = dawnClasses.reduce(
    (best, current) =>
        classScores[current.id]! > classScores[best.id]! ? current : best,
  );

  return AffinityResult(
    scores: scores,
    percentages: percentages,
    species: species,
    suggestedClass: suggestedClass,
    tied: tied,
  );
}
