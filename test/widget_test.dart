import 'package:dawnest/game_rules.dart';
import 'package:dawnest/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O ninho tem animações contínuas (balanço do ovo, respiração), então
/// pumpAndSettle nunca acalma. Avançamos quadros em passos curtos.
Future<void> pumpFrames(WidgetTester tester, [int times = 10]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder.first);
  await pumpFrames(tester, 4);
  await tester.tap(finder.first);
  await pumpFrames(tester, 10);
}

Future<void> scrollToTop(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await pumpFrames(tester, 3);
  }
}

Future<void> completeOnboarding(WidgetTester tester) async {
  expect(find.text('Bem-vindo ao Dawnest'), findsOneWidget);
  expect(find.textContaining('cria seu personagem'), findsNothing);
  expect(
    find.image(const AssetImage('assets/ovos-ninho.webp')),
    findsOneWidget,
  );
  await tapText(tester, 'Começar minha jornada');

  await tapText(tester, 'Quero aprender e criar mais');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'Ler');
  await tapText(tester, 'Desenhar, escrever ou fazer música');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'Criativo');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'Minha mente fica presa e distraída');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'Inspirado');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'Equilibrado, missões de 15 a 30 minutos');
  await tapText(tester, 'Continuar');
  await tapText(tester, 'À noite');
  await tapText(tester, 'Revelar meu ovo');
  expect(find.text('Ovo da Lumí'), findsOneWidget);
  expect(find.textContaining('Sua classe sugerida'), findsNothing);
  await tapText(tester, 'Entrar no ninho');
}

Future<void> createMission(WidgetTester tester, String name) async {
  await tapText(tester, 'Salvar missão');
}

Future<void> createMissionNamed(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(const Key('mission-name-field')), name);
  await createMission(tester, name);
}

