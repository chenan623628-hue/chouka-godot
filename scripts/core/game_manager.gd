extends Node

@onready var phase_controller: PhaseController = $PhaseController
@onready var battle_system: BattleSystem = $BattleSystem
@onready var draw_system: DrawSystem = $DrawSystem
@onready var merge_system: MergeSystem = $MergeSystem
@onready var formation_system: FormationSystem = $FormationSystem
@onready var tower_system: TowerSystem = $TowerSystem
@onready var input_handler: InputHandler = $InputHandler
@onready var skill_effect_initializer: SkillEffectInitializer = null
@onready var scene_manager: SceneManager = null

var is_initialized: bool = false
var is_paused: bool = false
var battle_speed: float = 1.0

signal game_initialized()
signal game_started()
signal game_paused()
signal game_resumed()
signal game_over(victory: bool)

func _ready() -> void:
	print("[GameManager] Initializing...")
	_initialize_subsystems()
	_connect_signals()

func _initialize_subsystems() -> void:
	if not phase_controller:
		var phase_ctrl := PhaseController.new()
		add_child(phase_ctrl)
		phase_controller = phase_ctrl
		print("[GameManager] Created PhaseController")
	
	if not battle_system:
		var battle_sys := BattleSystem.new()
		battle_sys.name = "BattleSystem"
		add_child(battle_sys)
		battle_system = battle_sys
		print("[GameManager] Created BattleSystem")
	
	if not draw_system:
		var draw_sys := DrawSystem.new()
		draw_sys.name = "DrawSystem"
		add_child(draw_sys)
		draw_system = draw_sys
		print("[GameManager] Created DrawSystem")
	
	if not merge_system:
		var merge_sys := MergeSystem.new()
		merge_sys.name = "MergeSystem"
		add_child(merge_sys)
		merge_system = merge_sys
		print("[GameManager] Created MergeSystem")
	
	if not formation_system:
		var formation_sys := FormationSystem.new()
		formation_sys.name = "FormationSystem"
		add_child(formation_sys)
		formation_system = formation_sys
		print("[GameManager] Created FormationSystem")
	
	if not tower_system:
		var tower_sys := TowerSystem.new()
		tower_sys.name = "TowerSystem"
		add_child(tower_sys)
		tower_system = tower_sys
		print("[GameManager] Created TowerSystem")
	
	if not input_handler:
		var input_hdl := InputHandler.new()
		input_hdl.name = "InputHandler"
		add_child(input_hdl)
		input_handler = input_hdl
		print("[GameManager] Created InputHandler")
	
	if not skill_effect_initializer:
		var se_initializer := SkillEffectInitializer.new()
		se_initializer.name = "SkillEffectInitializer"
		add_child(se_initializer)
		skill_effect_initializer = se_initializer
		se_initializer.initialize_all_effects()
		print("[GameManager] Created SkillEffectInitializer and registered skills")
	
	print("[GameManager] All subsystems initialized")

func _connect_signals() -> void:
	SignalBus.phase_changed.connect(_on_phase_changed)
	SignalBus.game_start.connect(_on_game_start)
	SignalBus.game_over.connect(_on_game_over)
	SignalBus.battle_start.connect(_on_battle_start)
	SignalBus.battle_end.connect(_on_battle_end)
	
	if phase_controller:
		phase_controller.phase_enter.connect(_on_phase_enter)
		phase_controller.phase_exit.connect(_on_phase_exit)

func initialize() -> bool:
	if is_initialized:
		print("[GameManager] Already initialized")
		return true
	
	print("[GameManager] Starting initialization...")
	
	GameState.reset(false)
	
	var resource_result = ResourceManager.load_all_resources()
	
	if resource_result == 2:
		push_error("[GameManager] Failed to load resources")
		return false
	
	is_initialized = true
	game_initialized.emit()
	
	print("[GameManager] Initialization complete")
	return true

func start_game() -> void:
	if not is_initialized:
		if not initialize():
			push_error("[GameManager] Cannot start game: initialization failed")
			return
	
	GameState.reset(true)
	
	phase_controller.switch_to(SignalBus.GamePhase.MENU)
	
	game_started.emit()
	print("[GameManager] Game started")

func start_new_run() -> void:
	GameState.reset(true)
	phase_controller.switch_to(SignalBus.GamePhase.PREPARING)
	print("[GameManager] New run started")

func pause_game() -> void:
	if is_paused:
		return
	
	is_paused = true
	get_tree().paused = true
	game_paused.emit()
	print("[GameManager] Game paused")

