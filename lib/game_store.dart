import 'package:shared_preferences/shared_preferences.dart';

import 'game_rules.dart';

class GameStore {
  static const _key = 'dawnest_game_state_v1';

  /// Verdadeiro quando o último [load] virou o dia e o dia anterior
  /// teve pelo menos uma missão cumprida: é o gancho do som de dia de
  /// cuidado (SoundCues.careDay).
  bool lastLoadBankedCareDay = false;

  Future<GameState> load({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final today = dateKey(current);
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null) {
      final initial = GameState(date: today, missions: const []);
      await save(initial);
      return initial;
    }
    try {
      final decoded = GameState.decode(saved);
      lastLoadBankedCareDay = decoded.date != today && decoded.xpToday > 0;
      // O plano do dia nasce dos modelos do jogador marcados para hoje.
      final state = decoded.date == today
          ? decoded.syncTodayPlan()
          : decoded.rolloverTo(
              today,
              planForWeekday(decoded.templates, current.weekday),
            );
      await save(state);
      return state;
    } catch (_) {
      final initial = GameState(date: today, missions: const []);
      await save(initial);
      return initial;
    }
  }

  Future<void> save(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, state.encode());
  }

  Future<GameState> reset({DateTime? now}) async {
    final initial = GameState(
      date: dateKey(now ?? DateTime.now()),
      missions: const [],
    );
    await save(initial);
    return initial;
  }
}
