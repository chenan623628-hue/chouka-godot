class_name AoeDamageEffect
extends SkillEffect

var radius: float = 150.0
var damage_multiplier: float = 1.0
var apply_to_allies: bool = false
var include_self: bool = true

func _init() -> void:
	skill_id = &"aoe_damage"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.all_units:
		return false
	
	var base_damage := ctx.caster.base_attack
	var skill_resource := ResourceManager.get_skill(skill_id)
	if skill_resource:
		base_damage = skill_resource.skill_value
	
	var targets: Array[BattleUnit] = []
	
	for unit in ctx.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == ctx.caster and not include_self:
			continue
		
		if ctx.caster.position.distance_to(unit.position) > radius:
			continue
		
		if unit.get_team() == ctx.caster.get_team():
			if apply_to_allies:
				targets.append(unit)
		else:
			if not apply_to_allies:
				targets.append(unit)
	
	for target in targets:
		var damage := int(base_damage * damage_multiplier)
		target.take_damage(damage, ctx.caster)
		SignalBus.unit_attacked.emit(ctx.caster, target, damage)
		print("[AoeDamageEffect] ", ctx.caster.unit_resource.name, " deals ", damage, " AOE damage to ", target.unit_resource.name)
	
	return targets.size() > 0