func resume_game() -> void:
	if not is_paused:
		return
	
	is_paused = false
	get_tree().paused = false
	game_resumed.emit()
	print("[GameManager] Game resumed")

func toggle_pause() -> void:
	if is_paused:
		resume_game()
	else:
		pause_game()

func set_battle_speed(speed: float) -> void:
	battle_speed = clamp(speed, 0.5, 3.0)
	GameState.battle_speed = battle_speed
	print("[GameManager] Battle speed set to: ", battle_speed)

func get_battle_speed() -> float:
	return battle_speed

func enter_preparing_phase() -> void:
	phase_controller.switch_to(SignalBus.GamePhase.PREPARING)

func enter_choosing_phase() -> void:
	phase_controller.switch_to(SignalBus.GamePhase.CHOOSING)

func enter_battle_phase() -> void:
	phase_controller.switch_to(SignalBus.GamePhase.BATTLE)

func enter_relic_choice_phase() -> void:
	phase_controller.switch_to(SignalBus.GamePhase.CHOOSING_RELIC)

func enter_game_over_phase() -> void:
	phase_controller.switch_to(SignalBus.GamePhase.GAME_OVER)

func get_current_phase() -> int:
	if phase_controller:
		return phase_controller.get_current_phase()
	return SignalBus.GamePhase.LOADING

func is_in_battle() -> bool:
	return get_current_phase() == SignalBus.GamePhase.BATTLE

func is_in_preparation() -> bool:
	return get_current_phase() == SignalBus.GamePhase.PREPARING

func _on_phase_changed(from_phase: int, to_phase: int) -> void:
	print("[GameManager] Phase changed: ", _phase_name(from_phase), " -> ", _phase_name(to_phase))
	
	match to_phase:
		SignalBus.GamePhase.MENU:
			_on_enter_menu()
		SignalBus.GamePhase.PREPARING:
			_on_enter_preparing()
		SignalBus.GamePhase.CHOOSING:
			_on_enter_choosing()
		SignalBus.GamePhase.BATTLE:
			_on_enter_battle()
		SignalBus.GamePhase.CHOOSING_RELIC:
			_on_enter_choosing_relic()
		SignalBus.GamePhase.GAME_OVER:
			_on_enter_game_over()

func _on_phase_enter(phase: int) -> void:
	print("[GameManager] Entering phase: ", _phase_name(phase))

func _on_phase_exit(phase: int) -> void:
	print("[GameManager] Exiting phase: ", _phase_name(phase))

func _on_game_start() -> void:
	print("[GameManager] Game start signal received")

func _on_game_over(reached_level: int) -> void:
	print("[GameManager] Game over at level: ", reached_level)
	game_over.emit(false)

func _on_battle_start() -> void:
	print("[GameManager] Battle started")

func _on_battle_end(victory: bool) -> void:
	print("[GameManager] Battle ended, victory: ", victory)
	
	if victory:
		GameState.current_level += 1
		SignalBus.level_complete.emit({ "level": GameState.current_level - 1 })
		
		if GameState.current_level % 5 == 0:
			enter_relic_choice_phase()
		else:
			enter_preparing_phase()
	else:
		GameState.modify_hp(-1)
		
		if GameState.hero.current_hp <= 0:
			enter_game_over_phase()
		else:
			enter_preparing_phase()

func _on_enter_menu() -> void:
	print("[GameManager] Entering menu phase")

func _on_enter_preparing() -> void:
	print("[GameManager] Entering preparation phase")

func _on_enter_choosing() -> void:
	print("[GameManager] Entering choosing phase")

func _on_enter_battle() -> void:
	print("[GameManager] Entering battle phase")

func _on_enter_choosing_relic() -> void:
	print("[GameManager] Entering relic choice phase")

func _on_enter_game_over() -> void:
	print("[GameManager] Entering game over phase")

func _phase_name(phase: int) -> String:
	match phase:
		SignalBus.GamePhase.LOADING: return "LOADING"
		SignalBus.GamePhase.MENU: return "MENU"
		SignalBus.GamePhase.PREPARING: return "PREPARING"
		SignalBus.GamePhase.CHOOSING: return "CHOOSING"
		SignalBus.GamePhase.CHOOSING_RELIC: return "CHOOSING_RELIC"
		SignalBus.GamePhase.BATTLE: return "BATTLE"
		SignalBus.GamePhase.RANDOM_EVENT: return "RANDOM_EVENT"
		SignalBus.GamePhase.LEVEL_COMPLETE: return "LEVEL_COMPLETE"
		SignalBus.GamePhase.GAME_OVER: return "GAME_OVER"
		_: return "UNKNOWN(" + str(phase) + ")"
