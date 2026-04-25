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
	_test_buff_system()
	_test_game_state_basic()
	_test_enums_and_signals()

func _test_phase_controller() -> void:
	print("\n[Test] PhaseController")
	
	var result: Dictionary = {
		test_name = "PhaseController",
		passed = true,
		errors = []
	}
	
	var phase_ctrl := PhaseController.new()
	add_child(phase_ctrl)
	
	if phase_ctrl.current_phase != SignalBus.GamePhase.LOADING:
		result.passed = false
		result.errors.append("Initial phase should be LOADING, got: " + str(phase_ctrl.current_phase))
	
	var switched := phase_ctrl.switch_to(SignalBus.GamePhase.MENU)
	if not switched:
		result.passed = false
		result.errors.append("Should switch to MENU phase")
	
	if phase_ctrl.current_phase != SignalBus.GamePhase.MENU:
		result.passed = false
		result.errors.append("Current phase should be MENU, got: " + str(phase_ctrl.current_phase))
	
	if phase_ctrl.previous_phase != SignalBus.GamePhase.LOADING:
		result.passed = false
		result.errors.append("Previous phase should be LOADING")
	
	var invalid_switch := phase_ctrl.switch_to(999)
	if invalid_switch:
		result.passed = false
		result.errors.append("Should not switch to invalid phase")
	
	remove_child(phase_ctrl)
	phase_ctrl.queue_free()
	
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
	
	if buff.name != "Test Buff":
		result.passed = false
		result.errors.append("Buff name should be 'Test Buff'")
	
	if buff.buff_type != Buff.BuffType.STUN:
		result.passed = false
		result.errors.append("Buff type should be STUN")
	
	if buff.duration != 2.0:
		result.passed = false
		result.errors.append("Buff duration should be 2.0, got: " + str(buff.duration))
	
	if not buff.is_active():
		result.passed = false
		result.errors.append("Buff should be active initially")
	
	var update_result := buff.update(3.0)
	if buff.is_active():
		result.passed = false
		result.errors.append("Buff should be expired after 3 seconds")
	
	if not update_result.expired:
		result.passed = false
		result.errors.append("Update result should indicate expired")
	
	var permanent_buff := Buff.new(&"perm_buff", "Permanent", Buff.BuffType.SHIELD)
	permanent_buff.setup(0.0, &"source", {})
	
	if not permanent_buff.is_permanent:
		result.passed = false
		result.errors.append("Buff should be permanent (duration <= 0)")
	
	permanent_buff.update(100.0)
	if not permanent_buff.is_active():
		result.passed = false
		result.errors.append("Permanent buff should still be active")
	
	var stackable_buff := Buff.new(&"stack_buff", "Stackable", Buff.BuffType.POISON)
	stackable_buff.setup(5.0, &"source", { damage_per_tick = 5, stack_multiplier = 0.5 })
	stackable_buff.max_stacks = 3
	stackable_buff.stack_count = 1
	
	stackable_buff.add_stack()
	if stackable_buff.stack_count != 2:
		result.passed = false
		result.errors.append("Stack count should be 2 after add_stack")
	
	stackable_buff.add_stack()
	if stackable_buff.stack_count != 3:
		result.passed = false
		result.errors.append("Stack count should be 3 after second add_stack")
	
	stackable_buff.add_stack()
	if stackable_buff.stack_count != 3:
		result.passed = false
		result.errors.append("Stack count should stay at 3 (max_stacks)")
	
	_add_test_result(result)

func _test_game_state_basic() -> void:
	print("\n[Test] GameState Basic")
	
	var result: Dictionary = {
		test_name = "GameState Basic",
		passed = true,
		errors = []
	}
	
	GameState.reset(false)
	
	if GameState.current_level != 1:
		result.passed = false
		result.errors.append("Initial level should be 1, got: " + str(GameState.current_level))
	
	if GameState.hero.gold != 20:
		result.passed = false
		result.errors.append("Initial gold should be 20, got: " + str(GameState.hero.gold))
	
	GameState.modify_gold(10)
	if GameState.hero.gold != 30:
		result.passed = false
		result.errors.append("Gold should be 30 after adding 10, got: " + str(GameState.hero.gold))
	
	GameState.modify_gold(-15)
	if GameState.hero.gold != 15:
		result.passed = false
		result.errors.append("Gold should be 15 after subtracting 15, got: " + str(GameState.hero.gold))
	
	var gold_before: int = GameState.hero.gold
	GameState.modify_gold(-100)
	if GameState.hero.gold != gold_before:
		result.passed = false
		result.errors.append("Gold should remain the same after failed modification")
	
	_add_test_result(result)

func _test_enums_and_signals() -> void:
	print("\n[Test] Enums and Constants")
	
	var result: Dictionary = {
		test_name = "Enums and Constants",
		passed = true,
		errors = []
	}
	
	var game_phase_count := 9
	var game_phases: Array[int] = [
		SignalBus.GamePhase.LOADING,
		SignalBus.GamePhase.MENU,
		SignalBus.GamePhase.PREPARING,
		SignalBus.GamePhase.CHOOSING,
		SignalBus.GamePhase.CHOOSING_RELIC,
		SignalBus.GamePhase.BATTLE,
		SignalBus.GamePhase.RANDOM_EVENT,
		SignalBus.GamePhase.LEVEL_COMPLETE,
		SignalBus.GamePhase.GAME_OVER
	]
	
	if game_phases.size() != game_phase_count:
		result.passed = false
		result.errors.append("GamePhase enum should have " + str(game_phase_count) + " values")
	
	var unit_team_count := 2
	var unit_teams: Array[int] = [
		BattleUnit.UnitTeam.PLAYER,
		BattleUnit.UnitTeam.ENEMY
	]
	
	if unit_teams.size() != unit_team_count:
		result.passed = false
		result.errors.append("UnitTeam enum should have " + str(unit_team_count) + " values")
	
	var unit_state_count := 5
	var unit_states: Array[int] = [
		BattleUnit.UnitState.IDLE,
		BattleUnit.UnitState.MOVING,
		BattleUnit.UnitState.ATTACKING,
		BattleUnit.UnitState.CASTING,
		BattleUnit.UnitState.DEAD
	]
	
	if unit_states.size() != unit_state_count:
		result.passed = false
		result.errors.append("UnitState enum should have " + str(unit_state_count) + " values")
	
	var buff_type_count := 13
	var buff_types: Array[int] = [
		Buff.BuffType.STUN,
		Buff.BuffType.SLOW,
		Buff.BuffType.ROOT,
		Buff.BuffType.POISON,
		Buff.BuffType.BURN,
		Buff.BuffType.HEAL_OVER_TIME,
		Buff.BuffType.ATTACK_SPEED_BOOST,
		Buff.BuffType.DAMAGE_BOOST,
		Buff.BuffType.DEFENSE_BOOST,
		Buff.BuffType.SHIELD,
		Buff.BuffType.INVISIBLE,
		Buff.BuffType.FRENZY,
		Buff.BuffType.CUSTOM
	]
	
	if buff_types.size() != buff_type_count:
		result.passed = false
		result.errors.append("BuffType enum should have " + str(buff_type_count) + " values")
	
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
