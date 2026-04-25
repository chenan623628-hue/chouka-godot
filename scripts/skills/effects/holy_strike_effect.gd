class_name HolyStrikeEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_holy_strike")

func execute(context: SkillContext) -> bool:
	if not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var bonus_damage: float = skill_resource.get_effect_value(context.level)
	if bonus_damage <= 0:
		bonus_damage = 30.0 + context.level * 20.0
	
	if context.target.has_method("take_damage"):
		context.target.call("take_damage", int(bonus_damage), context.source)
	
	print("[HolyStrikeEffect] Dealt ", bonus_damage, " holy damage")
	return true
