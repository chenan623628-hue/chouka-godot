class_name GameState
extends Node

var current_phase: int = SignalBus.GamePhase.LOADING
var current_level: int = 1
var battle_speed: float = 1.0
var game_time: float = 0.0
var battle_round: int = 0

var hero: Dictionary = {
	id = "hero_1",
	name = "指挥官",
	max_hp = 10,
	current_hp = 10,
	gold = 20,
	level = 1,
	exp = 0,
	bench = [] as Array[Dictionary],
	board = [] as Array[Dictionary],
	equipment = {} as Dictionary
}

var enemies: Array[Dictionary] = []
var battle_units: Array[Dictionary] = []
var relics: Array[Dictionary] = []
var relic_candidates: Array[Dictionary] = []
var draw_candidates: Array[Dictionary] = []
var last_draw_result: Array[Dictionary] = []
var current_event: Dictionary = {}

func reset(emit_signal: bool = true) -> void:
	current_phase = SignalBus.GamePhase.MENU
	current_level = 1
	battle_speed = 1.0
	game_time = 0.0
	battle_round = 0
	
	hero = {
		id = "hero_1",
		name = "指挥官",
		max_hp = 10,
		current_hp = 10,
		gold = 20,
		level = 1,
		exp = 0,
		bench = [] as Array[Dictionary],
		board = [] as Array[Dictionary],
		equipment = {} as Dictionary
	}
	
	enemies = []
	battle_units = []
	relics = []
	relic_candidates = []
	draw_candidates = []
	last_draw_result = []
	current_event = {}
	
	if emit_signal:
		SignalBus.game_start.emit()

func modify_gold(amount: int) -> void:
	var old_gold = hero.gold
	hero.gold = maxi(0, hero.gold + amount)
	SignalBus.gold_changed.emit(hero.gold, amount)

func modify_hp(amount: int) -> void:
	var old_hp = hero.current_hp
	hero.current_hp = maxi(0, mini(hero.max_hp, hero.current_hp + amount))
	SignalBus.hp_changed.emit(hero.current_hp, hero.max_hp, amount)
	
	if hero.current_hp <= 0:
		current_phase = SignalBus.GamePhase.GAME_OVER
		SignalBus.game_over.emit(current_level)

func add_to_bench(unit: Dictionary) -> bool:
	if hero.bench.size() >= 10:
		return false
	hero.bench.append(unit)
	SignalBus.unit_placed.emit(unit, "bench", {})
	return true

func remove_from_bench(unit_id: String) -> Dictionary:
	for i in range(hero.bench.size()):
		if hero.bench[i].get("id", "") == unit_id:
			var unit = hero.bench[i]
			hero.bench.remove_at(i)
			SignalBus.unit_removed.emit(unit, "bench")
			return unit
	return {}

func add_to_board(unit: Dictionary, position: Dictionary) -> bool:
	if hero.board.size() >= 8:
		return false
	unit["position"] = position
	hero.board.append(unit)
	SignalBus.unit_placed.emit(unit, "board", position)
	return true

func remove_from_board(unit_id: String) -> Dictionary:
	for i in range(hero.board.size()):
		if hero.board[i].get("id", "") == unit_id:
			var unit = hero.board[i]
			hero.board.remove_at(i)
			SignalBus.unit_removed.emit(unit, "board")
			return unit
	return {}

func serialize() -> String:
	var save_data = {
		hero = hero,
		current_level = current_level,
		current_phase = current_phase,
		relics = relics
	}
	return JSON.stringify(save_data)

func deserialize(data: String) -> void:
	var json = JSON.new()
	var result = json.parse(data)
	if result == OK:
		var parsed = json.get_data()
		hero = parsed.get("hero", hero)
		current_level = parsed.get("current_level", 1)
		current_phase = parsed.get("current_phase", SignalBus.GamePhase.MENU)
		relics = parsed.get("relics", [])
		SignalBus.game_load.emit()

func maxi(a: int, b: int) -> int:
	return a if a > b else b

func mini(a: int, b: int) -> int:
	return a if a < b else b
