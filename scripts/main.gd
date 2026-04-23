class_name Main
extends Node2D

func _ready() -> void:
	_print_project_info()
	_setup_initial_state()
	_load_and_verify_resources()
	SignalBus.phase_changed.emit(int(SignalBus.GamePhase.LOADING), int(SignalBus.GamePhase.MENU))
	print("[Main] Game initialized successfully")

func _print_project_info() -> void:
	print("========================================")
	print("    魔兽风云 - Godot 4.6.2")
	print("========================================")
	print("Project Structure:")
	print("  - resources/       : 数据资源 (.json, .tres)")
	print("  - scripts/         : GDScript 脚本")
	print("    - autoload/      : 全局单例 (SignalBus, GameState, ResourceManager)")
	print("    - resources/     : Resource 类定义")
	print("    - skills/        : 技能系统 (Registry, Effect, Context)")
	print("    - core/          : 核心模块 (DataImporter)")
	print("========================================")

func _setup_initial_state() -> void:
	GameState.reset()

func _load_and_verify_resources() -> void:
	print("[Main] Loading and verifying resources...")
	
	ResourceManager.resources_loaded.connect(_on_resources_loaded)
	ResourceManager.resource_load_error.connect(_on_resource_load_error)
	
	ResourceManager.load_all_resources()

func _on_resources_loaded() -> void:
	print("[Main] Resources loaded, starting verification...")
	
	var unit_count = ResourceManager.get_all_unit_ids().size()
	var skill_count = ResourceManager.get_all_skill_ids().size()
	
	print("========================================")
	print("Resource Verification Report")
	print("========================================")
	print("Total Units: ", unit_count)
	print("Total Skills: ", skill_count)
	
	_verify_unit_examples()
	_verify_skill_examples()
	_verify_skill_references()
	
	print("========================================")
	print("Verification Complete")
	print("========================================")

func _on_resource_load_error(error_message: String) -> void:
	push_error("[Main] Resource load error: " + error_message)

func _verify_unit_examples() -> void:
	print("\n[Unit Examples]")
	
	var test_units = [
		&"hu_footman",
		&"or_blademaster", 
		&"ud_lich",
		&"ne_storm_crow"
	]
	
	for unit_id in test_units:
		var unit = ResourceManager.get_unit(unit_id)
		if unit:
			print("  OK: ", unit.name, " (", unit_id, ")")
			print("      - Race: ", _race_to_string(unit.race))
			print("      - Job: ", _job_to_string(unit.job))
			print("      - Star: ", unit.star)
			print("      - HP: ", unit.base_hp, ", ATK: ", unit.base_attack)
			print("      - Skills: ", unit.skill_ids)
		else:
			print("  FAIL: Unit not found: ", unit_id)

func _verify_skill_examples() -> void:
	print("\n[Skill Examples]")
	
	var test_skills = [
		&"skill_shield_bash",
		&"skill_critical_strike",
		&"skill_frost_nova",
		&"skill_bladestorm"
	]
	
	for skill_id in test_skills:
		var skill = ResourceManager.get_skill(skill_id)
		if skill:
			print("  OK: ", skill.name, " (", skill_id, ")")
			print("      - Type: ", _skill_type_to_string(skill.skill_type))
			print("      - Description: ", skill.description)
			print("      - Trigger Event: ", _trigger_event_to_string(skill.trigger_event))
			print("      - Trigger Chance: ", skill.trigger_chance)
		else:
			print("  FAIL: Skill not found: ", skill_id)

func _verify_skill_references() -> void:
	print("\n[Skill Reference Verification]")
	
	var result = ResourceManager.verify_skill_references()
	print("  Referenced Skills: ", result["referenced_count"])
	print("  Missing Skills: ", result["missing_count"])
	
	if result["missing_count"] > 0:
		print("  WARNING: Missing Skills: ", result["missing_skills"])
	else:
		print("  OK: All referenced skills are present")

func _race_to_string(race: int) -> String:
	match race:
		SignalBus.UnitRace.HUMAN: return "Human"
		SignalBus.UnitRace.ORC: return "Orc"
		SignalBus.UnitRace.UNDEAD: return "Undead"
		SignalBus.UnitRace.NIGHTELF: return "Night Elf"
		SignalBus.UnitRace.NEUTRAL: return "Neutral"
		_: return "Unknown"

func _job_to_string(job: int) -> String:
	match job:
		SignalBus.UnitJob.FARMER: return "Farmer"
		SignalBus.UnitJob.WARRIOR: return "Warrior"
		SignalBus.UnitJob.TANK: return "Tank"
		SignalBus.UnitJob.RANGED: return "Ranged"
		SignalBus.UnitJob.CASTER: return "Caster"
		SignalBus.UnitJob.SUPPORT: return "Support"
		SignalBus.UnitJob.HUNTER: return "Hunter"
		SignalBus.UnitJob.FLYING: return "Flying"
		_: return "Unknown"

func _skill_type_to_string(skill_type: int) -> String:
	match skill_type:
		SignalBus.SkillType.PASSIVE: return "Passive"
		SignalBus.SkillType.ACTIVE: return "Active"
		SignalBus.SkillType.TRIGGER: return "Trigger"
		_: return "Unknown"

func _trigger_event_to_string(event: int) -> String:
	match event:
		SignalBus.SkillTriggerEvent.ON_ATTACK: return "On Attack"
		SignalBus.SkillTriggerEvent.ON_HIT: return "On Hit"
		SignalBus.SkillTriggerEvent.ON_DEAD: return "On Dead"
		SignalBus.SkillTriggerEvent.ON_HP_BELOW: return "On HP Below"
		SignalBus.SkillTriggerEvent.ON_KILL: return "On Kill"
		_: return "Unknown"
