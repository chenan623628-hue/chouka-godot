class_name TestM3Systems
extends Node

var test_results: Array[Dictionary] = []
var test_passed: int = 0
var test_failed: int = 0

func _ready() -> void:
	print("========================================")
	print("    M3 Systems Test Suite")
	print("========================================")
	
	_run_all_tests()
	
	_print_test_summary()

func _run_all_tests() -> void:
	_test_phase_controller()
	_test_game_state()
	_test_resource_manager()
	_test_buff_system()
	_test_draw_system()
	_test_merge_system()
	_test_formation_system()
	_test_tower_system()

func _test_phase_controller() -> void:
	print("\n[Test] PhaseController")
	
	var phase_ctrl := PhaseController.new()
	add_child(phase_ctrl)
	
	var result: Dictionary = {
		test_name = "PhaseController",
		passed = true,
		errors = []
	}
	
	if phase_ctrl.get_current_phase() != SignalBus.GamePhase.LOADING:
		result.passed = false
		result.errors.append("Initial phase should be LOADING")
	
	var switched := phase_ctrl.switch_to(SignalBus.GamePhase.MENU)
	if not switched:
		result.passed = false
		result.errors.append("Should switch to MENU phase")
	
	if phase_ctrl.get_current_phase() != SignalBus.GamePhase.MENU:
		result.passed = false
		result.errors.append("Current phase should be MENU")
	
	if phase_ctrl.get_previous_phase() != SignalBus.GamePhase.LOADING:
		result.passed = false
		result.errors.append("Previous phase should be LOADING")
	
	remove_child(phase_ctrl)
	phase_ctrl.queue_free()
	
	_add_test_result(result)

func _test_game_state() -> void:
	print("\n[Test] GameState")
	
	var result: Dictionary = {
		test_name = "GameState",
		passed = true,
		errors = []
	}
	
	GameState.reset(false)
	
	if GameState.current_level != 1:
		result.passed = false
		result.errors.append("Initial level should be 1")
	
	if GameState.hero.gold != 20:
		result.passed = false
		result.errors.append("Initial gold should be 20")
	
	GameState.modify_gold(10)
	if GameState.hero.gold != 30:
		result.passed = false
		result.errors.append("Gold should be 30 after adding 10")
	
	GameState.modify_gold(-15)
	if GameState.hero.gold != 15:
		result.passed = false
		result.errors.append("Gold should be 15 after subtracting 15")
	
	_add_test_result(result)

func _test_resource_manager() -> void:
	print("\n[Test] ResourceManager")
	
	var result: Dictionary = {
		test_name = "ResourceManager",
		passed = true,
		errors = []
	}
	
	if not ResourceManager.is_initialized:
		ResourceManager.load_all_resources()
	
	var unit_ids := ResourceManager.get_all_unit_ids()
	var skill_ids := ResourceManager.get_all_skill_ids()
	
	if unit_ids.is_empty():
		result.passed = false
		result.errors.append("Should have at least one unit resource")
	
	if skill_ids.is_empty():
		result.passed = false
		result.errors.append("Should have at least one skill resource")
	
	var test_unit := ResourceManager.get_unit(&"hu_footman")
	if not test_unit:
		result.passed = false
		result.errors.append("Should find hu_footman unit")
	else:
		if test_unit.base_hp <= 0:
			result.passed = false
			result.errors.append("Unit hp should be positive")
		if test_unit.base_attack <= 0:
			result.passed = false
			result.errors.append("Unit attack should be positive")
	
	var test_skill := ResourceManager.get_skill(&"skill_shield_bash")
	if not test_skill:
		result.passed = false
		result.errors.append("Should find skill_shield_bash skill")
	
	_add_test_result(result)

func _test_buff_system() -> void:
	print("\n[Test] Buff System")
	
	var result: Dictionary = {
		test_name = "Buff System",
		passed = true,
		errors = []
	}
	
	var buff := Buff.new(&"test_buff", "Test Buff", Buff.BuffType.STUN)
	buff.setup(2.0, &"test_source", { attack_speed = -1.0 })
	
	if buff.id != &"test_buff":
		result.passed = false
		result.errors.append("Buff id should be test_buff")
	
	if buff.duration != 2.0:
		result.passed = false
		result.errors.append("Buff duration should be 2.0")
	
	if not buff.is_active():
		result.passed = false
		result.errors.append("Buff should be active initially")
	
	buff.update(3.0)
	if buff.is_active():
		result.passed = false
		result.errors.append("Buff should be expired after 3 seconds")
	
	var permanent_buff := Buff.new(&"perm_buff", "Permanent", Buff.BuffType.SHIELD)
	permanent_buff.setup(0.0, &"source", {})
	
	if not permanent_buff.is_permanent:
		result.passed = false
		result.errors.append("Buff should be permanent")
	
	permanent_buff.update(100.0)
	if not permanent_buff.is_active():
		result.passed = false
		result.errors.append("Permanent buff should still be active")
	
	_add_test_result(result)

