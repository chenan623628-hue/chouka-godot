class_name FrenzyEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_frenzy")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var attack_speed_bonus: float = skill_resource.get_effect_value(context.level)
	if attack_speed_bonus <= 0:
		attack_speed_bonus = 30.0 + context.level * 25.0
	
	var frenzy_buff := Buff.new(&"frenzy", "狂暴", Buff.BuffType.FRENZY)
	frenzy_buff.is_unique = true
	frenzy_buff.setup(0.0, skill_id, {
		attack_speed = attack_speed_bonus / 100.0
	})
	frenzy_buff.is_permanent = true
	
	if context.source.has_method("add_buff"):
		context.source.call("add_buff", frenzy_buff)
	
	print("[FrenzyEffect] Applied frenzy: +", attack_speed_bonus, "% attack speed")
	return true