void main() {
  testWidgets('Dawnest indica ovo, jogador cria missão e conclui no plano', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DawnestApp());
    await pumpFrames(tester);
    await completeOnboarding(tester);

    expect(find.textContaining('Ovo da Lumí'), findsWidgets);
    expect(find.textContaining('0 de 100 XP hoje'), findsOneWidget);

    // Sem missões criadas, a aba convida a criar as primeiras.
    await tester.tap(find.text('Missões'));
    await pumpFrames(tester);
    expect(find.text('Crie suas primeiras missões'), findsOneWidget);

    // Cria uma missão pelo formulário, marcada para todos os dias.
    await tapText(tester, 'Criar minha primeira missão');
    expect(find.text('Criar missão'), findsWidgets);
    await tester.enterText(
      find.byKey(const Key('mission-name-field')),
      'Meditar por 10 minutos',
    );
    await tapText(tester, 'Cuidar de mim');
    await tapText(tester, 'Salvar missão');
    expect(find.text('Meditar por 10 minutos'), findsWidgets);

    // A missão aparece no plano de hoje e concluir soma o XP padrão (20).
    await scrollToTop(tester);
    expect(find.text('Plano de hoje'), findsOneWidget);
    await tapText(tester, 'Meditar por 10 minutos');
    await scrollToTop(tester);
    expect(find.text('20 de 100 XP hoje'), findsOneWidget);

    // Sugestão abre o criador já preenchido e salvar coloca no plano.
    await tapText(tester, 'Caminhar por 20 minutos');
    final nameField = tester.widget<TextField>(
      find.byKey(const Key('mission-name-field')),
    );
    expect(nameField.controller?.text, 'Caminhar por 20 minutos');
    await tapText(tester, 'Salvar missão');
    await scrollToTop(tester);
    await tapText(tester, 'Caminhar por 20 minutos');
    await scrollToTop(tester);
    expect(find.text('50 de 100 XP hoje'), findsOneWidget);

    await tester.tap(find.text('Jornada'));
    await pumpFrames(tester);
    expect(find.text('Jornada'), findsWidgets);
    // Na Jornada só aparece a criatura do jogador, em destaque.
    expect(find.text('Lumí'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/eggs/lumi.webp')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/filhotes-sem-fundo.webp')),
      findsNothing,
    );
    // Configuração de sons presente e ligada por padrão.
    await tester.scrollUntilVisible(
      find.text('Sons'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.text('Sons'), findsOneWidget);
    final soundsSwitch = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(soundsSwitch.value, isTrue);
    await tester.scrollUntilVisible(
      find.textContaining('Afinidades: Lumí'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.textContaining('Afinidades: Lumí'), findsOneWidget);

    // Progresso e missões criadas sobrevivem ao reabrir o app.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const DawnestApp());
    await pumpFrames(tester);
    expect(find.textContaining('Ovo da Lumí'), findsWidgets);
    expect(find.textContaining('50 de 100 XP hoje'), findsOneWidget);
    await tester.tap(find.text('Missões'));
    await pumpFrames(tester);
    expect(find.text('Meditar por 10 minutos'), findsWidgets);
    expect(find.text('Caminhar por 20 minutos'), findsWidgets);
  });

  testWidgets('ovo nasce após 3 missões, ganha nome e abre no glossário', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DawnestApp());
    await pumpFrames(tester);
    await completeOnboarding(tester);

    await tester.tap(find.text('Missões'));
    await pumpFrames(tester);

    // Três missões criadas pelo jogador, todas para todos os dias.
    await tapText(tester, 'Criar minha primeira missão');
    await createMissionNamed(tester, 'Meditar por 10 minutos');
    await tapText(tester, 'Criar missão');
    await createMissionNamed(tester, 'Ler um capítulo');
    await tapText(tester, 'Criar missão');
    await createMissionNamed(tester, 'Alongar o corpo');

    // Concluir as três desperta o ovo.
    await scrollToTop(tester);
    await tapText(tester, 'Meditar por 10 minutos');
    await tapText(tester, 'Ler um capítulo');
    await tapText(tester, 'Alongar o corpo');
    expect(find.text('O ovo está rachando…'), findsOneWidget);

    // A casca racha e o filhote aparece pedindo um nome.
    await pumpFrames(tester, 30);
    expect(find.textContaining('Nasceu!'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/babies/lumi.webp')),
      findsOneWidget,
    );
    final confirm = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'É esse o nome'),
    );
    expect(confirm.onPressed, isNull); // nome é obrigatório
    await tester.enterText(find.byKey(const Key('pet-name-field')), 'Bolinha');
    await pumpFrames(tester, 4);
    await tapText(tester, 'É esse o nome');

    // O ninho mostra o filhote com o nome escolhido.
    expect(find.text('Bolinha'), findsWidgets);
    expect(
      find.image(const AssetImage('assets/babies/lumi.webp')),
      findsOneWidget,
    );

    // A Jornada registra o nascimento e o nome.
    await tester.tap(find.text('Jornada'));
    await pumpFrames(tester);
    expect(find.text('Bolinha'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('Concluído: o ovo chocou'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Concluído: o ovo chocou'), findsOneWidget);

    // O Glossário abre a espécie do jogador e tranca as outras cinco.
    await tester.tap(find.text('Glossário'));
    await pumpFrames(tester);
    expect(find.text('Glossário'), findsWidgets);
    expect(find.text('Lumí'), findsOneWidget);
    expect(find.text('???'), findsWidgets);
    expect(find.text('Dormim'), findsNothing);

    // A ficha da Lumí mostra o filhote aberto e as evoluções trancadas.
    await tapText(tester, 'Lumí');
    expect(find.text('Bolinha'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Pura faísca'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.textContaining('Pura faísca'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Evolui no nível 10.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.textContaining('Evolui no nível 10.'), findsOneWidget);
    expect(find.text('Lumeia'), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('Evolui no nível 25.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.textContaining('Evolui no nível 25.'), findsOneWidget);
  });

  testWidgets('evolução no nível 10 destrava a forma jovem no glossário', (
    tester,
  ) async {
    final seeded = GameState(
      date: dateKey(DateTime.now()),
      missions: const [],
      totalXp: LevelCurve.totalXpForLevel(10),
      creatureName: 'Lumí',
      creatureStage: CreatureStage.filhote,
      petName: 'Bolinha',
      totalMissionsCompleted: 3,
      preferences: const {'onboardingComplete': true},
    );
    SharedPreferences.setMockInitialValues({
      'dawnest_game_state_v1': seeded.encode(),
    });
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DawnestApp());
    await pumpFrames(tester);

    // A celebração da evolução aparece ao abrir o aplicativo.
    expect(find.text('Algo está acontecendo…'), findsOneWidget);
    await pumpFrames(tester, 22);
    expect(find.text('Lumí virou Lumeia!'), findsOneWidget);
    await tapText(tester, 'Que lindo, Lumeia!');

    // O ninho passa a mostrar a forma jovem.
    expect(
      find.image(const AssetImage('assets/forms/lumi-jovem.webp')),
      findsOneWidget,
    );
    expect(find.text('Bolinha'), findsWidgets);

    // No glossário, a forma jovem abriu e a guardiã segue trancada.
    await tester.tap(find.text('Glossário'));
    await pumpFrames(tester);
    await tapText(tester, 'Lumí');
    await tester.scrollUntilVisible(
      find.text('Lumeia'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.text('Lumeia'), findsOneWidget);
    expect(find.textContaining('Aprende a sustentar a luz'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Evolui no nível 25.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.text('Aurorina'), findsNothing);
    expect(find.textContaining('Evolui no nível 25.'), findsOneWidget);
  });

  testWidgets('avisos do Nidin: ajustes na Jornada e exemplo na hora', (
    tester,
  ) async {
    final today = DateTime.now();
    final template = MissionTemplate(
      id: 'agua',
      title: 'Beber água',
      category: 'Cuidar de mim',
      iconId: 'cuidar-agua',
      xp: 20,
      weekdays: {today.weekday},
    );
    final seeded = GameState(
      date: dateKey(today),
      missions: [template.toPlannedMission()],
      templates: [template],
      creatureName: 'Dormim',
      creatureStage: CreatureStage.filhote,
      petName: 'Nino',
      totalMissionsCompleted: 3,
      preferences: const {'onboardingComplete': true},
    );
    SharedPreferences.setMockInitialValues({
      'dawnest_game_state_v1': seeded.encode(),
    });
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DawnestApp());
    await pumpFrames(tester);

    // Na Jornada, o cartão de avisos aparece com ritmo e silêncio.
    await tester.tap(find.text('Jornada'));
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Avisos do seu Nidin'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester, 4);
    expect(find.text('Avisos do seu Nidin'), findsOneWidget);
    expect(find.text('Equilibrado (até 4)'), findsOneWidget);

    // O exemplo abre na hora, na voz do Dormim, sugerindo a missão.
    await tapText(tester, 'Ver um aviso de exemplo');
    expect(find.text('Aviso de exemplo'), findsOneWidget);
    expect(find.text('Simulação de aviso'), findsOneWidget);
    expect(find.textContaining('Beber água'), findsWidgets);
    expect(find.textContaining('Devagarinho'), findsOneWidget);
    await tapText(tester, 'Entendi');
    expect(find.text('Aviso de exemplo'), findsNothing);
  });
}
