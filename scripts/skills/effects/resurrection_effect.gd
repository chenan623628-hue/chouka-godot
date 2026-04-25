class_name ResurrectionEffect
extends SkillEffect

var hp_percent: float = 0.5
var range: float = 300.0

func _init() -> void:
	skill_id = &"skill_resurrection"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var hp_pct := hp_percent
	if skill_resource and skill_resource.skill_value > 0:
		hp_pct = float(skill_resource.skill_value) / 100.0
	
	var resurrected: Array[BattleUnit] = []
	
	for unit in ctx.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit.get_team() != ctx.caster.get_team():
			continue
		
		if unit == ctx.caster:
			continue
		
		if ctx.caster.position.distance_to(unit.position) > range:
			continue
		
		if unit.current_hp <= 0 or unit.is_dead:
			var max_hp := unit.max_hp
			var heal_amount := int(max_hp * hp_pct)
			
			unit.current_hp = heal_amount
			unit.is_dead = false
			unit.set_state(BattleUnit.UnitState.IDLE)
			
			unit.hp_changed.emit(unit.current_hp, unit.max_hp)
			
			resurrected.append(unit)
			print("[ResurrectionEffect] Resurrected ", unit.unit_resource.name, " with ", heal_amount, " HP")
	
	return resurrected.size() > 0
