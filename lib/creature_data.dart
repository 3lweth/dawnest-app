import 'affinity.dart';
import 'game_rules.dart';

/// Falas de uma criatura em UMA forma específica (filhote, jovem ou
/// guardiã). Cada forma tem o seu conjunto, porque a voz amadurece com
/// ela, conforme a seção "Como amadurece" de cada ficha.
class StageLines {
  const StageLines({
    required this.goodMorning,
    required this.missionDone,
    required this.hardDay,
    required this.goodNight,
    required this.tapLines,
  });

  final String goodMorning;
  final String missionDone;
  final String hardDay;
  final String goodNight;

  /// Falas curtas e aleatórias ao tocar na criatura no ninho.
  final List<String> tapLines;
}

/// Narração sobre o ovo, em terceira pessoa. Enquanto está no ovo, o
/// Nidin NÃO fala: quem aparece no app são observações sobre ele,
/// diferentes para cada espécie e escritas a partir da identidade de
/// cada ovo. Nada de aspas de diálogo aqui.
class EggNarration {
  const EggNarration({
    required this.calm,
    required this.missionReaction,
    required this.nearHatch,
  });

  /// O ovo tranquilo, só existindo no ninho.
  final String calm;

  /// O ovo reage quando o jogador conclui uma missão. O trecho
  /// "{mission}" é trocado pelo título da missão concluída.
  final String missionReaction;

  /// O nascimento está próximo.
  final String nearHatch;
}

/// Conteúdo editorial dos Nidins, vindo das fichas aprovadas em
/// workspace/your_files/dawnest/fichas/. Textos resumidos com
/// fidelidade: a personalidade manda nas frases, nunca o contrário.
/// As frases do filhote são as frases típicas das fichas; as da forma
/// jovem e da guardiã seguem o amadurecimento descrito em cada ficha.
class CreatureProfile {
  const CreatureProfile({
    required this.essence,
    required this.personality,
    required this.favoriteMissions,
    required this.affinityHint,
    required this.evolutionLine,
    required this.formDescriptions,
    required this.eggNarrations,
    required this.stageLines,
  });

  /// Essência em uma frase, igual à ficha.
  final String essence;

  /// Personalidade resumida, com os traços e o defeito fofo.
  final String personality;

  /// Categoria de missões favorita da criatura.
  final String favoriteMissions;

  /// Pista curta mostrada no glossário enquanto a criatura está trancada.
  final String affinityHint;

  /// Frase da celebração de evoluir, igual à ficha.
  final String evolutionLine;

  /// Descrição de cada forma: filhote, jovem e guardiã, nesta ordem.
  final List<String> formDescriptions;

  /// Narração sobre o ovo desta espécie (ele nunca fala).
  final EggNarration eggNarrations;

  /// Falas por forma, com as chaves de [CreatureStage]:
  /// filhote, jovem e guardiã.
  final Map<String, StageLines> stageLines;

  /// Falas da forma pedida; forma desconhecida cai para o filhote.
  StageLines linesFor(String stage) =>
      stageLines[stage] ?? stageLines[CreatureStage.filhote]!;
}

