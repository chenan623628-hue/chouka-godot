class_name BattleSystem
extends Node

enum BattleState {
    IDLE = 0,
    PREPARING = 1,
    FIGHTING = 2,
    ENDING = 3
}

var battle_state: BattleState = BattleState.IDLE
var battle_time: float = 0.0
var max_battle_time: float = 30.0
var battle_round: int = 0

var player_units: Array[BattleUnit] = []
var enemy_units: Array[BattleUnit] = []
var all_units: Array[BattleUnit] = []

signal battle_started()
signal battle_ended(victory: bool)
signal round_updated(round: int)

func _ready() -> void:
	print("[BattleSystem] Ready")

func start_battle(p_player_units: Array[BattleUnit], p_enemy_units: Array[BattleUnit]) -> void:
	if battle_state != BattleState.IDLE:
		push_warning("[BattleSystem] Battle already in progress")
		return
	
	player_units = p_player_units.duplicate()
	enemy_units = p_enemy_units.duplicate()
	all_units = player_units + enemy_units
	
	battle_state = BattleState.PREPARING
	battle_time = 0.0
	battle_round = 0
	
	_initialize_units()
	
	SignalBus.battle_start.emit()
	battle_started.emit()
	
	print("[BattleSystem] Battle started! Player units: ", player_units.size(), ", Enemy units: ", enemy_units.size())
	
	await _countdown()
	
	battle_state = BattleState.FIGHTING
	set_process(true)

func _initialize_units() -> void:
	for unit in all_units:
		if not is_instance_valid(unit):
			continue
		
		unit.died.connect(_on_unit_died.bind(unit))
		unit.attacked.connect(_on_unit_attacked.bind(unit))

func _countdown() -> void:
	for i in range(3, 0, -1):
		battle_round = i
		round_updated.emit(i)
		SignalBus.battle_round.emit({ round = i, type = "countdown" })
		await get_tree().create_timer(0.8).timeout

func _process(delta: float) -> void:
	if battle_state != BattleState.FIGHTING:
		return
	
	var speed_dt: float = delta * GameState.battle_speed
	battle_time += speed_dt
	
	if battle_time >= max_battle_time:
		_end_battle(false)
		return
	
	_update_units(speed_dt)
	_check_battle_end()

func _update_units(dt: float) -> void:
	for unit in all_units:
		if not is_instance_valid(unit) or unit.is_dead:
			continue
		
		unit.update_buffs(dt)
		
		if unit.attack_cooldown > 0:
			unit.attack_cooldown -= dt
		
		if unit.team == BattleUnit.UnitTeam.PLAYER:
			_update_player_unit(unit, dt)
		else:
			_update_enemy_unit(unit, dt)

func _update_player_unit(unit: PlayerUnit, dt: float) -> void:
	if not is_instance_valid(unit) or unit.is_dead:
		return
	
	if unit.has_buff(&"stun") or unit.has_buff(&"root"):
		return
	
	var alive_enemies := enemy_units.filter(func(u: BattleUnit):
		return is_instance_valid(u) and u.is_alive()
	)
	
	if alive_enemies.is_empty():
		return
	
	if not unit.target or not unit.target.is_alive():
		unit.target = unit.find_target(alive_enemies)
	
	if not unit.target:
		return
	
	if unit.can_attack(unit.target):
		if unit.attack_cooldown <= 0:
			_perform_attack(unit, unit.target)
	else:
		unit.move_towards_target(dt)

func _update_enemy_unit(unit: EnemyUnit, dt: float) -> void:
	if not is_instance_valid(unit) or unit.is_dead:
		return
	
	if unit.has_buff(&"stun") or unit.has_buff(&"root"):
		return
	
	var alive_players := player_units.filter(func(u: BattleUnit):
		return is_instance_valid(u) and u.is_alive()
	)
	
	if alive_players.is_empty():
		return
	
	if not unit.target or not unit.target.is_alive():
		unit.target = unit.find_target(alive_players)
	
	if not unit.target:
		return
	
	if unit.can_attack(unit.target):
		if unit.attack_cooldown <= 0:
			_perform_attack(unit, unit.target)
	else:
		unit.move_towards_target(dt)

