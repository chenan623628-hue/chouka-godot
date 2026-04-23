class_name SignalBus
extends Node

enum GamePhase {
	LOADING = 0,
	MENU = 1,
	PREPARING = 2,
	CHOOSING = 3,
	CHOOSING_RELIC = 4,
	BATTLE = 5,
	RANDOM_EVENT = 6,
	LEVEL_COMPLETE = 7,
	GAME_OVER = 8
}

enum UnitRace {
	HUMAN = 0,
	ORC = 1,
	UNDEAD = 2,
	NIGHTELF = 3,
	NEUTRAL = 4
}

enum UnitJob {
	FARMER = 0,
	WARRIOR = 1,
	TANK = 2,
	RANGED = 3,
	CASTER = 4,
	SUPPORT = 5,
	HUNTER = 6,
	FLYING = 7
}

enum SkillType {
	PASSIVE = 0,
	ACTIVE = 1,
	TRIGGER = 2
}

enum SkillTriggerEvent {
	ON_ATTACK = 0,
	ON_HIT = 1,
	ON_DEAD = 2,
	ON_HP_BELOW = 3,
	ON_KILL = 4
}

enum DrawPoolType {
	NORMAL = 0,
	ELITE = 1,
	LEGEND = 2
}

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
signal draw_completed(candidates: Array[Dictionary])
signal merge_completed(result: Dictionary)

signal level_complete(level_data: Dictionary)
signal level_failed(level_data: Dictionary)
signal game_start()
signal game_over(reached_level: int)
signal game_load()
