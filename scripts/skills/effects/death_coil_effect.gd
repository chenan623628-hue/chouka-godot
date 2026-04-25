class_name DeathCoilEffect
extends SkillEffect

var damage_value: int = 100
var heal_value: int = 100

func _init() -> void:
	super(&"skill_death_coil")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_value
	var heal: float = heal_value
	
	if skill_resource:
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			dmg = value
		heal = dmg
	
	var caster_team: int = -1
	var target_team: int = -1
	
	if context.source.has_method("get_team"):
		caster_team = context.source.call("get_team")
	if context.target.has_method("get_team"):
		target_team = context.target.call("get_team")
	
	if target_team == caster_team:
		if context.target.has_method("heal"):
			context.target.call("heal", int(heal))
		print("[DeathCoilEffect] Heals for ", int(heal), " HP")
	else:
		if context.target.has_method("take_damage"):
			context.target.call("take_damage", int(dmg), context.source)
		SignalBus.unit_attacked.emit(context.source, context.target, int(dmg))
		print("[DeathCoilEffect] Damages for ", int(dmg), " HP")
	
	return true
