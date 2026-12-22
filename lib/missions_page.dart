import 'package:material_ui/material_ui.dart';

import 'game_rules.dart';
import 'missions_data.dart';
import 'ui_kit.dart';

class MissionsPage extends StatelessWidget {
  const MissionsPage({
    super.key,
    required this.game,
    required this.onToggle,
    required this.onAdvance,
    required this.onRepeat,
    required this.onSwap,
    required this.onSaveTemplate,
    required this.onDeleteTemplate,
  });

  final GameState game;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onAdvance;
  final ValueChanged<String> onRepeat;
  final void Function(String missionId, PlannedMission replacement) onSwap;
  final ValueChanged<MissionTemplate> onSaveTemplate;
  final ValueChanged<String> onDeleteTemplate;

  Future<void> _openCreator(
    BuildContext context, {
    MissionTemplate? initial,
    MissionSuggestion? suggestion,
  }) async {
    final created = await Navigator.of(context).push<MissionTemplate>(
      MaterialPageRoute(
        builder: (_) =>
            MissionCreatorPage(initial: initial, suggestion: suggestion),
      ),
    );
    if (created != null) onSaveTemplate(created);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MissionTemplate template,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir missão?'),
        content: Text(
          '"${template.title}" sai das suas missões e dos próximos dias. '
          'O que você já ganhou com ela fica guardado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDeleteTemplate(template.id);
  }

  Future<void> _openSwapPicker(
    BuildContext context,
    PlannedMission mission,
  ) async {
    final todayIds = game.missions.map((item) => item.id).toSet();
    final candidates = game.templates
        .where((template) => !todayIds.contains(template.id))
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Você ainda não tem outra missão criada para trocar. '
            'Crie uma em Minhas missões.',
          ),
        ),
      );
      return;
    }
    final chosen = await showModalBottomSheet<MissionTemplate>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text(
                'Troca de emergência',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                'A missão nova entra com o mesmo XP da missão trocada.',
              ),
            ),
            for (final template in candidates)
              ListTile(
                leading: _IconThumb(iconId: template.iconId, size: 40),
                title: Text(template.title),
                subtitle: Text(template.category),
                onTap: () => Navigator.pop(context, template),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) onSwap(mission.id, chosen.toPlannedMission());
  }

  @override
  Widget build(BuildContext context) {
    final warnings = weeklyPlanWarnings(game.templates);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        const PageTitle(
          title: 'Missões',
          subtitle: 'Seu plano de hoje nasce das missões que você criou e dos dias que você marcou para cada uma.',
        ),
        const SizedBox(height: 14),
        DawnCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${game.xpToday} de 100 XP hoje',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: C.ink,
                ),
              ),
              const SizedBox(height: 10),
              Progress(value: game.xpToday / 100),
              const SizedBox(height: 8),
              Text(
                game.missions.isEmpty
                    ? 'Nenhuma missão marcada para hoje.'
                    : '${game.missionsDone} de ${game.missions.length} missões concluídas  •  ${game.brilhos} Brilhos',
                style: const TextStyle(
                  color: C.deep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (game.templates.isEmpty) ...[
          DawnCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Crie suas primeiras missões',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: C.ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Seu ovo já está no ninho. Agora conte ao Dawnest o que '
                  'você quer fazer fora do celular: você cria a missão, '
                  'escolhe o ícone, o XP e os dias da semana em que ela '
                  'aparece.',
                  style: TextStyle(color: C.deep, height: 1.35),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openCreator(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Criar minha primeira missão'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        const _SectionTitle('Plano de hoje'),
        if (game.missions.isEmpty)
          const InfoCard(
            icon: Icons.calendar_today_outlined,
            title: 'Dia livre no plano',
            text:
                'Nenhuma missão sua está marcada para o dia de hoje. '
                'Edite uma missão e marque este dia da semana, ou crie uma nova.',
          )
        else
          for (final mission in game.missions) ...[
            _TodayMissionTile(
              mission: mission,
              swapUsed: game.emergencySwapUsed,
              onToggle: () => onToggle(mission.id),
              onAdvance: () => onAdvance(mission.id),
              onRepeat: () => onRepeat(mission.id),
              onSwap: () => _openSwapPicker(context, mission),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 8),
        const _SectionTitle('Minhas missões'),
        if (game.templates.isEmpty)
          const InfoCard(
            icon: Icons.flag_outlined,
            title: 'Nenhuma missão criada ainda',
            text: 'Suas missões aparecem aqui e voltam sozinhas nos dias da semana que você marcar.',
          )
        else
          for (final template in game.templates) ...[
            _TemplateTile(
              template: template,
              onEdit: () => _openCreator(context, initial: template),
              onDelete: () => _confirmDelete(context, template),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed: () => _openCreator(context),
          icon: const Icon(Icons.add),
          label: const Text('Criar missão'),
        ),
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 14),
          for (final warning in warnings) ...[
            InfoCard(
              icon: Icons.lightbulb_outline,
              title: 'De olho na semana',
              text: warning,
            ),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 8),
        const _SectionTitle('Sugestões para começar'),
        const Text(
          'Toque em uma sugestão para abrir o criador já preenchido. '
          'Ajuste do seu jeito e salve como sua.',
          style: TextStyle(color: C.deep, height: 1.35),
        ),
        const SizedBox(height: 10),
        for (final suggestion in missionSuggestions) ...[
          DawnCard(
            padding: const EdgeInsets.all(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openCreator(context, suggestion: suggestion),
              child: Row(
                children: [
                  _IconThumb(iconId: suggestion.iconId, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestion.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: C.ink,
                          ),
                        ),
                        Text(
                          categoryById(suggestion.categoryId).label,
                          style: const TextStyle(color: C.deep, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Pill(icon: Icons.bolt, label: '${suggestion.xp} XP'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w900,
        color: C.ink,
      ),
    ),
  );
}

class _IconThumb extends StatelessWidget {
  const _IconThumb({required this.iconId, required this.size});
  final String iconId;
  final double size;
  @override
  Widget build(BuildContext context) {
    if (iconId.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: C.blue,
        child: const Icon(Icons.flag_outlined, color: C.ink),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        iconAsset(iconId),
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _TodayMissionTile extends StatelessWidget {
  const _TodayMissionTile({
    required this.mission,
    required this.swapUsed,
    required this.onToggle,
    required this.onAdvance,
    required this.onRepeat,
    required this.onSwap,
  });

  final PlannedMission mission;
  final bool swapUsed;
  final VoidCallback onToggle;
  final VoidCallback onAdvance;
  final VoidCallback onRepeat;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final done = mission.isComplete;
    final percent = (mission.completion * 100).round();
    return DawnCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: Row(
              children: [
                _IconThumb(iconId: mission.iconId, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mission.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: C.ink,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      Text(
                        mission.goal.isEmpty
                            ? mission.category
                            : '${mission.category}  •  ${mission.goal}',
                        style: const TextStyle(color: C.deep, fontSize: 13),
                      ),
                      if (mission.repetitions > 0)
                        Text(
                          'Rodada ${mission.repetitions + 1} de hoje',
                          style: const TextStyle(
                            color: C.deep,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                Pill(icon: Icons.bolt, label: '${mission.xp} XP'),
                const SizedBox(width: 6),
                Icon(
                  done ? Icons.check_circle : Icons.circle_outlined,
                  color: done ? Colors.green.shade700 : C.deep,
                ),
              ],
            ),
          ),
          if (!done && mission.completion > 0) ...[
            const SizedBox(height: 10),
            Progress(value: mission.completion),
            const SizedBox(height: 4),
            Text(
              '$percent% feito. Cada toque de progresso vale um marco de 25%.',
              style: const TextStyle(color: C.deep, fontSize: 12),
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            children: [
              if (!done)
                TextButton.icon(
                  onPressed: onAdvance,
                  icon: const Icon(Icons.percent, size: 18),
                  label: const Text('Progresso +25%'),
                ),
              if (done)
                TextButton.icon(
                  onPressed: onRepeat,
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text('Repetir hoje'),
                ),
              if (!done)
                TextButton.icon(
                  onPressed: swapUsed ? null : onSwap,
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: Text(
                    swapUsed ? 'Troca de hoje já usada' : 'Troca de emergência',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.onEdit,
    required this.onDelete,
  });

  final MissionTemplate template;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final category = categoryByLabel(template.category);
    return DawnCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconThumb(iconId: template.iconId, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: C.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: category.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            template.goal.isEmpty
                                ? template.category
                                : '${template.category}  •  ${template.goal}',
                            style: const TextStyle(color: C.deep, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Pill(icon: Icons.bolt, label: '${template.xp} XP'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var day = 1; day <= 7; day++)
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: template.weekdays.contains(day)
                        ? C.deep
                        : C.lavender.withValues(alpha: .25),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    weekdayLetters[day - 1],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: template.weekdays.contains(day)
                          ? Colors.white
                          : C.deep,
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: C.deep),
                tooltip: 'Editar missão',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: C.deep),
                tooltip: 'Excluir missão',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Formulário de criação e edição de missão do jogador.
class MissionCreatorPage extends StatefulWidget {
  const MissionCreatorPage({super.key, this.initial, this.suggestion});

  final MissionTemplate? initial;
  final MissionSuggestion? suggestion;

  @override
  State<MissionCreatorPage> createState() => _MissionCreatorPageState();
}

class _MissionCreatorPageState extends State<MissionCreatorPage> {
  late final TextEditingController nameController;
  late final TextEditingController goalController;
  late String categoryId;
  late String iconId;
  late int xp;
  late Set<int> weekdays;
  String? error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final suggestion = widget.suggestion;
    nameController = TextEditingController(
      text: initial?.title ?? suggestion?.title ?? '',
    );
    goalController = TextEditingController(
      text: initial?.goal ?? suggestion?.goal ?? '',
    );
    categoryId = initial != null
        ? categoryByLabel(initial.category).id
        : (suggestion?.categoryId ?? 'criar');
    iconId =
        initial?.iconId ??
        suggestion?.iconId ??
        categoryById(categoryId).iconIds.first;
    xp = initial?.xp ?? suggestion?.xp ?? 20;
    weekdays = initial?.weekdays.toSet() ?? {1, 2, 3, 4, 5, 6, 7};
  }

  @override
  void dispose() {
    nameController.dispose();
    goalController.dispose();
    super.dispose();
  }

  void _save() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      setState(() => error = 'Dê um nome para a sua missão.');
      return;
    }
    if (weekdays.isEmpty) {
      setState(
        () => error = 'Marque pelo menos um dia da semana para ela aparecer.',
      );
      return;
    }
    final category = categoryById(categoryId);
    Navigator.of(context).pop(
      MissionTemplate(
        id:
            widget.initial?.id ??
            'custom-${DateTime.now().microsecondsSinceEpoch}',
        title: name,
        category: category.label,
        iconId: iconId,
        xp: xp,
        weekdays: weekdays,
        goal: goalController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = categoryById(categoryId);
    return Scaffold(
      backgroundColor: C.cream,
      appBar: AppBar(
        backgroundColor: C.cream,
        foregroundColor: C.ink,
        title: Text(
          widget.initial == null ? 'Criar missão' : 'Editar missão',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const Text(
                'Nome da missão',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('mission-name-field'),
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Ler por 15 minutos',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Categoria',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in missionCategories)
                    ChoiceChip(
                      label: Text(item.label),
                      selected: categoryId == item.id,
                      avatar: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      onSelected: (_) => setState(() {
                        categoryId = item.id;
                        if (!item.iconIds.contains(iconId)) {
                          iconId = item.iconIds.first;
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Ícone',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final id in category.iconIds)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setState(() => iconId = id),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: iconId == id ? C.deep : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Image.asset(
                              iconAsset(id),
                              width: 62,
                              height: 62,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Vale $xp XP',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: C.ink,
                ),
              ),
              Slider(
                value: xp.toDouble(),
                min: MissionRules.minMissionXp.toDouble(),
                max: MissionRules.maxMissionXp.toDouble(),
                divisions: 7,
                label: '$xp XP',
                onChanged: (value) => setState(() => xp = value.round()),
              ),
              const Text(
                'De 5 a 40 XP, em passos de 5.',
                style: TextStyle(color: C.deep, fontSize: 13),
              ),
              const SizedBox(height: 18),
              const Text(
                'Aparece nestes dias',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var day = 1; day <= 7; day++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          label: Text(weekdayLetters[day - 1]),
                          selected: weekdays.contains(day),
                          showCheckmark: false,
                          onSelected: (selected) => setState(() {
                            if (selected) {
                              weekdays.add(day);
                            } else {
                              weekdays.remove(day);
                            }
                          }),
                        ),
                      ),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Todos os dias'),
                    onPressed: () =>
                        setState(() => weekdays = {1, 2, 3, 4, 5, 6, 7}),
                  ),
                  ActionChip(
                    label: const Text('Dias úteis'),
                    onPressed: () => setState(() => weekdays = {1, 2, 3, 4, 5}),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Meta ou duração (opcional)',
                style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('mission-goal-field'),
                controller: goalController,
                decoration: const InputDecoration(
                  hintText: 'Ex.: 20 minutos, 10 páginas, 1 copo',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 14),
                Text(
                  error!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Salvar missão'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
