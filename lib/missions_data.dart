import 'package:material_ui/material_ui.dart';

/// Categorias de missão da etapa 4, cada uma com sua cor e seus ícones.
class MissionCategory {
  const MissionCategory({
    required this.id,
    required this.label,
    required this.color,
    required this.iconIds,
  });

  final String id;
  final String label;
  final Color color;
  final List<String> iconIds;
}

const missionCategories = <MissionCategory>[
  MissionCategory(
    id: 'criar',
    label: 'Criar e aprender',
    color: Color(0xFFB9A7E6),
    iconIds: ['criar-livro', 'criar-lapis', 'criar-musica', 'criar-paleta'],
  ),
  MissionCategory(
    id: 'cuidar',
    label: 'Cuidar de mim',
    color: Color(0xFF9CC8E8),
    iconIds: ['cuidar-agua', 'cuidar-lotus', 'cuidar-coracao', 'cuidar-cha'],
  ),
  MissionCategory(
    id: 'mover',
    label: 'Mover e sair',
    color: Color(0xFF9BD8AE),
    iconIds: ['mover-tenis', 'mover-sol', 'mover-bicicleta', 'mover-mochila'],
  ),
  MissionCategory(
    id: 'organizar',
    label: 'Organizar minha vida',
    color: Color(0xFFF2C14E),
    iconIds: [
      'organizar-lista',
      'organizar-caixa',
      'organizar-vassoura',
      'organizar-calendario',
    ],
  ),
  MissionCategory(
    id: 'conectar',
    label: 'Conectar e conviver',
    color: Color(0xFFF6C9A8),
    iconIds: [
      'conectar-coracoes',
      'conectar-amizade',
      'conectar-presente',
      'conectar-piquenique',
    ],
  ),
  MissionCategory(
    id: 'pausa',
    label: 'Pausa digital e sono',
    color: Color(0xFF5B6FA6),
    iconIds: [
      'pausa-lua',
      'pausa-travesseiro',
      'pausa-ampulheta',
      'pausa-celular',
    ],
  ),
];

MissionCategory categoryById(String id) => missionCategories.firstWhere(
  (category) => category.id == id,
  orElse: () => missionCategories.first,
);

MissionCategory categoryByLabel(String label) => missionCategories.firstWhere(
  (category) => category.label == label,
  orElse: () => missionCategories.first,
);

String iconAsset(String iconId) => 'assets/icons/$iconId.webp';

/// Letras dos dias da semana, segunda a domingo.
const weekdayLetters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
const weekdayNames = [
  'segunda',
  'terça',
  'quarta',
  'quinta',
  'sexta',
  'sábado',
  'domingo',
];

/// Sugestão da biblioteca: inspiração que abre o criador já preenchido.
class MissionSuggestion {
  const MissionSuggestion({
    required this.title,
    required this.categoryId,
    required this.iconId,
    required this.xp,
    this.goal = '',
  });

  final String title;
  final String categoryId;
  final String iconId;
  final int xp;
  final String goal;
}

