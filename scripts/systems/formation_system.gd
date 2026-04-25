class_name FormationSystem
extends Node

const MAX_BOARD_UNITS: int = 8
const MAX_BENCH_UNITS: int = 10

var selected_unit: Dictionary = {}
var is_dragging: bool = false

signal unit_selected(unit_data: Dictionary)
signal unit_deselected()
signal unit_moved(from: String, to: String, unit_data: Dictionary)
signal placement_failed(reason: String)

func _ready() -> void:
	print("[FormationSystem] Ready")

func select_unit(unit_data: Dictionary) -> void:
	if unit_data.is_empty():
		deselect_unit()
		return
	
	selected_unit = unit_data.duplicate()
	is_dragging = true
	
	unit_selected.emit(selected_unit)
	print("[FormationSystem] Selected unit: ", selected_unit.get("name", "Unknown"))

func deselect_unit() -> void:
	selected_unit = {}
	is_dragging = false
	unit_deselected.emit()

func move_to_board(unit_data: Dictionary, position: Dictionary) -> bool:
	if unit_data.is_empty():
		placement_failed.emit("No unit selected")
		return false
	
	if GameState.hero.board.size() >= MAX_BOARD_UNITS:
		placement_failed.emit("Board is full")
		return false
	
	var unit_id: String = unit_data.get("id", "")
	if unit_id.is_empty():
		placement_failed.emit("Invalid unit data")
		return false
	
	var removed: Dictionary = GameState.remove_from_bench(unit_id)
	if removed.is_empty():
		removed = GameState.remove_from_board(unit_id)
	
	if removed.is_empty():
		placement_failed.emit("Unit not found")
		return false
	
	var success: bool = GameState.add_to_board(removed, position)
	
	if success:
		unit_moved.emit("bench", "board", removed)
		deselect_unit()
		print("[FormationSystem] Moved unit to board: ", removed.get("name", "Unknown"))
	else:
		placement_failed.emit("Failed to place unit")
		GameState.add_to_bench(removed)
	
	return success

func move_to_bench(unit_data: Dictionary) -> bool:
	if unit_data.is_empty():
		placement_failed.emit("No unit selected")
		return false
	
	if GameState.hero.bench.size() >= MAX_BENCH_UNITS:
		placement_failed.emit("Bench is full")
		return false
	
	var unit_id: String = unit_data.get("id", "")
	if unit_id.is_empty():
		placement_failed.emit("Invalid unit data")
		return false
	
	var removed: Dictionary = GameState.remove_from_board(unit_id)
	if removed.is_empty():
		placement_failed.emit("Unit not found on board")
		return false
	
	var success: bool = GameState.add_to_bench(removed)
	
	if success:
		unit_moved.emit("board", "bench", removed)
		deselect_unit()
		print("[FormationSystem] Moved unit to bench: ", removed.get("name", "Unknown"))
	else:
		placement_failed.emit("Failed to move unit")
		GameState.add_to_board(removed, removed.get("position", {}))
	
	return success

func swap_units(unit1_data: Dictionary, unit2_data: Dictionary) -> bool:
	if unit1_data.is_empty() or unit2_data.is_empty():
		placement_failed.emit("Invalid units for swap")
		return false
	
	var unit1_id: String = unit1_data.get("id", "")
	var unit2_id: String = unit2_data.get("id", "")
	
	if unit1_id.is_empty() or unit2_id.is_empty():
		placement_failed.emit("Invalid unit IDs")
		return false
	
	var unit1_pos: Dictionary = unit1_data.get("position", {})
	var unit2_pos: Dictionary = unit2_data.get("position", {})
	
	var removed1: Dictionary = GameState.remove_from_board(unit1_id)
	var removed2: Dictionary = GameState.remove_from_board(unit2_id)
	
	if removed1.is_empty() or removed2.is_empty():
		if not removed1.is_empty():
			GameState.add_to_board(removed1, unit1_pos)
		if not removed2.is_empty():
			GameState.add_to_board(removed2, unit2_pos)
		placement_failed.emit("Failed to remove units for swap")
		return false
	
	GameState.add_to_board(removed1, unit2_pos)
	GameState.add_to_board(removed2, unit1_pos)
	
	print("[FormationSystem] Swapped units: ", removed1.get("name"), " <-> ", removed2.get("name"))
	return true

func get_board_units() -> Array[Dictionary]:
	return GameState.hero.board.duplicate()

func get_bench_units() -> Array[Dictionary]:
	return GameState.hero.bench.duplicate()

func get_board_count() -> int:
	return GameState.hero.board.size()

func get_bench_count() -> int:
	return GameState.hero.bench.size()

func can_place_on_board() -> bool:
	return get_board_count() < MAX_BOARD_UNITS

func can_place_on_bench() -> bool:
	return get_bench_count() < MAX_BENCH_UNITS

func get_selected_unit() -> Dictionary:
	return selected_unit.duplicate()

func has_selected_unit() -> bool:
	return not selected_unit.is_empty()

func start_battle() -> bool:
	if GameState.hero.board.is_empty():
		placement_failed.emit("No units on board to start battle")
		return false
	
	deselect_unit()
	print("[FormationSystem] Ready for battle with ", GameState.hero.board.size(), " units")
	return true

func clear_board() -> void:
	for unit in GameState.hero.board:
		if GameState.hero.bench.size() < MAX_BENCH_UNITS:
			GameState.remove_from_board(unit.get("id", ""))
			GameState.add_to_bench(unit)
	
	print("[FormationSystem] Cleared board")
