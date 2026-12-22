import 'package:material_ui/material_ui.dart';

import 'game_rules.dart';
import 'nest_page.dart';
import 'notice_service.dart';
import 'ui_kit.dart';

/// Cartão "Avisos do seu Nidin" (etapa 6): ritmo, horário de silêncio,
/// ligar e desligar, e um botão para ver um aviso de exemplo na hora.
class NoticesSettingsCard extends StatelessWidget {
  const NoticesSettingsCard({
    super.key,
    required this.game,
    required this.settings,
    required this.onChanged,
  });

  final GameState game;
  final NoticeSettings settings;
  final ValueChanged<NoticeSettings> onChanged;

  void _showPreview(BuildContext context) {
    final notice = NoticeService.previewNotice(game: game, now: DateTime.now());
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aviso de exemplo'),
        content: SizedBox(width: 330, child: NoticeCard(notice: notice)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DawnCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFFFF1D6),
                child: Icon(Icons.notifications_active_outlined, color: C.deep),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Avisos do seu Nidin',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: C.ink,
                  ),
                ),
              ),
              Switch(
                value: settings.enabled,
                onChanged: (value) =>
                    onChanged(settings.copyWith(enabled: value)),
              ),
            ],
          ),
          const Text(
            'Na web os avisos são simulados e aparecem no ninho. '
            'No Android eles viram notificações de verdade.',
            style: TextStyle(color: C.deep, height: 1.35),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ritmo dos avisos',
            style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final rhythm in NoticeRhythm.values)
                ChoiceChip(
                  label: Text('${rhythm.label} (até ${rhythm.maxPerDay})'),
                  selected: settings.rhythm == rhythm,
                  onSelected: settings.enabled
                      ? (_) => onChanged(settings.copyWith(rhythm: rhythm))
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Não incomodar',
                  style: TextStyle(fontWeight: FontWeight.w800, color: C.ink),
                ),
              ),
              _HourPicker(
                value: settings.quietStartHour,
                enabled: settings.enabled,
                onChanged: (hour) =>
                    onChanged(settings.copyWith(quietStartHour: hour)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('às', style: TextStyle(color: C.deep)),
              ),
              _HourPicker(
                value: settings.quietEndHour,
                enabled: settings.enabled,
                onChanged: (hour) =>
                    onChanged(settings.copyWith(quietEndHour: hour)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: settings.enabled ? () => _showPreview(context) : null,
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Ver um aviso de exemplo'),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _HourPicker extends StatelessWidget {
  const _HourPicker({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<int>(
    value: value,
    underline: const SizedBox.shrink(),
    items: [
      for (var hour = 0; hour < 24; hour++)
        DropdownMenuItem(value: hour, child: Text('${hour}h')),
    ],
    onChanged: enabled
        ? (hour) {
            if (hour != null) onChanged(hour);
          }
        : null,
  );
}
