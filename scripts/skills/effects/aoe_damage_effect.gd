class_name AoeDamageEffect
extends SkillEffect

var radius: float = 150.0
var damage_multiplier: float = 1.0
var apply_to_allies: bool = false
var include_self: bool = true

func _init() -> void:
	super(&"aoe_damage")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.all_units:
		return false
	
	var base_damage: float = 10.0
	if context.source.has_method("get_base_attack"):
		base_damage = context.source.call("get_base_attack")
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if skill_resource:
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			base_damage = value
	
	var hit_count: int = 0
	var caster_team: int = -1
	
	if context.source.has_method("get_team"):
		caster_team = context.source.call("get_team")
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.source and not include_self:
			continue
		
		if unit.has_method("get_team") and caster_team >= 0:
			var target_team: int = unit.call("get_team")
			if target_team == caster_team:
				if not apply_to_allies:
					continue
			else:
				if apply_to_allies:
					continue
		
		var dist: float = context.source.position.distance_to(unit.position)
		if dist > radius:
			continue
		
		var damage := int(base_damage * damage_multiplier)
		if unit.has_method("take_damage"):
			unit.call("take_damage", damage, context.source)
			hit_count += 1
		
		SignalBus.unit_attacked.emit(context.source, unit, damage)
		
		if context.source.has_method("get_unit_resource"):
			var res := context.source.call("get_unit_resource")
			if res:
				print("[AoeDamageEffect] deals ", damage, " AOE damage")
	
	return hit_count > 0
