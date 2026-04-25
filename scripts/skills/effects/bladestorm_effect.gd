class_name BladestormEffect
extends SkillEffect

var radius: float = 180.0
var damage_per_second: int = 80
var duration: float = 3.0

func _init() -> void:
	skill_id = &"skill_bladestorm"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg := damage_per_second
	var dur := duration
	var r := radius
	
	if skill_resource:
		dmg = skill_resource.skill_value
	
	var hit_count := 0
	
	for unit in ctx.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == ctx.caster:
			continue
		
		if unit.get_team() == ctx.caster.get_team():
			continue
		
		if ctx.caster.position.distance_to(unit.position) > r:
			continue
		
		unit.take_damage(dmg, ctx.caster)
		SignalBus.unit_attacked.emit(ctx.caster, unit, dmg)
		
		hit_count += 1
		print("[BladestormEffect] ", ctx.caster.unit_resource.name, " spins and hits ", unit.unit_resource.name, " for ", dmg, " damage")
	
	return hit_count > 0
