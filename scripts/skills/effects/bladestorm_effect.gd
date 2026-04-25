class_name BladestormEffect
extends SkillEffect

var radius: float = 180.0
var damage_per_second: int = 80
var duration: float = 3.0

func _init() -> void:
	super(&"skill_bladestorm")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_per_second
	var r: float = radius
	
	var base_attack: float = 10.0
	if context.source.has_method("get_base_attack"):
		base_attack = context.source.call("get_base_attack")
	
	if skill_resource:
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			dmg = value
	
	var hit_count: int = 0
	var caster_team: int = -1
	
	if context.source.has_method("get_team"):
		caster_team = context.source.call("get_team")
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.source:
			continue
		
		if unit.has_method("get_team") and caster_team >= 0:
			var target_team: int = unit.call("get_team")
			if target_team == caster_team:
				continue
		
		var dist: float = context.source.position.distance_to(unit.position)
		if dist > r:
			continue
		
		if unit.has_method("take_damage"):
			unit.call("take_damage", int(dmg), context.source)
			hit_count += 1
		
		SignalBus.unit_attacked.emit(context.source, unit, int(dmg))
		
		print("[BladestormEffect] Spins and hits for ", int(dmg), " damage")
	
	return hit_count > 0
