class_name ResurrectionEffect
extends SkillEffect

var hp_percent: float = 0.5
var range: float = 300.0

func _init() -> void:
	super(&"skill_resurrection")

func execute(context: SkillContext) -> bool:
	if not context.caster or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var hp_pct: float = hp_percent
	
	if skill_resource:
		var value = skill_resource.get_effect_value(context.level)
		if value > 0:
			hp_pct = value / 100.0
	
	var resurrected: Array[BattleUnit] = []
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if not (unit is BattleUnit):
			continue
		
		var target_unit: BattleUnit = unit as BattleUnit
		
		if target_unit.get_team() != context.caster.get_team():
			continue
		
		if target_unit == context.caster:
			continue
		
		if context.caster.position.distance_to(unit.position) > range:
			continue
		
		if target_unit.current_hp <= 0 or target_unit.is_dead:
			var max_hp := target_unit.max_hp
			var heal_amount := int(max_hp * hp_pct)
			
			target_unit.current_hp = heal_amount
			target_unit.is_dead = false
			target_unit.set_state(BattleUnit.UnitState.IDLE)
			
			target_unit.hp_changed.emit(target_unit.current_hp, target_unit.max_hp)
			
			resurrected.append(target_unit)
			if target_unit.unit_resource:
				print("[ResurrectionEffect] Resurrected ", target_unit.unit_resource.name, " with ", heal_amount, " HP")
	
	return resurrected.size() > 0
