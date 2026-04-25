class_name DrawSystem
extends Node

enum DrawPoolType {
    NORMAL = 0,
    ELITE = 1,
    LEGEND = 2
}

var draw_cost: int = 3
var refresh_cost: int = 1

var current_candidates: Array[UnitResource] = []
var reroll_count: int = 0

signal draw_completed(candidates: Array[UnitResource])
signal unit_drawn(unit: UnitResource, index: int)
signal pool_refreshed(candidates: Array[UnitResource])
signal draw_failed(reason: String)

func _ready() -> void:
	print("[DrawSystem] Ready")

func can_draw() -> bool:
	return GameState.hero.gold >= draw_cost

func draw() -> Array[UnitResource]:
	if not can_draw():
		draw_failed.emit("Not enough gold")
		return []
	
	GameState.modify_gold(-draw_cost)
	reroll_count = 0
	
	current_candidates = _generate_candidates(5)
	
	draw_completed.emit(current_candidates)
	SignalBus.draw_completed.emit(current_candidates)
	
	print("[DrawSystem] Drew ", current_candidates.size(), " candidates")
	return current_candidates

func _generate_candidates(count: int) -> Array[UnitResource]:
	var candidates: Array[UnitResource] = []
	var all_units := ResourceManager.get_all_unit_ids()
	
	if all_units.is_empty():
		return candidates
	
	var player_level := GameState.hero.level
	var pool_weights := _get_pool_weights(player_level)
	
	for i in range(count):
		var pool_type := _roll_pool_type(pool_weights)
		var pool_units := _get_units_by_pool(pool_type)
		
		if not pool_units.is_empty():
			var random_index := randi() % pool_units.size()
			var unit_id := pool_units[random_index]
			var unit_resource := ResourceManager.get_unit(unit_id)
			if unit_resource:
				candidates.append(unit_resource)
	
	return candidates

func _get_pool_weights(level: int) -> Dictionary:
	match level:
		1, 2:
			return { DrawPoolType.NORMAL = 100, DrawPoolType.ELITE = 0, DrawPoolType.LEGEND = 0 }
		3, 4:
			return { DrawPoolType.NORMAL = 75, DrawPoolType.ELITE = 25, DrawPoolType.LEGEND = 0 }
		5, 6:
			return { DrawPoolType.NORMAL = 55, DrawPoolType.ELITE = 40, DrawPoolType.LEGEND = 5 }
		7, 8:
			return { DrawPoolType.NORMAL = 40, DrawPoolType.ELITE = 50, DrawPoolType.LEGEND = 10 }
		_:
			return { DrawPoolType.NORMAL = 30, DrawPoolType.ELITE = 50, DrawPoolType.LEGEND = 20 }

func _roll_pool_type(weights: Dictionary) -> int:
	var roll := randf() * 100
	var cumulative := 0.0
	
	for pool_type in weights:
		cumulative += float(weights[pool_type])
		if roll < cumulative:
			return pool_type
	
	return DrawPoolType.NORMAL

func _get_units_by_pool(pool_type: int) -> Array[StringName]:
	var all_units := ResourceManager.get_all_unit_ids()
	var pool_units: Array[StringName] = []
	
	for unit_id in all_units:
		var unit := ResourceManager.get_unit(unit_id)
		if not unit:
			continue
		
		match pool_type:
			DrawPoolType.NORMAL:
				if unit.star == 1:
					pool_units.append(unit_id)
			DrawPoolType.ELITE:
				if unit.star == 2:
					pool_units.append(unit_id)
			DrawPoolType.LEGEND:
				if unit.star == 3 or unit.star == 4:
					pool_units.append(unit_id)
	
	return pool_units

func select_candidate(index: int) -> bool:
	if index < 0 or index >= current_candidates.size():
		return false
	
	if GameState.hero.bench.size() >= 10:
		draw_failed.emit("Bench is full")
		return false
	
	var unit_resource := current_candidates[index]
	if not unit_resource:
		return false
	
	var unit_data := _unit_resource_to_dict(unit_resource)
	GameState.add_to_bench(unit_data)
	
	unit_drawn.emit(unit_resource, index)
	current_candidates.remove_at(index)
	
	print("[DrawSystem] Selected unit: ", unit_resource.name)
	return true

func _unit_resource_to_dict(unit: UnitResource) -> Dictionary:
	return {
		id = String(unit.id),
		name = unit.name,
		race = unit.race,
		star = unit.star,
		job = unit.job,
		base_hp = unit.base_hp,
		base_attack = unit.base_attack,
		base_defense = unit.base_defense,
		base_attack_speed = unit.base_attack_speed,
		base_move_speed = unit.base_move_speed,
		attack_range = unit.attack_range,
		skill_ids = unit.skill_ids.duplicate(),
		skill_unlock = unit.skill_unlock.duplicate()
	}

func can_refresh() -> bool:
	return GameState.hero.gold >= refresh_cost

func refresh() -> Array[UnitResource]:
	if not can_refresh():
		draw_failed.emit("Not enough gold to refresh")
		return []
	
	GameState.modify_gold(-refresh_cost)
	reroll_count += 1
	
	current_candidates = _generate_candidates(5)
	
	pool_refreshed.emit(current_candidates)
	
	print("[DrawSystem] Refreshed pool (reroll #", reroll_count, ")")
	return current_candidates

func get_current_candidates() -> Array[UnitResource]:
	return current_candidates.duplicate()

func get_reroll_count() -> int:
	return reroll_count

func get_draw_cost() -> int:
	return draw_cost

func get_refresh_cost() -> int:
	return refresh_cost

func sell_unit(unit_id: String) -> int:
	var sell_value := 1
	var unit_data := GameState.remove_from_bench(unit_id)
	
	if not unit_data.is_empty():
		GameState.modify_gold(sell_value)
		print("[DrawSystem] Sold unit for ", sell_value, " gold")
		return sell_value
	
	return 0
