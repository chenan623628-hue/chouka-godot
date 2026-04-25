class_name DivineShieldEffect
extends SkillEffect

var shield_duration: float = 5.0
var heal_percent: float = 0.3

func _init() -> void:
	super(&"skill_divine_shield")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var target: Node2D = context.source
	if context.target:
		target = context.target
	
	var target_hp: int = 0
	var target_max_hp: int = 0
	
	if target.has_method("get_current_hp"):
		target_hp = target.call("get_current_hp")
	if target_hp <= 0:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var duration: float = shield_duration
	var max_hp_pct: float = heal_percent
	
	if skill_resource:
		var dur := skill_resource.get_effect_duration(context.level)
		if dur > 0:
			duration = dur
		
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			max_hp_pct = value / 100.0
	
	var shield_buff := Buff.new(&"divine_shield", "Divine Shield", Buff.BuffType.SHIELD)
	shield_buff.is_unique = true
	shield_buff.setup(duration, skill_id, { invincible = true })
	
	if target.has_method("add_buff"):
		target.call("add_buff", shield_buff)
	
	if target.has_method("get_max_hp"):
		target_max_hp = target.call("get_max_hp")
	
	var heal_amount := int(target_max_hp * max_hp_pct)
	if target.has_method("heal"):
		target.call("heal", heal_amount)
	
	print("[DivineShieldEffect] Gains Divine Shield for ", duration, "s and heals ", heal_amount, " HP")
	
	return true