const missionSuggestions = <MissionSuggestion>[
  // Criar e aprender
  MissionSuggestion(
    title: 'Ler por 15 minutos',
    categoryId: 'criar',
    iconId: 'criar-livro',
    xp: 20,
    goal: '15 minutos',
  ),
  MissionSuggestion(
    title: 'Desenhar ou escrever por 15 minutos',
    categoryId: 'criar',
    iconId: 'criar-lapis',
    xp: 20,
    goal: '15 minutos',
  ),
  MissionSuggestion(
    title: 'Estudar um tema por 25 minutos',
    categoryId: 'criar',
    iconId: 'criar-livro',
    xp: 30,
    goal: '25 minutos',
  ),
  MissionSuggestion(
    title: 'Tocar ou ouvir música com atenção por 15 minutos',
    categoryId: 'criar',
    iconId: 'criar-musica',
    xp: 15,
    goal: '15 minutos',
  ),
  MissionSuggestion(
    title: 'Aprender cinco palavras de um idioma',
    categoryId: 'criar',
    iconId: 'criar-lapis',
    xp: 10,
    goal: '5 palavras',
  ),
  // Cuidar de mim
  MissionSuggestion(
    title: 'Beber um copo de água',
    categoryId: 'cuidar',
    iconId: 'cuidar-agua',
    xp: 5,
    goal: '1 copo',
  ),
  MissionSuggestion(
    title: 'Alongar por 10 minutos',
    categoryId: 'cuidar',
    iconId: 'cuidar-coracao',
    xp: 15,
    goal: '10 minutos',
  ),
  MissionSuggestion(
    title: 'Respirar ou meditar por 5 minutos',
    categoryId: 'cuidar',
    iconId: 'cuidar-lotus',
    xp: 10,
    goal: '5 minutos',
  ),
  MissionSuggestion(
    title: 'Tomar banho sem pressa',
    categoryId: 'cuidar',
    iconId: 'cuidar-cha',
    xp: 15,
  ),
  MissionSuggestion(
    title: 'Preparar o sono e deitar no horário',
    categoryId: 'cuidar',
    iconId: 'cuidar-lotus',
    xp: 20,
  ),
  // Mover e sair
  MissionSuggestion(
    title: 'Caminhar por 20 minutos',
    categoryId: 'mover',
    iconId: 'mover-tenis',
    xp: 30,
    goal: '20 minutos',
  ),
  MissionSuggestion(
    title: 'Pegar sol por 10 minutos',
    categoryId: 'mover',
    iconId: 'mover-sol',
    xp: 10,
    goal: '10 minutos',
  ),
  MissionSuggestion(
    title: 'Fazer exercício por 30 minutos',
    categoryId: 'mover',
    iconId: 'mover-tenis',
    xp: 40,
    goal: '30 minutos',
  ),
  MissionSuggestion(
    title: 'Cuidar de uma planta',
    categoryId: 'mover',
    iconId: 'mover-sol',
    xp: 10,
  ),
  MissionSuggestion(
    title: 'Dar uma volta no quarteirão sem fones',
    categoryId: 'mover',
    iconId: 'mover-mochila',
    xp: 20,
  ),
  // Organizar minha vida
  MissionSuggestion(
    title: 'Arrumar a cama',
    categoryId: 'organizar',
    iconId: 'organizar-vassoura',
    xp: 5,
  ),
  MissionSuggestion(
    title: 'Organizar a mesa por 10 minutos',
    categoryId: 'organizar',
    iconId: 'organizar-caixa',
    xp: 15,
    goal: '10 minutos',
  ),
  MissionSuggestion(
    title: 'Separar a roupa do dia seguinte',
    categoryId: 'organizar',
    iconId: 'organizar-calendario',
    xp: 10,
  ),
  MissionSuggestion(
    title: 'Planejar o dia em cinco minutos',
    categoryId: 'organizar',
    iconId: 'organizar-lista',
    xp: 10,
    goal: '5 minutos',
  ),
  MissionSuggestion(
    title: 'Resolver uma pendência pequena',
    categoryId: 'organizar',
    iconId: 'organizar-lista',
    xp: 20,
  ),
  // Conectar e conviver
  MissionSuggestion(
    title: 'Conversar com alguém querido',
    categoryId: 'conectar',
    iconId: 'conectar-amizade',
    xp: 15,
  ),
  MissionSuggestion(
    title: 'Fazer um lanche com alguém',
    categoryId: 'conectar',
    iconId: 'conectar-piquenique',
    xp: 20,
  ),
  MissionSuggestion(
    title: 'Elogiar alguém de verdade',
    categoryId: 'conectar',
    iconId: 'conectar-coracoes',
    xp: 10,
  ),
  MissionSuggestion(
    title: 'Surpreender alguém com um gesto gentil',
    categoryId: 'conectar',
    iconId: 'conectar-presente',
    xp: 15,
  ),
  // Pausa digital e sono
  MissionSuggestion(
    title: 'Ficar abaixo da meta nos aplicativos escolhidos',
    categoryId: 'pausa',
    iconId: 'pausa-celular',
    xp: 25,
  ),
  MissionSuggestion(
    title: 'Deixar o celular em outro cômodo por 30 minutos',
    categoryId: 'pausa',
    iconId: 'pausa-ampulheta',
    xp: 20,
    goal: '30 minutos',
  ),
  MissionSuggestion(
    title: 'Nada de vídeos curtos na primeira hora do dia',
    categoryId: 'pausa',
    iconId: 'pausa-celular',
    xp: 15,
  ),
  MissionSuggestion(
    title: 'Nada de vídeos curtos na última hora antes de dormir',
    categoryId: 'pausa',
    iconId: 'pausa-lua',
    xp: 20,
  ),
  MissionSuggestion(
    title: 'Preparar o quarto para dormir',
    categoryId: 'pausa',
    iconId: 'pausa-travesseiro',
    xp: 10,
  ),
];
