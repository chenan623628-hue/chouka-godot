class_name MergeSystem
extends Node

const MERGE_REQUIREMENT: int = 3

signal merge_completed(result: Dictionary)
signal merge_failed(reason: String)

func _ready() -> void:
	print("[MergeSystem] Ready")

func can_merge(unit_id: String, location: String = "bench") -> bool:
	var units: Array[Dictionary] = _get_units_by_id(unit_id, location)
	return units.size() >= MERGE_REQUIREMENT

func _get_units_by_id(unit_id: String, location: String) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	
	if location == "bench":
		for unit in GameState.hero.bench:
			if unit.get("id", "") == unit_id:
				units.append(unit)
	elif location == "board":
		for unit in GameState.hero.board:
			if unit.get("id", "") == unit_id:
				units.append(unit)
	else:
		for unit in GameState.hero.bench + GameState.hero.board:
			if unit.get("id", "") == unit_id:
				units.append(unit)
	
	return units

func merge(unit_id: String) -> Dictionary:
	var result: Dictionary = {
		success = false,
		old_unit_id = unit_id,
		new_unit_id = "",
		new_star = 0,
		message = ""
	}
	
	var bench_units: Array[Dictionary] = _get_units_by_id(unit_id, "bench")
	var board_units: Array[Dictionary] = _get_units_by_id(unit_id, "board")
	
	if bench_units.size() < MERGE_REQUIREMENT and board_units.size() < MERGE_REQUIREMENT:
		result.message = "Not enough units to merge"
		merge_failed.emit(result.message)
		return result
	
	var target_location: String = "bench" if bench_units.size() >= MERGE_REQUIREMENT else "board"
	var units_to_merge: Array[Dictionary] = bench_units if target_location == "bench" else board_units
	
	var base_unit: Dictionary = units_to_merge[0]
	var current_star: int = base_unit.get("star", 1)
	
	if current_star >= 3:
		result.message = "Unit is already max star"
		merge_failed.emit(result.message)
		return result
	
	var new_star: int = current_star + 1
	var new_unit_id: String = _get_merged_unit_id(unit_id, new_star)
	
	_remove_units_for_merge(unit_id, target_location, MERGE_REQUIREMENT)
	
	var merged_unit_data: Dictionary = _create_merged_unit_data(base_unit, new_star, new_unit_id)
	
	if target_location == "bench":
		GameState.add_to_bench(merged_unit_data)
	else:
		var position: Dictionary = base_unit.get("position", { "x": 0, "y": 0 })
		GameState.add_to_board(merged_unit_data, position)
	
	result.success = true
	result.new_unit_id = new_unit_id
	result.new_star = new_star
	result.message = "Merged successfully"
	
	merge_completed.emit(result)
	SignalBus.merge_completed.emit(result)
	
	print("[MergeSystem] Merged ", unit_id, " (", current_star, " star) -> ", new_unit_id, " (", new_star, " star)")
	return result

func _get_merged_unit_id(unit_id: String, new_star: int) -> String:
	var parts: Array[String] = unit_id.split("_")
	if parts.size() >= 2:
		var base_id: String = parts[0]
		for i in range(1, parts.size()):
			if not parts[i].to_lower().begins_with("star"):
				base_id += "_" + parts[i]
		return "%s_%dstar" % [base_id, new_star]
	return "%s_%dstar" % [unit_id, new_star]

func _remove_units_for_merge(unit_id: String, location: String, count: int) -> void:
	var removed: int = 0
	
	for i in range(count):
		if location == "bench":
			GameState.remove_from_bench(unit_id)
		else:
			GameState.remove_from_board(unit_id)
		removed += 1
		if removed >= count:
			break

func _create_merged_unit_data(base_unit: Dictionary, new_star: int, new_unit_id: String) -> Dictionary:
	var star_multiplier: float = 1.0 + (new_star - 1) * 0.3
	
	var merged_data: Dictionary = base_unit.duplicate()
	merged_data["id"] = new_unit_id
	merged_data["star"] = new_star
	merged_data["base_hp"] = int(base_unit.get("base_hp", 100) * star_multiplier)
	merged_data["base_attack"] = int(base_unit.get("base_attack", 10) * star_multiplier)
	merged_data["base_defense"] = int(base_unit.get("base_defense", 0) * star_multiplier)
	
	return merged_data

func get_mergeable_units(location: String = "all") -> Array[Dictionary]:
	var mergeable: Array[Dictionary] = []
	var unit_counts: Dictionary = {}
	
	var source: Array[Dictionary]
	if location == "bench":
		source = GameState.hero.bench
	elif location == "board":
		source = GameState.hero.board
	else:
		source = GameState.hero.bench + GameState.hero.board
	
	for unit in source:
		var unit_id: String = unit.get("id", "")
		if unit_id.is_empty():
			continue
		
		if not unit_counts.has(unit_id):
			unit_counts[unit_id] = {
				count = 0,
				star = unit.get("star", 1),
				unit = unit
			}
		unit_counts[unit_id].count += 1
	
	for unit_id in unit_counts:
		var data: Dictionary = unit_counts[unit_id]
		if data.count >= MERGE_REQUIREMENT and data.star < 3:
			mergeable.append({
				unit_id = unit_id,
				count = data.count,
				star = data.star,
				can_merge = true
			})
	
	return mergeable

func auto_merge() -> int:
	var merged_count: int = 0
	
	var mergeable: Array[Dictionary] = get_mergeable_units()
	
	for merge_data in mergeable:
		var unit_id: String = merge_data.get("unit_id", "")
		while can_merge(unit_id):
			var result: Dictionary = merge(unit_id)
			if result.get("success", false):
				merged_count += 1
			else:
				break
	
	return merged_count