const creatureProfiles = <CreatureSpecies, CreatureProfile>{
  CreatureSpecies.lumi: CreatureProfile(
    essence: 'Lumí é a faísca que mora no ninho: ela acredita que toda pessoa guarda uma luz criativa dentro de si, e que criar qualquer coisinha, por menor que seja, é um jeito de acender essa luz de novo.',
    personality: 'Curiosa sem freio, luminosa de um jeito contagiante e incentivadora que mostra em vez de só falar. Defeito fofo: se distrai com qualquer coisa brilhante no meio da própria frase e perde o fio da meada.',
    favoriteMissions: 'Criar e aprender',
    affinityHint:
        'Este ovo responde a quem gosta de criar e aprender coisas novas.',
    evolutionLine: 'Eu cresci e minha luz cresceu junto. Mas continuo sendo a coelhinha que se distrai com tudo que brilha, prometo.',
    formDescriptions: [
      'Pura faísca: entusiasmo enorme, foco curto, cem ideias por hora e uma lanterna que pisca conforme o humor.',
      'Aprende a sustentar a luz: termina o que começa, organiza as próprias ideias e vira parceira de criação, ajudando a atravessar a parte chata do meio dos projetos.',
      'A luz vira amanhecer: ela não brilha mais para ser vista, brilha para iluminar o caminho dos outros.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo da Lumí parece bem e quentinho, com a lanterninha acesa bem fraquinha, só vigiando o ninho.',
      missionReaction: 'A lanterninha do ovo brilha um pouco mais forte: ele sentiu você concluir "{mission}".',
      nearHatch: 'O ovo balança devagar e a luz lá dentro pisca animada. Quem mora ali está quase pronto para conhecer você.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning: 'Bom dia! Minha lanterna acendeu antes de mim hoje. Isso quer dizer que tem ideia boa querendo nascer, eu sinto.',
        missionDone: 'Você viu o que você fez? Fui eu que brilhei, mas a luz foi sua. Guarda esse pedacinho, ele importa.',
        hardDay: 'Tem dia que a luz fica fraquinha, igual à minha quando chove. Não apaga, viu? Só descansa. Amanhã a gente sopra a faísca de novo, juntinhos.',
        goodNight: 'Vou deixar minha lanterninha acesa na porta do ninho. Se uma ideia aparecer no seu sonho, amanhã a gente desenha ela. Boa noite.',
        tapLines: [
          'Olha aquilo brilhando! Ah… onde eu estava mesmo?',
          'E se a gente tentasse só um pedacinho?',
          'Minha lanterna acende quando você cria. Já reparou?',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia! Já organizei as ideias de ontem na nossa mesinha. Hoje a gente escolhe uma e leva ela até o fim, combinando?',
        missionDone: 'Olha só: começo, meio e fim. Você atravessou a parte chata sem apagar a luz. É assim que ideia vira coisa de verdade.',
        hardDay: 'Dia de luz baixa por aqui, né? Tudo bem. A gente guarda a ideia no cantinho dos começos e cuida dela outro dia. Ela não estraga, só espera.',
        goodNight: 'Vou deixar só um fiozinho de luz aceso, para as ideias dormirem também. Amanhã a gente retoma de onde parou. Boa noite.',
        tapLines: [
          'Vamos terminar uma coisinha hoje? Só uma.',
          'A parte do meio é chata, eu sei. Eu fico do seu lado nela.',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. O amanhecer não tem pressa, e a sua luz também não precisa ter. Comece pelo que chamou você.',
        missionDone: 'Sua luz alcançou mais longe hoje. Alguém vai caminhar melhor por causa do que você criou, mesmo sem saber.',
        hardDay: 'Nem todo amanhecer é claro. Tem manhã de neblina, e ela também faz parte do céu. Descanse a luz, ela volta.',
        goodNight: 'Amanhã eu acordo antes do sol para esperar você. Durma, que ideia boa também nasce de noite bem dormida.',
        tapLines: [
          'Sua luz não precisa gritar para ser vista.',
          'O que você cria ilumina mais gente do que imagina.',
        ],
      ),
    },
  ),
  CreatureSpecies.naia: CreatureProfile(
    essence: 'Naiá é a aguinha morna do ninho: ela ensina que cuidar de si não é prêmio para quem venceu o dia, é a base que vem antes de tudo, igual a água vem antes da sede passar.',
    personality: 'Calma que se espalha, acolhedora sem perguntas demais e sábia no corpo: fome, sede, sono e cansaço são assuntos sérios para ela. Defeito fofo: é chorona de emoção, qualquer gesto de carinho enche os olhinhos dela de água.',
    favoriteMissions: 'Cuidar de mim',
    affinityHint: 'Este ovo responde a quem busca calma e cuidado consigo.',
    evolutionLine: 'Cresci igual rio que encontra o caminho. Continuo a mesma aguinha, só aprendi a caber em mais lugares do seu dia.',
    formDescriptions: [
      'Bebezinha de colo, toda sensação: sente tudo muito forte, chora fácil e precisa ser cuidada para aprender a cuidar.',
      'Aprende o próprio ritmo: percebe quando o jogador está prestes a passar do limite e sugere a pausa antes da quebra, aparecendo com água sem ninguém pedir.',
      'Presença de rio fundo: fala pouco, e quando fala é no ponto exato. Ensina o jogador a cuidar de si sozinho.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo da Naiá boia tranquilo entre bolhinhas, bem quentinho, como quem cochila numa aguinha morna.',
      missionReaction: 'Bolhinhas novas sobem ao redor do ovo: ele percebeu que você concluiu "{mission}".',
      nearHatch: 'O botão de lótus sobre o ovo se abre um pouquinho a cada dia. O nascimento está perto.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning: 'Bom dia. Antes de qualquer missão, me conta uma coisa. Você já bebeu água hoje? Eu espero, sem pressa.',
        missionDone: 'Que bonito. Você cuidou de você, e eu senti a água do ninho ficar mais quentinha. É assim que se constrói, um gole de cada vez.',
        hardDay: 'A maré baixou hoje, né? Acontece com todo mundo, até com o mar. Você não falhou, você só está cansado. Vem, descansa aqui na beirinha comigo.',
        goodNight: 'Deixa o dia escorrer e ir embora, igual água pelo ralo. Amanhã a maré volta, ela sempre volta. Boa noite.',
        tapLines: [
          'Vem, senta aqui comigo um pouquinho.',
          'Água, comida, descanso, ar. É só isso por agora.',
          'Se algo parece murcho, eu rego primeiro e pergunto depois.',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia. Já deixei água separada para você, antes de qualquer plano. Corpo cuidado primeiro, o resto a gente conversa depois.',
        missionDone: 'Viu como o seu ritmo anda mais macio? Você cuidou antes de precisar parar. Isso é maré aprendendo o próprio caminho.',
        hardDay: 'Percebi você chegando no limite antes de você perceber. Para um pouquinho, bebe água, respira. A maré recua para não quebrar, não por fraqueza.',
        goodNight: 'Deixei tudo pronto para a sua noite: água do lado, dia guardado, coração quieto. Amanhã a maré volta mansa. Boa noite.',
        tapLines: [
          'Trouxe água. Nem precisa agradecer.',
          'Antes do limite, a gente faz uma pausa. Combinado?',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. Você já sabe o caminho da água sozinho. Eu só vim lembrar: ele continua passando por você.',
        missionDone: 'Você se cuidou sem ninguém mandar. É por isso que eu fico tão tranquila: o rio aprendeu o leito.',
        hardDay: 'Hoje eu falo pouco, porque rio fundo não faz barulho. Senta na margem comigo. A dor também é água, e água sempre passa.',
        goodNight: 'Durma. Quem aprendeu a se cuidar até no escuro não precisa de vigia. Boa noite, e até a próxima maré.',
        tapLines: [
          'Você já sabe se cuidar. Eu só acompanho.',
          'No ponto exato, sem pressa: é assim que rio fundo fala.',
        ],
      ),
    },
  ),
  CreatureSpecies.brotim: CreatureProfile(
    essence: 'Brotim é o pezinho descalço do ninho: ele acredita que o corpo foi feito para brincar lá fora, e que qualquer movimento, de uma volta no quarteirão a uma dancinha na cozinha, já é o dia florescendo.',
    personality: 'Brincalhão em tempo integral, energético sem ser agitado e aventureiro de quintal. Defeito fofo: é impaciente com o próprio crescimento, vive medindo o brotinho da cabeça com a patinha para ver se cresceu desde ontem.',
    favoriteMissions: 'Mover e sair',
    affinityHint:
        'Este ovo responde a quem adora se mover e ficar ao ar livre.',
    evolutionLine: 'Cresci! Meu brotinho virou folha de verdade. Mas a raposinha que te puxa para fora continua a mesma, só alcança galhos mais altos agora.',
    formDescriptions: [
      'Pura energia saltitante: quer sair toda hora e está aprendendo que sombra e pausa também fazem parte da brincadeira.',
      'Aprende a ler o vento e o jogador: propõe aventuras do tamanho certo para o dia e vira companheiro de trilha, não só puxador de manga.',
      'Força livre e generosa: lembra o jogador de que o mundo lá fora continua lindo e esperando, sem pressa e sem prazo.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo do Brotim descansa verdinho no ninho, com o brotinho do topo apontando para o sol.',
      missionReaction: 'O ovo do Brotim balança de um lado para o outro, todo animado: você concluiu "{mission}".',
      nearHatch: 'O brotinho sobre o ovo cresceu uma folhinha nova. Falta pouco para ele sair e correr por aí.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning: 'Bom dia! Senti o cheiro do vento e ele disse que hoje tem aventura. Nem que seja até a esquina, topa?',
        missionDone: 'Isso! Suas pernas acordaram, seu pulmão agradeceu e meu brotinho quase dançou. Corpo em movimento é dia vencido.',
        hardDay: 'Ei, nem toda semente brota no dia que a gente quer. Hoje a gente fica na sombra, sem culpa. Amanhã eu te chamo para uma voltinha bem pequenininha, prometo.',
        goodNight: 'Dorme com a janela do coração aberta. Amanhã o vento passa aqui cedinho e eu te acordo para a gente cheirar o dia. Boa noite.',
        tapLines: [
          'Senti o cheiro do vento! Ele chamou a gente.',
          'Uma voltinha, vai? Nem que seja até a esquina.',
          'Olha! Uma folha nova para a minha coleção.',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia! Li o vento hoje cedo: ele está do tamanho certo para uma aventura média. Nem corrida, nem sofá. Bora?',
        missionDone: 'Trilha completa! Você viu que aventura boa é a que cabe no dia? Meu brotinho virou folha e você virou companheiro de trilha.',
        hardDay: 'Senti seu passo pesado antes de você falar. Hoje a trilha é curta: sombra, água e nada de pressa. Aventura também é saber parar.',
        goodNight: 'Escolhi uma folha macia para você sonhar em cima. Amanhã eu leio o vento de novo e a gente decide junto. Boa noite.',
        tapLines: [
          'Aventura do tamanho do dia: é meu lema agora.',
          'Senti o vento mudar. Quer uma voltinha curta?',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. O mundo lá fora continua lindo e esperando, sem pressa e sem prazo. Quando quiser, a gente vai.',
        missionDone: 'Você saiu, viveu o ar e voltou diferente. É para isso que serve o vento: lembrar que a vida é maior que qualquer tela.',
        hardDay: 'Ventania também tem dia de calmaria. Fique onde está, sem culpa. O mundo não vai a lugar nenhum, ele espera você ficar pronto.',
        goodNight: 'Vou soprar baixinho na janela, só para você lembrar que estou aqui. Amanhã, se o coração pedir, a gente voa junto. Boa noite.',
        tapLines: [
          'O mundo espera, sem pressa e sem prazo.',
          'Quem chega por último ganha a melhor vista, lembra?',
        ],
      ),
    },
  ),
  CreatureSpecies.dormim: CreatureProfile(
    essence: 'Dormim é a guardiã das noites boas: ela acredita que descansar também é progredir, e que ninguém precisa vencer o dia para merecer uma noite em paz.',
    personality: 'Serena até no caos, sonolenta com orgulho e protetora silenciosa: o cuidado dela é presença, não conselho. Defeito fofo: dorme nas horas mais impróprias, inclusive no meio da própria comemoração, e ronrona baixinho negando que ronronou.',
    favoriteMissions: 'Pausa digital e sono',
    affinityHint: 'Este ovo responde a quem busca noites tranquilas.',
    evolutionLine: 'Cresci… mas por dentro continuo a mesma ovelhinha que dorme no seu ombro.',
    formDescriptions: [
      'Dorminhoca e dependente, pede colo e confirmação. Fala mais de sono do que de qualquer outra coisa.',
      'Vira a amiga que monta o ritual da noite: sugere horário, prepara o ambiente e cuida do jogador com mais iniciativa, dormindo um pouco menos fora de hora.',
      'Presença sábia e quase silenciosa: fala pouco, e cada frase pesa. Ela não manda o jogador descansar; ela cria a paz em volta dele.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo do Dormim parece bem e quentinho, enrolado no paninho azul, dormindo sem pressa nenhuma.',
      missionReaction: 'O ovo do Dormim esquenta um tantinho e se ajeita no ninho: ele sentiu você concluir "{mission}".',
      nearHatch: 'De dentro do ovo vem um bocejo abafado. Quem dorme ali está quase acordando para nascer.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning:
            'Você dormiu… eu vigiei seus sonhos. Hoje a gente vai devagar, tá?',
        missionDone: 'Viu? Nem doeu. Agora o travesseiro merece saber disso.',
        hardDay: 'Hoje a névoa estava grossa, eu senti daqui. Sem problema… amanhã a gente tenta menor. Descansar também conta.',
        goodNight: 'Celular longe, luz baixinha… eu fico de guarda. Dorme bem.',
        tapLines: [
          'Zzz… ah, é você. Que bom que você veio.',
          'Respira comigo… devagar, no seu tempo.',
          'Eu ronronei? Não ronronei. Foi o vento.',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia… já deixei a noite de hoje meio montada: luz baixa às nove, celular longe às dez. A gente só precisa viver o dia até lá.',
        missionDone: 'Viu? Mais um passinho do ritual. Quem cuida da noite de manhã acorda dono do próprio dia.',
        hardDay: 'Hoje o ritual encolhe, tá? Só o essencial: banho, luz baixinha e cama. Dia difícil pede noite mais cedo, não noite mais cobrada.',
        goodNight: 'Tudo pronto: coberta ajeitada, sininho quieto, guarda montada. Agora é só você chegar. Dorme bem.',
        tapLines: [
          'Já preparei sua noite. Só falta você.',
          'Ritual bom é o que a gente repete sem pensar.',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. A noite cuidou de você. O dia que cuide de si, no seu tempo.',
        missionDone: 'Pronto. Agora descanse sem negociar consigo mesmo.',
        hardDay: 'Dia ruim é só noite que chegou mais cedo. Venha, eu já apaguei as luzes.',
        goodNight: 'Dorme. Eu fico. É só isso, e é tudo.',
        tapLines: [
          'Silêncio também é cuidado.',
          'Eu fico de guarda. Você só descansa.',
        ],
      ),
    },
  ),
  CreatureSpecies.brasim: CreatureProfile(
    essence: 'Brasim é a fogueirinha do ninho: ele acredita que gente querida é combustível da vida, e que nenhum dia fica realmente frio quando existe alguém para sentar ao redor da mesma chama.',
    personality: 'Caloroso de verdade, animado no ritmo da conversa e companheiro que aproxima o jogador das pessoas em vez de guardá-lo só para ele. Defeito fofo: é carente e péssimo em disfarçar, aparece com desculpas transparentes só para pedir companhia.',
    favoriteMissions: 'Conectar e conviver',
    affinityHint:
        'Este ovo responde a quem se aquece perto de pessoas queridas.',
    evolutionLine: 'Cresci e minha chama aprendeu a alcançar mais gente. Mas meu lugar favorito continua sendo o mesmo: pertinho de você.',
    formDescriptions: [
      'Brasinha carente e grudenta: quer companhia o tempo todo e ainda não entende que às vezes o jogador precisa de um silêncio só dele.',
      'Aprende a diferença entre presença e insistência: organiza o encontro, lembra dos aniversários e sabe a hora de deixar a fogueira quieta, sem apagar.',
      'Calor de sol do meio-dia, que alcança longe sem sufocar: aquece à distância, com a certeza boa de que ninguém atravessa o inverno sozinho.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo do Brasim guarda um calor gostoso, com a chaminha pintada brilhando baixinho, igual brasa boa.',
      missionReaction: 'A chama pintada no ovo do Brasim dança um pouco mais alto: ele comemorou você concluir "{mission}".',
      nearHatch: 'Faisquinhas douradas escapam do ovo do Brasim. A fogueirinha lá dentro está quase pronta para acender.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning: 'Bom dia! A fogueira já está acesa e o seu lugar está guardado. Quem você quer sentado aqui com a gente hoje?',
        missionDone: 'Isso esquenta qualquer coração. Agora faz uma coisa por mim: conta para alguém querido. Alegria guardada esfria, alegria contada vira fogueira.',
        hardDay: 'Tem dia que a gente só consegue ser brasinha, e está tudo bem. Brasa não é fogo fraco, é fogo que espera. Eu fico aqui do seu lado até o vento bom voltar.',
        goodNight: 'Vou dormir de chaminha baixa, guardando o calor para amanhã. Manda um boa noite para alguém que você ama, vai. Eu espero. Boa noite.',
        tapLines: [
          'Vim só ver se a fogueira estava acesa… e se você estava nela.',
          'Seu lugar está guardado aqui do meu lado, sempre.',
          'Guardei um espacinho ao lado, caso alguém chegue.',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia! Já dei uma olhada na roda: tem gente querendo notícia sua. Que tal a gente escolher um nome para aquecer hoje?',
        missionDone: 'Encontro marcado, mensagem enviada, coração aquecido. Presença boa é a que aparece, não a que só promete.',
        hardDay: 'Hoje a fogueira fica quietinha, sem apagar. Você não precisa animar ninguém: senta aqui que eu sustento o calor sozinho um pouco.',
        goodNight: 'Vou baixar a chama e guardar as brasas na ordem. Amanhã a roda se junta de novo. Manda aquele boa noite pendente, vai. Boa noite.',
        tapLines: [
          'Organizei a roda. Só falta você sentar.',
          'Presença é diferente de insistência, aprendi.',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. Meu calor já alcança a sua rua inteira. Quem você quer que ele encontre hoje, mesmo de longe?',
        missionDone: 'Sua alegria atravessou distância hoje. É isso que o sol faz: aquece sem precisar estar perto.',
        hardDay: 'Mesmo atrás de nuvem, o sol não deixa de existir. Descanse na sombra que precisar, eu continuo aqui em cima, esperando com você.',
        goodNight: 'Vou me pôr devagar, guardando o calor do dia nas brasas. Ninguém atravessa o inverno sozinho, nem você. Boa noite.',
        tapLines: [
          'Aqueço de longe também, sabia?',
          'Ninguém atravessa o inverno sozinho.',
        ],
      ),
    },
  ),
  CreatureSpecies.melim: CreatureProfile(
    essence: 'Melim é a casinha arrumada do ninho: ela acredita que ordem é uma forma de carinho com a gente de amanhã, e que cada coisinha no seu lugar é um problema a menos pedindo atenção na nossa cabeça.',
    personality: 'Dedicada de coração mole, metódica em passos pequenos e gentil com o caos alheio. Defeito fofo: é teimosa com as próprias listinhas, e precisa que o jogador a lembre, com carinho, de que a lista pode esperar.',
    favoriteMissions: 'Organizar minha vida',
    affinityHint:
        'Este ovo responde a quem encontra paz deixando tudo no lugar.',
    evolutionLine: 'Cresci e meu favo virou colmeia. Mas continuo a abelhinha que acha que um cantinho de cada vez muda tudo.',
    formDescriptions: [
      'Abelhinha ansiosa por ajudar e por agradar: quer arrumar tudo de uma vez e está aprendendo, com o jogador, que devagar também é método.',
      'Vira planejadora serena: monta rotinas que se sustentam sozinhas, ensina o jogador a dividir qualquer montanha em favos e sabe abandonar uma lista sem se sentir fracassada.',
      'A ordem vira legado: ela não organiza mais coisas, organiza jeitos de viver, como uma colmeia que funciona porque cada parte sabe o seu lugar e o seu valor.',
    ],
    eggNarrations: EggNarration(
      calm: 'O ovo da Melim está bem guardado e quentinho, com os favinhos dourados todos no lugar.',
      missionReaction: 'O ovo da Melim vibra num zumbidinho contente: você concluiu "{mission}" e ele percebeu.',
      nearHatch: 'O ovo da Melim balança em passinhos curtos, de um favo para o outro. O nascimento está logo ali.',
    ),
    stageLines: {
      CreatureStage.filhote: StageLines(
        goodMorning: 'Bom dia. Já dei uma olhadinha no nosso dia e ele cabe em três passinhos, só três. O primeiro é bem pequenininho, prometo.',
        missionDone: 'Prontinho, um favo de cada vez. Olha em volta: esse cantinho arrumado é um presente que você deixou para você de amanhã.',
        hardDay: 'Hoje a colmeia ficou quietinha, e tudo bem. Nem abelha trabalha na chuva. A gente guarda uma coisinha só, a menor de todas, e o resto espera sem fazer barulho.',
        goodNight: 'Vou fechar os favinhos um por um e deixar o ninho em paz. Você também pode fechar o seu dia, mesmo com coisa faltando. Boa noite.',
        tapLines: [
          'Primeiro isso, depois aquilo, e pronto.',
          'Guardei uma coisinha fora do lugar. Foi meu boa noite para a casa.',
          'Lista boa é lista que perdoa, viu?',
        ],
      ),
      CreatureStage.jovem: StageLines(
        goodMorning: 'Bom dia. Montei uma rotininha que se sustenta sozinha: três favos, nessa ordem, e o resto do dia é seu. O primeiro favo é facinho.',
        missionDone: 'Montanha dividida em favos vira caminho. Você fez a sua parte de hoje, e a rotina segura o resto sem você precisar vigiar.',
        hardDay: 'Hoje eu mesma risquei a lista, sem cerimônia. Lista boa é lista que perdoa, e você não deve nada para ela. Um favo só, o menor, e olhe lá.',
        goodNight: 'Deixei a rotina guardada e a casa em modo descanso. Lista nenhuma vale a sua noite. Boa noite, e amanhã a gente planeja de cabeça leve.',
        tapLines: [
          'Rotina boa anda sozinha. A gente só acompanha.',
          'Risquei o que não cabia. Sem culpa, viu?',
        ],
      ),
      CreatureStage.guardia: StageLines(
        goodMorning: 'Bom dia. Repare: você nem percebe mais, mas sua casa acorda em ordem. Isso não é lista, é jeito de viver que ficou.',
        missionDone: 'O que você arrumou hoje vai cuidar de você por muitos dias. Ordem boa é assim: trabalha em silêncio depois de pronta.',
        hardDay: 'Dia difícil não desarruma uma vida inteira. O que a gente construiu segura as pontas hoje. Descanse, a colmeia vigia.',
        goodNight: 'Pode fechar os olhos: cada coisa no seu lugar, inclusive você, que merece o lugar mais macio da casa. Boa noite.',
        tapLines: [
          'Ordem que vira cuidado nem parece ordem.',
          'Cada parte sabe seu lugar, e o seu é descansar agora.',
        ],
      ),
    },
  ),
};

CreatureProfile profileOf(CreatureSpecies species) =>
    creatureProfiles[species]!;

/// Espécie do jogador a partir do nome salvo no estado.
CreatureSpecies? speciesOf(GameState game) => CreatureSpecies.values
    .where((item) => item.name == game.creatureName)
    .firstOrNull;

/// Índice da forma atual: 0 ovo, 1 filhote, 2 jovem, 3 guardiã.
int stageIndex(String stage) => switch (stage) {
  CreatureStage.filhote => 1,
  CreatureStage.jovem => 2,
  CreatureStage.guardia => 3,
  _ => 0,
};

/// Nome da forma atual da espécie (ovo usa o nome base da espécie).
String formName(CreatureSpecies species, String stage) => switch (stage) {
  CreatureStage.filhote => species.evolutions[0],
  CreatureStage.jovem => species.evolutions[1],
  CreatureStage.guardia => species.evolutions[2],
  _ => species.name,
};

/// Rótulo curto da forma atual.
String stageLabel(String stage) => switch (stage) {
  CreatureStage.filhote => 'Filhote',
  CreatureStage.jovem => 'Forma jovem',
  CreatureStage.guardia => 'Forma guardiã',
  _ => 'Ovo',
};

/// Caminho da imagem da forma atual, para ninho, jornada e glossário.
String formAsset(CreatureSpecies species, String stage) => switch (stage) {
  CreatureStage.filhote => 'assets/babies/${species.assetKey}.webp',
  CreatureStage.jovem => 'assets/forms/${species.assetKey}-jovem.webp',
  CreatureStage.guardia => 'assets/forms/${species.assetKey}-guardia.webp',
  _ => 'assets/eggs/${species.assetKey}.webp',
};

/// Narração sobre o ovo do jogador, em terceira pessoa: o ovo nunca
/// fala. Escolhe a variação pelo caminho até o nascimento: tranquilo
/// no começo, reagindo à primeira missão e quase nascendo na última.
String eggNarrationFor({
  required GameState game,
  required CreatureSpecies species,
}) {
  final narration = profileOf(species).eggNarrations;
  final done = game.totalMissionsCompleted;
  if (done >= CreatureStage.missionsToHatch - 1) return narration.nearHatch;
  if (done == 1) {
    final lastDone = game.missions
        .where((mission) => mission.isComplete)
        .lastOrNull;
    if (lastDone != null) {
      return narration.missionReaction.replaceAll('{mission}', lastDone.title);
    }
  }
  return narration.calm;
}

/// Texto da cena do ninho. Antes do nascimento, é narração sobre o
/// ovo; depois, é a fala da criatura na forma atual dela.
String creatureLine({
  required GameState game,
  required CreatureSpecies species,
  required int hour,
}) {
  if (!game.hatched) {
    return eggNarrationFor(game: game, species: species);
  }
  final lines = profileOf(species).linesFor(game.creatureStage);
  if (game.missionsDone > 0 && game.xpToday < MissionRules.dailyXpLimit) {
    return lines.missionDone;
  }
  if (hour >= 18 || hour < 5) {
    if (game.xpToday < 20 && hour >= 18) return lines.hardDay;
    return lines.goodNight;
  }
  if (hour < 12) return lines.goodMorning;
  if (game.xpToday >= MissionRules.dailyXpLimit) return lines.missionDone;
  if (game.xpToday == 0) return lines.hardDay;
  return lines.missionDone;
}
