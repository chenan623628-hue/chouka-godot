class_name AoeDamageEffect
extends SkillEffect

var radius: float = 150.0
var damage_multiplier: float = 1.0
var apply_to_allies: bool = false
var include_self: bool = true

func _init() -> void:
	super(&"aoe_damage")

func execute(context: SkillContext) -> bool:
	if not context.caster or not context.all_units:
		return false
	
	var base_damage: float = context.caster.base_attack
	var skill_resource := ResourceManager.get_skill(skill_id)
	if skill_resource:
		base_damage = skill_resource.get_effect_value(context.level)
		if base_damage <= 0:
			base_damage = context.caster.base_attack
	
	var hit_count: int = 0
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.caster and not include_self:
			continue
		
		if unit.has_method("get_team") and context.caster.has_method("get_team"):
			var source_team = context.caster.call("get_team")
			var target_team = unit.call("get_team")
			if source_team == target_team:
				if not apply_to_allies:
					continue
			else:
				if apply_to_allies:
					continue
		
		var dist: float = context.caster.position.distance_to(unit.position)
		if dist > radius:
			continue
		
		var damage := int(base_damage * damage_multiplier)
		if unit.has_method("take_damage"):
			unit.call("take_damage", damage, context.caster)
			hit_count += 1
		
		SignalBus.unit_attacked.emit(context.caster, unit, damage)
		
		if context.caster.unit_resource:
			print("[AoeDamageEffect] ", context.caster.unit_resource.name, " deals ", damage, " AOE damage")
	
	return hit_count > 0
