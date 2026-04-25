class_name DeathCoilEffect
extends SkillEffect

var damage_value: int = 100
var heal_value: int = 100

func _init() -> void:
	super(&"skill_death_coil")

func execute(context: SkillContext) -> bool:
	if not context.caster or not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_value
	var heal: float = heal_value
	
	if skill_resource:
		dmg = skill_resource.get_effect_value(context.level)
		if dmg <= 0:
			dmg = damage_value
		heal = dmg
	
	var target_unit: BattleUnit
	if context.target is BattleUnit:
		target_unit = context.target as BattleUnit
	else:
		return false
	
	if target_unit.get_team() == context.caster.get_team():
		if target_unit.has_method("heal"):
			target_unit.call("heal", int(heal))
		if target_unit.unit_resource:
			print("[DeathCoilEffect] Heals ", target_unit.unit_resource.name, " for ", int(heal), " HP")
	else:
		if target_unit.has_method("take_damage"):
			target_unit.call("take_damage", int(dmg), context.caster)
		SignalBus.unit_attacked.emit(context.caster, target_unit, int(dmg))
		if target_unit.unit_resource:
			print("[DeathCoilEffect] Damages ", target_unit.unit_resource.name, " for ", int(dmg), " HP")
	
	return true
