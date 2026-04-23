class_name ResourceManager
extends Node

enum LoadResult {
	SUCCESS = 0,
	PARTIAL = 1,
	FAILED = 2
}

var units: Dictionary = {}
var skills: Dictionary = {}
var is_initialized: bool = false
var load_result: int = LoadResult.FAILED
var load_errors: Array[String] = []

var _expected_unit_count: int = 0
var _expected_skill_count: int = 0
var _loaded_unit_count: int = 0
var _loaded_skill_count: int = 0

signal resources_loaded()
signal resources_partially_loaded(failed_count: int, errors: Array[String])
signal resources_failed(errors: Array[String])
signal resource_load_error(error_message: String)

func _ready() -> void:
	print("[ResourceManager] Ready to load resources")

func load_all_resources() -> int:
	if is_initialized:
		print("[ResourceManager] Resources already loaded, result: ", _load_result_to_string(load_result))
		return load_result
	
	print("[ResourceManager] Loading all resources...")
	
	load_errors.clear()
	_loaded_unit_count = 0
	_loaded_skill_count = 0
	
	var unit_result = _load_units()
	var skill_result = _load_skills()
	
	_calculate_final_result(unit_result, skill_result)
	
	_emit_appropriate_signals()
	
	_print_load_summary()
	
	return load_result

func _load_units() -> LoadResult:
	var unit_paths = [
		"res://resources/units/hu_peasant.tres",
		"res://resources/units/hu_footman.tres",
		"res://resources/units/hu_gryphon.tres",
		"res://resources/units/hu_knight.tres",
		"res://resources/units/hu_paladin.tres",
		"res://resources/units/or_peon.tres",
		"res://resources/units/or_raider.tres",
		"res://resources/units/or_tauren.tres",
		"res://resources/units/or_kodo.tres",
		"res://resources/units/or_blademaster.tres",
		"res://resources/units/ud_acolyte.tres",
		"res://resources/units/ud_ghoul.tres",
		"res://resources/units/ud_meatwagon.tres",
		"res://resources/units/ud_frost_drake.tres",
		"res://resources/units/ud_lich.tres",
		"res://resources/units/ne_wisp.tres",
		"res://resources/units/ne_archer.tres",
		"res://resources/units/ne_druid.tres",
		"res://resources/units/ne_bear.tres",
		"res://resources/units/ne_storm_crow.tres"
	]
	
	_expected_unit_count = unit_paths.size()
	var failed_count = 0
	
	for path in unit_paths:
		var resource = load(path)
		if resource is UnitResource:
			units[resource.id] = resource
			_loaded_unit_count += 1
			print("[ResourceManager] Loaded unit: ", resource.name, " (", resource.id, ")")
		else:
			var error_msg = "Failed to load unit resource: " + path
			push_warning("[ResourceManager] " + error_msg)
			load_errors.append(error_msg)
			resource_load_error.emit(error_msg)
			failed_count += 1
	
	if failed_count == 0:
		return LoadResult.SUCCESS
	elif failed_count < _expected_unit_count:
		return LoadResult.PARTIAL
	else:
		return LoadResult.FAILED

func _load_skills() -> LoadResult:
	var skill_paths = [
		"res://resources/skills/skill_shield_bash.tres",
		"res://resources/skills/skill_cyclone.tres",
		"res://resources/skills/skill_charge.tres",
		"res://resources/skills/skill_holy_strike.tres",
		"res://resources/skills/skill_ensnare.tres",
		"res://resources/skills/skill_warstomp.tres",
		"res://resources/skills/skill_endurance.tres",
		"res://resources/skills/skill_devour.tres",
		"res://resources/skills/skill_tribute.tres",
		"res://resources/skills/skill_frenzy.tres",
		"res://resources/skills/skill_rot.tres",
		"res://resources/skills/skill_unholy_explosion.tres",
		"res://resources/skills/skill_frost_breath.tres",
		"res://resources/skills/skill_frost_armor.tres",
		"res://resources/skills/skill_poison_arrow.tres",
		"res://resources/skills/skill_entangle.tres",
		"res://resources/skills/skill_roots.tres",
		"res://resources/skills/skill_bash.tres",
		"res://resources/skills/skill_frenzied.tres",
		"res://resources/skills/skill_boss_regen.tres",
		"res://resources/skills/skill_boss_smash.tres",
		"res://resources/skills/skill_boss_fire.tres",
		"res://resources/skills/skill_boss_frost.tres",
		"res://resources/skills/skill_critical_strike.tres",
		"res://resources/skills/skill_wind_walk.tres",
		"res://resources/skills/skill_bladestorm.tres",
		"res://resources/skills/skill_frost_nova.tres",
		"res://resources/skills/skill_chain_frost.tres",
		"res://resources/skills/skill_death_coil.tres",
		"res://resources/skills/skill_storm_bolt.tres",
		"res://resources/skills/skill_transformation.tres",
		"res://resources/skills/skill_divine_shield.tres",
		"res://resources/skills/skill_resurrection.tres"
	]
	
	_expected_skill_count = skill_paths.size()
	var failed_count = 0
	
	for path in skill_paths:
		var resource = load(path)
		if resource is SkillResource:
			skills[resource.id] = resource
			_loaded_skill_count += 1
			print("[ResourceManager] Loaded skill: ", resource.name, " (", resource.id, ")")
		else:
			var error_msg = "Failed to load skill resource: " + path
			push_warning("[ResourceManager] " + error_msg)
			load_errors.append(error_msg)
			resource_load_error.emit(error_msg)
			failed_count += 1
	
	if failed_count == 0:
		return LoadResult.SUCCESS
	elif failed_count < _expected_skill_count:
		return LoadResult.PARTIAL
	else:
		return LoadResult.FAILED