func _test_draw_system() -> void:
	print("\n[Test] DrawSystem")
	
	var result: Dictionary = {
		test_name = "DrawSystem",
		passed = true,
		errors = []
	}
	
	var draw_sys := DrawSystem.new()
	add_child(draw_sys)
	
	if draw_sys.get_draw_cost() != 3:
		result.passed = false
		result.errors.append("Draw cost should be 3")
	
	if draw_sys.get_refresh_cost() != 1:
		result.passed = false
		result.errors.append("Refresh cost should be 1")
	
	GameState.reset(false)
	GameState.hero.gold = 100
	
	if not draw_sys.can_draw():
		result.passed = false
		result.errors.append("Should be able to draw with 100 gold")
	
	var candidates := draw_sys.draw()
	if candidates.size() != 5:
		result.passed = false
		result.errors.append("Should draw 5 candidates, got: " + str(candidates.size()))
	
	if draw_sys.get_reroll_count() != 0:
		result.passed = false
		result.errors.append("Reroll count should be 0 initially")
	
	remove_child(draw_sys)
	draw_sys.queue_free()
	
	_add_test_result(result)

func _test_merge_system() -> void:
	print("\n[Test] MergeSystem")
	
	var result: Dictionary = {
		test_name = "MergeSystem",
		passed = true,
		errors = []
	}
	
	var merge_sys := MergeSystem.new()
	add_child(merge_sys)
	
	GameState.reset(false)
	
	var test_unit1 := {
		id = "test_unit",
		name = "Test Unit",
		star = 1,
		base_hp = 100,
		base_attack = 10
	}
	
	GameState.add_to_bench(test_unit1.duplicate())
	GameState.add_to_bench(test_unit1.duplicate())
	GameState.add_to_bench(test_unit1.duplicate())
	
	if not merge_sys.can_merge("test_unit"):
		result.passed = false
		result.errors.append("Should be able to merge 3 units")
	
	var mergeable := merge_sys.get_mergeable_units()
	if mergeable.is_empty():
		result.passed = false
		result.errors.append("Should have mergeable units")
	
	remove_child(merge_sys)
	merge_sys.queue_free()
	
	_add_test_result(result)

func _test_formation_system() -> void:
	print("\n[Test] FormationSystem")
	
	var result: Dictionary = {
		test_name = "FormationSystem",
		passed = true,
		errors = []
	}
	
	var formation_sys := FormationSystem.new()
	add_child(formation_sys)
	
	GameState.reset(false)
	
	if formation_sys.get_board_count() != 0:
		result.passed = false
		result.errors.append("Board should be empty initially")
	
	if formation_sys.get_bench_count() != 0:
		result.passed = false
		result.errors.append("Bench should be empty initially")
	
	if not formation_sys.can_place_on_board():
		result.passed = false
		result.errors.append("Should be able to place on empty board")
	
	if formation_sys.has_selected_unit():
		result.passed = false
		result.errors.append("Should have no selected unit initially")
	
	remove_child(formation_sys)
	formation_sys.queue_free()
	
	_add_test_result(result)

func _test_tower_system() -> void:
	print("\n[Test] TowerSystem")
	
	var result: Dictionary = {
		test_name = "TowerSystem",
		passed = true,
		errors = []
	}
	
	var tower_sys := TowerSystem.new()
	add_child(tower_sys)
	
	if tower_sys.get_current_level() != 1:
		result.passed = false
		result.errors.append("Initial level should be 1")
	
	var config := tower_sys.get_level_config(1)
	if config.is_empty():
		result.passed = false
		result.errors.append("Should have config for level 1")
	
	if not tower_sys.is_boss_level(5):
		result.passed = false
		result.errors.append("Level 5 should be a boss level")
	
	if tower_sys.is_boss_level(4):
		result.passed = false
		result.errors.append("Level 4 should not be a boss level")
	
	var new_level := tower_sys.advance_level()
	if new_level != 2:
		result.passed = false
		result.errors.append("Should advance to level 2")
	
	remove_child(tower_sys)
	tower_sys.queue_free()
	
	_add_test_result(result)

func _add_test_result(result: Dictionary) -> void:
	test_results.append(result)
	if result.passed:
		test_passed += 1
		print("  [PASS] ", result.test_name)
	else:
		test_failed += 1
		print("  [FAIL] ", result.test_name)
		for err in result.errors:
			print("    - ", err)

func _print_test_summary() -> void:
	print("\n========================================")
	print("    Test Summary")
	print("========================================")
	print("Total Tests: ", test_results.size())
	print("Passed: ", test_passed)
	print("Failed: ", test_failed)
	
	if test_failed == 0:
		print("\n[SUCCESS] All tests passed!")
	else:
		print("\n[WARNING] Some tests failed!")
		for result in test_results:
			if not result.passed:
				print("  - ", result.test_name, ": ", result.errors.size(), " errors")
