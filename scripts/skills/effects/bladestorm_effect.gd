class_name BladestormEffect
extends SkillEffect

var radius: float = 180.0
var damage_per_second: int = 80
var duration: float = 3.0

func _init() -> void:
	super(&"skill_bladestorm")

func execute(context: SkillContext) -> bool:
	if not context.caster or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_per_second
	var r: float = radius
	
	if skill_resource:
		dmg = skill_resource.get_effect_value(context.level)
		if dmg <= 0:
			dmg = damage_per_second
	
	var hit_count := 0
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.caster:
			continue
		
		if not (unit is BattleUnit):
			continue
		
		var target_unit: BattleUnit = unit as BattleUnit
		if target_unit.get_team() == context.caster.get_team():
			continue
		
		if context.caster.position.distance_to(unit.position) > r:
			continue
		
		target_unit.take_damage(int(dmg), context.caster)
		SignalBus.unit_attacked.emit(context.caster, target_unit, int(dmg))
		
		hit_count += 1
		if context.caster.unit_resource and target_unit.unit_resource:
			print("[BladestormEffect] ", context.caster.unit_resource.name, " spins and hits ", target_unit.unit_resource.name, " for ", int(dmg), " damage")
	
	return hit_count > 0