func _perform_attack(attacker: BattleUnit, target: BattleUnit) -> void:
	if not is_instance_valid(attacker) or not is_instance_valid(target):
		return
	
	var stats := attacker.get_effective_stats()
	attacker.attack_cooldown = 1.0 / stats.attack_speed
	attacker.set_state(BattleUnit.UnitState.ATTACKING)
	
	var attack_result := attacker.attack(target)
	
	attacker.trigger_skills(SignalBus.SkillTriggerEvent.ON_ATTACK, target)
	
	if target.is_dead:
		attacker.trigger_skills(SignalBus.SkillTriggerEvent.ON_KILL, target)
	
	if attacker.get_hp_percent() < 0.5:
		attacker.trigger_skills(SignalBus.SkillTriggerEvent.ON_HP_BELOW, attacker)

func _on_unit_died(killer: BattleUnit, dead_unit: BattleUnit) -> void:
	print("[BattleSystem] Unit died: ", dead_unit.unit_resource.name if dead_unit.unit_resource else "Unknown")
	
	dead_unit.trigger_skills(SignalBus.SkillTriggerEvent.ON_DEAD, killer)
	
	SignalBus.unit_died.emit(dead_unit, killer)

func _on_unit_attacked(target: BattleUnit, damage: int, is_crit: bool, attacker: BattleUnit) -> void:
	SignalBus.unit_attacked.emit(attacker, target, damage)

func _check_battle_end() -> void:
	var player_alive := player_units.filter(func(u: BattleUnit):
		return is_instance_valid(u) and u.is_alive()
	).size()
	
	var enemy_alive := enemy_units.filter(func(u: BattleUnit):
		return is_instance_valid(u) and u.is_alive()
	).size()
	
	if player_alive == 0:
		_end_battle(false)
	elif enemy_alive == 0:
		_end_battle(true)

func _end_battle(victory: bool) -> void:
	if battle_state == BattleState.ENDING:
		return
	
	battle_state = BattleState.ENDING
	set_process(false)
	
	print("[BattleSystem] Battle ended. Victory: ", victory)
	
	_settle_battle(victory)
	
	await get_tree().create_timer(1.5).timeout
	
	battle_state = BattleState.IDLE
	battle_ended.emit(victory)
	SignalBus.battle_end.emit(victory)

func _settle_battle(victory: bool) -> void:
	if victory:
		var gold_reward := _calculate_gold_reward()
		GameState.modify_gold(gold_reward)
		
		var exp_reward := _calculate_exp_reward()
		GameState.hero.exp += exp_reward
		
		_check_level_up()
		
		SignalBus.level_complete.emit({
			level = GameState.current_level,
			gold = gold_reward,
			exp = exp_reward
		})
		
		GameState.current_level += 1
	else:
		GameState.modify_hp(-1)
		
		SignalBus.level_failed.emit({
			level = GameState.current_level
		})

func _calculate_gold_reward() -> int:
	var base_gold := 5 + GameState.current_level * 2
	var bonus := randi() % 5
	return base_gold + bonus

func _calculate_exp_reward() -> int:
	return 10 + GameState.current_level * 5

func _check_level_up() -> void:
	var exp_needed: int = GameState.hero.level * 100
	if GameState.hero.exp >= exp_needed:
		GameState.hero.exp -= exp_needed
		GameState.hero.level += 1
		GameState.hero.max_hp += 2
		GameState.hero.current_hp = GameState.hero.max_hp
		
		SignalBus.level_up.emit(GameState.hero.level, GameState.hero.level - 1)

func get_battle_state() -> BattleState:
	return battle_state

func get_battle_time() -> float:
	return battle_time

func get_remaining_time() -> float:
	return max(0.0, max_battle_time - battle_time)

func is_battle_active() -> bool:
	return battle_state == BattleState.FIGHTING

func stop_battle() -> void:
	if battle_state == BattleState.FIGHTING:
		_end_battle(false)
