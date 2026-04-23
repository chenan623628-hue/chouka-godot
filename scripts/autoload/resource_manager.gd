class_name ResourceManager
extends Node

var units: Dictionary = {}
var skills: Dictionary = {}
var is_initialized: bool = false

signal resources_loaded()
signal resource_load_error(error_message: String)

func _ready() -> void:
	print("[ResourceManager] Ready to load resources")

func load_all_resources() -> void:
	if is_initialized:
		print("[ResourceManager] Resources already loaded")
		return
	
	print("[ResourceManager] Loading all resources...")
	
	_load_units()
	_load_skills()
	
	is_initialized = true
	resources_loaded.emit()
	print("[ResourceManager] All resources loaded successfully")

func _load_units() -> void:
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
	
	var loaded_count = 0
	for path in unit_paths:
		var resource = load(path)
		if resource is UnitResource:
			units[resource.id] = resource
			loaded_count += 1
			print("[ResourceManager] Loaded unit: ", resource.name, " (", resource.id, ")")
		else:
			var error_msg = "[ResourceManager] Failed to load unit resource: " + path
			push_warning(error_msg)
			resource_load_error.emit(error_msg)
	
	print("[ResourceManager] Loaded ", loaded_count, " units")

func _load_skills() -> void:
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
	
	var loaded_count = 0
	for path in skill_paths:
		var resource = load(path)
		if resource is SkillResource:
			skills[resource.id] = resource
			loaded_count += 1
			print("[ResourceManager] Loaded skill: ", resource.name, " (", resource.id, ")")
		else:
			var error_msg = "[ResourceManager] Failed to load skill resource: " + path
			push_warning(error_msg)
			resource_load_error.emit(error_msg)
	
	print("[ResourceManager] Loaded ", loaded_count, " skills")

func get_unit(unit_id: StringName) -> UnitResource:
	return units.get(unit_id, null)

func get_skill(skill_id: StringName) -> SkillResource:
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
