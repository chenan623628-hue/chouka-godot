class_name DevourEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_devour")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var heal_amount: float = skill_resource.get_effect_value(context.level)
	if heal_amount <= 0:
		heal_amount = 30.0 + context.level * 25.0
	
	if context.source.has_method("heal"):
		context.source.call("heal", int(heal_amount))
	
	print("[DevourEffect] Healed source for ", heal_amount, " HP")
	return true
