class_name TowerSystem
extends Node

var current_level: int = 1
var max_level: int = 100

var level_configs: Dictionary = {}

signal level_changed(new_level: int, old_level: int)
signal level_completed(level_data: Dictionary)
signal level_failed(level_data: Dictionary)
signal tower_completed()

func _ready() -> void:
	print("[TowerSystem] Ready")
	_initialize_level_configs()

func _initialize_level_configs() -> void:
	for level in range(1, max_level + 1):
		level_configs[level] = _generate_level_config(level)
	
	print("[TowerSystem] Initialized ", level_configs.size(), " levels")

func _generate_level_config(level: int) -> Dictionary:
	var is_boss_level := level % 5 == 0
	var difficulty_multiplier := 1.0 + (level - 1) * 0.15
	
	var enemy_count: int
	if is_boss_level:
		enemy_count = 1
	else:
		enemy_count = min(8, 2 + (level / 3))
	
	return {
		level = level,
		is_boss = is_boss_level,
		difficulty = difficulty_multiplier,
		enemy_count = enemy_count,
		rewards = {
			gold = {
				min = 5 + level,
				max = 10 + level * 2
			},
			exp = 10 + level * 5
		},
		enemy_types = _get_enemy_types_for_level(level, is_boss_level)
	}

func _get_enemy_types_for_level(level: int, is_boss: bool) -> Array[String]:
	var enemies: Array[String] = []
	
	if is_boss:
		if level <= 10:
			enemies = ["boss_melee"]
		elif level <= 20:
			enemies = ["boss_caster"]
		else:
			enemies = ["boss_ultimate"]
	else:
		var all_enemies = [
			"hu_footman", "hu_knight",
			"or_raider", "or_tauren",
			"ne_archer", "ne_bear",
			"ud_ghoul", "ud_meatwagon"
		]
		
		var count := min(3, 1 + (level / 5))
		for i in range(count):
			var idx := randi() % all_enemies.size()
			enemies.append(all_enemies[idx])
	
	return enemies

func get_current_level() -> int:
	return current_level

func get_level_config(level: int = -1) -> Dictionary:
	var target_level := level if level > 0 else current_level
	return level_configs.get(target_level, {})

func can_advance() -> bool:
	return current_level < max_level

func advance_level() -> int:
	if not can_advance():
		return current_level
	
	var old_level := current_level
	current_level += 1
	
	level_changed.emit(current_level, old_level)
	GameState.current_level = current_level
	
	print("[TowerSystem] Advanced to level ", current_level)
	return current_level

func reset_to_level(level: int) -> void:
	if level < 1 or level > max_level:
		return
	
	var old_level := current_level
	current_level = level
	GameState.current_level = current_level
	
	level_changed.emit(current_level, old_level)
	print("[TowerSystem] Reset to level ", current_level)

func on_battle_victory() -> void:
	var config := get_level_config()
	
	level_completed.emit(config)
	
	if current_level >= max_level:
		tower_completed.emit()
		print("[TowerSystem] Tower completed!")

func on_battle_defeat() -> void:
	var config := get_level_config()
	level_failed.emit(config)
	
	print("[TowerSystem] Defeated at level ", current_level)

func get_enemies_for_battle() -> Array[Dictionary]:
	var config: Dictionary = get_level_config()
	var enemies: Array[Dictionary] = []
	
	var enemy_types: Array[String] = config.get("enemy_types", ["hu_footman"])
	var difficulty: float = config.get("difficulty", 1.0)
	
	for enemy_type in enemy_types:
		var unit_resource := ResourceManager.get_unit(StringName(enemy_type))
		
		if unit_resource:
			var star_level := 1
			if config.get("is_boss", false):
				star_level = 3
			
			var enemy_data := {
				id = enemy_type,
				name = unit_resource.name,
				race = unit_resource.race,
				star = star_level,
				job = unit_resource.job,
				base_hp = int(unit_resource.base_hp * difficulty),
				base_attack = int(unit_resource.base_attack * difficulty),
				base_defense = int(unit_resource.base_defense * difficulty),
				base_attack_speed = unit_resource.base_attack_speed,
				base_move_speed = unit_resource.base_move_speed,
				attack_range = unit_resource.attack_range,
				skill_ids = unit_resource.skill_ids.duplicate(),
				is_boss = config.get("is_boss", false)
			}
			enemies.append(enemy_data)
	
	return enemies

func get_progress_percent() -> float:
	return float(current_level) / float(max_level)

func is_boss_level(level: int = -1) -> bool:
	var target_level := level if level > 0 else current_level
	var config := get_level_config(target_level)
	return config.get("is_boss", false)

func get_rewards_for_level(level: int = -1) -> Dictionary:
	var config := get_level_config(level)
	return config.get("rewards", { gold = { min = 5, max = 10 }, exp = 10 })
