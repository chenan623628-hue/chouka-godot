class_name DataImporter
extends Node

static func import_units_from_json(json_path: String) -> Array[UnitResource]:
	var file = FileAccess.open(json_path, FileAccess.READ)
	if not file:
		push_error("[DataImporter] Cannot open file: " + json_path)
		return []
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	if parse_result != OK:
		push_error("[DataImporter] JSON parse error: " + json.get_error_message())
		return []
	
	var data = json.get_data()
	var units: Array[UnitResource] = []
	
	if not data.has("units"):
		push_error("[DataImporter] No 'units' key in JSON")
		return []
	
	var units_by_race = data["units"]
	for race_name in units_by_race:
		var race_units = units_by_race[race_name]
		for unit_data in race_units:
			var unit = UnitResource.new()
			unit.id = StringName(unit_data.get("id", ""))
			unit.name = unit_data.get("name", "")
			unit.race = _race_string_to_enum(race_name)
			unit.star = int(unit_data.get("star", 1))
			unit.job = _job_string_to_enum(unit_data.get("job", "warrior"))
			
			var base_stats = unit_data.get("baseStats", {})
			unit.base_hp = int(base_stats.get("hp", 100))
			unit.base_attack = int(base_stats.get("attack", 10))
			unit.base_defense = int(base_stats.get("defense", 0))
			unit.base_attack_speed = float(base_stats.get("attackSpeed", 1.0))
			unit.base_move_speed = float(base_stats.get("moveSpeed", 1.0))
			unit.attack_range = int(base_stats.get("range", 1))
			unit.crit_chance = float(base_stats.get("crit", 0.05))
			unit.crit_damage = float(base_stats.get("critDamage", 1.5))
			
			var skill_ids_data = unit_data.get("skills", [])
			var skill_ids: Array[StringName] = []
			for sid in skill_ids_data:
				skill_ids.append(StringName(sid))
			unit.skill_ids = skill_ids
			
			unit.skill_unlock = unit_data.get("skillUnlock", {})
			
			units.append(unit)
			print("[DataImporter] Loaded unit: ", unit.name, " (", unit.id, ")")
	
	print("[DataImporter] Total units loaded: ", units.size())
	return units

static func _race_string_to_enum(race: String) -> int:
	match race.to_lower():
		"human": return SignalBus.UnitRace.HUMAN
		"orc": return SignalBus.UnitRace.ORC
		"undead": return SignalBus.UnitRace.UNDEAD
		"nightelf": return SignalBus.UnitRace.NIGHTELF
		"neutral": return SignalBus.UnitRace.NEUTRAL
		_:
			push_warning("[DataImporter] Unknown race: '" + race + "', falling back to HUMAN")
			return SignalBus.UnitRace.HUMAN

static func _job_string_to_enum(job: String) -> int:
	match job.to_lower():
		"farmer": return SignalBus.UnitJob.FARMER
		"warrior": return SignalBus.UnitJob.WARRIOR
		"tank": return SignalBus.UnitJob.TANK
		"ranged": return SignalBus.UnitJob.RANGED
		"caster": return SignalBus.UnitJob.CASTER
		"support": return SignalBus.UnitJob.SUPPORT
		"hunter": return SignalBus.UnitJob.HUNTER
		"flying": return SignalBus.UnitJob.FLYING
		_:
			push_warning("[DataImporter] Unknown job: '" + job + "', falling back to WARRIOR")
			return SignalBus.UnitJob.WARRIOR