func _calculate_final_result(unit_result: int, skill_result: int) -> void:
	if unit_result == LoadResult.SUCCESS and skill_result == LoadResult.SUCCESS:
		load_result = LoadResult.SUCCESS
		is_initialized = true
	elif unit_result == LoadResult.FAILED and skill_result == LoadResult.FAILED:
		load_result = LoadResult.FAILED
		is_initialized = false
	else:
		load_result = LoadResult.PARTIAL
		is_initialized = (_loaded_unit_count > 0) or (_loaded_skill_count > 0)

func _emit_appropriate_signals() -> void:
	match load_result:
		LoadResult.SUCCESS:
			resources_loaded.emit()
		LoadResult.PARTIAL:
			resources_partially_loaded.emit(load_errors.size(), load_errors)
		LoadResult.FAILED:
			resources_failed.emit(load_errors)

func _print_load_summary() -> void:
	print("========================================")
	print("[ResourceManager] Load Summary")
	print("========================================")
	print("Result: ", _load_result_to_string(load_result))
	print("Units: ", _loaded_unit_count, "/", _expected_unit_count)
	print("Skills: ", _loaded_skill_count, "/", _expected_skill_count)
	print("Errors: ", load_errors.size())
	
	if load_errors.size() > 0:
		print("\nLoad Errors:")
		for error in load_errors:
			print("  - ", error)
	
	if load_result == LoadResult.SUCCESS:
		print("\n[ResourceManager] All resources loaded successfully!")
	elif load_result == LoadResult.PARTIAL:
		push_warning("[ResourceManager] WARNING: Partial load - some resources failed to load")
	else:
		push_error("[ResourceManager] ERROR: Failed to load any resources!")

func get_load_status() -> Dictionary:
	return {
		"result": load_result,
		"result_string": _load_result_to_string(load_result),
		"is_initialized": is_initialized,
		"units_loaded": _loaded_unit_count,
		"units_expected": _expected_unit_count,
		"skills_loaded": _loaded_skill_count,
		"skills_expected": _expected_skill_count,
		"error_count": load_errors.size(),
		"errors": load_errors.duplicate()
	}

func get_unit(unit_id: StringName) -> UnitResource:
	if not is_initialized:
		push_warning("[ResourceManager] get_unit() called before resources initialized")
		return null
	return units.get(unit_id, null)

func get_skill(skill_id: StringName) -> SkillResource:
	if not is_initialized:
		push_warning("[ResourceManager] get_skill() called before resources initialized")
		return null
	return skills.get(skill_id, null)

func has_unit(unit_id: StringName) -> bool:
	return units.has(unit_id)

func has_skill(skill_id: StringName) -> bool:
	return skills.has(skill_id)

func get_all_unit_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in units:
		ids.append(id)
	return ids

func get_all_skill_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in skills:
		ids.append(id)
	return ids

func get_units_by_race(race: int) -> Array[UnitResource]:
	var result: Array[UnitResource] = []
	for unit in units.values():
		if unit.race == race:
			result.append(unit)
	return result

func get_units_by_job(job: int) -> Array[UnitResource]:
	var result: Array[UnitResource] = []
	for unit in units.values():
		if unit.job == job:
			result.append(unit)
	return result

func get_units_by_star(star: int) -> Array[UnitResource]:
	var result: Array[UnitResource] = []
	for unit in units.values():
		if unit.star == star:
			result.append(unit)
	return result

func verify_skill_references() -> Dictionary:
	var missing_skills: Array[String] = []
	var referenced_skills: Array[String] = []
	
	for unit in units.values():
		for skill_id in unit.skill_ids:
			var skill_id_str = String(skill_id)
			referenced_skills.append(skill_id_str)
			if not skills.has(skill_id):
				missing_skills.append(skill_id_str)
	
	var result = {
		"referenced_count": referenced_skills.size(),
		"missing_count": missing_skills.size(),
		"missing_skills": missing_skills,
		"referenced_skills": referenced_skills
	}
	
	return result

func reset() -> void:
	units.clear()
	skills.clear()
	is_initialized = false
	load_result = LoadResult.FAILED
	load_errors.clear()
	_expected_unit_count = 0
	_expected_skill_count = 0
	_loaded_unit_count = 0
	_loaded_skill_count = 0
	print("[ResourceManager] Reset completed")

func _load_result_to_string(result: int) -> String:
	match result:
		LoadResult.SUCCESS: return "SUCCESS"
		LoadResult.PARTIAL: return "PARTIAL"
		LoadResult.FAILED: return "FAILED"
		_: return "UNKNOWN(" + str(result) + ")"
