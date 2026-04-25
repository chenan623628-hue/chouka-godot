class_name PhaseController
extends Node

var current_phase: int = SignalBus.GamePhase.LOADING
var previous_phase: int = SignalBus.GamePhase.LOADING

signal phase_enter(phase: int)
signal phase_exit(phase: int)
signal phase_transition_complete(from_phase: int, to_phase: int)

func _ready() -> void:
	print("[PhaseController] Ready, initial phase: ", _phase_to_string(current_phase))
	_enter_phase(current_phase)

func switch_to(new_phase: int) -> bool:
	if not _is_valid_phase(new_phase):
		push_error("[PhaseController] Invalid phase: " + str(new_phase))
		return false
	
	if new_phase == current_phase:
		print("[PhaseController] Already in phase: ", _phase_to_string(new_phase))
		return true
	
	var old_phase = current_phase
	previous_phase = old_phase
	
	_exit_phase(old_phase)
	
	current_phase = new_phase
	
	_enter_phase(new_phase)
	
	SignalBus.phase_changed.emit(old_phase, new_phase)
	phase_transition_complete.emit(old_phase, new_phase)
	
	print("[PhaseController] Switched: ", _phase_to_string(old_phase), " -> ", _phase_to_string(new_phase))
	return true

func switch_to_previous() -> bool:
	return switch_to(previous_phase)

func is_in_phase(phase: int) -> bool:
	return current_phase == phase

func get_current_phase() -> int:
	return current_phase

func get_previous_phase() -> int:
	return previous_phase

func _is_valid_phase(phase: int) -> bool:
	match phase:
		SignalBus.GamePhase.LOADING:
			return true
		SignalBus.GamePhase.MENU:
			return true
		SignalBus.GamePhase.PREPARING:
			return true
		SignalBus.GamePhase.CHOOSING:
			return true
		SignalBus.GamePhase.CHOOSING_RELIC:
			return true
		SignalBus.GamePhase.BATTLE:
			return true
		SignalBus.GamePhase.RANDOM_EVENT:
			return true
		SignalBus.GamePhase.LEVEL_COMPLETE:
			return true
		SignalBus.GamePhase.GAME_OVER:
			return true
		_:
			return false

func _enter_phase(phase: int) -> void:
	phase_enter.emit(phase)
	print("[PhaseController] Entering phase: ", _phase_to_string(phase))

func _exit_phase(phase: int) -> void:
	phase_exit.emit(phase)
	print("[PhaseController] Exiting phase: ", _phase_to_string(phase))

func _phase_to_string(phase: int) -> String:
	match phase:
		SignalBus.GamePhase.LOADING:
			return "LOADING"
		SignalBus.GamePhase.MENU:
			return "MENU"
		SignalBus.GamePhase.PREPARING:
			return "PREPARING"
		SignalBus.GamePhase.CHOOSING:
			return "CHOOSING"
		SignalBus.GamePhase.CHOOSING_RELIC:
			return "CHOOSING_RELIC"
		SignalBus.GamePhase.BATTLE:
			return "BATTLE"
		SignalBus.GamePhase.RANDOM_EVENT:
			return "RANDOM_EVENT"
		SignalBus.GamePhase.LEVEL_COMPLETE:
			return "LEVEL_COMPLETE"
		SignalBus.GamePhase.GAME_OVER:
			return "GAME_OVER"
		_:
			return "UNKNOWN(" + str(phase) + ")"
