extends Node

enum GamePhase { LOADING, MENU, PREPARING, CHOOSING, CHOOSING_RELIC, BATTLE, RANDOM_EVENT, LEVEL_COMPLETE, GAME_OVER }
enum UnitRace { HUMAN, ORC, UNDEAD, NIGHTELF, NEUTRAL }
enum UnitJob { FARMER, WARRIOR, TANK, RANGED, CASTER, SUPPORT, HUNTER, FLYING }
enum SkillType { PASSIVE, ACTIVE, TRIGGER }
enum SkillTriggerEvent { ON_ATTACK, ON_HIT, ON_DEAD, ON_HP_BELOW, ON_KILL }
enum DrawPoolType { NORMAL, ELITE, LEGEND }

signal gold_changed(amount: int, delta: int)
signal hp_changed(current: int, max_hp: int, delta: int)
signal level_up(new_level: int, old_level: int)
signal phase_changed(from_phase: int, to_phase: int)

signal battle_start()
signal battle_end(victory: bool)
signal battle_round(round_data: Dictionary)
signal unit_died(unit: Node2D, killer: Node2D)
signal unit_attacked(source: Node2D, target: Node2D, damage: int)
signal skill_triggered(skill_id: StringName, unit: Node2D, target: Node2D)

signal unit_placed(unit_data: Dictionary, location: String, position: Dictionary)
signal unit_removed(unit_data: Dictionary, location: String)

signal relic_chosen(relic_data: Dictionary)
signal draw_completed(candidates: Array)
signal merge_completed(result: Dictionary)

signal level_complete(level_data: Dictionary)
signal level_failed(level_data: Dictionary)
signal game_start()
signal game_over(reached_level: int)
signal game_load()