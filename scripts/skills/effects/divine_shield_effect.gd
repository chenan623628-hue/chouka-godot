class_name DivineShieldEffect
extends SkillEffect

var shield_duration: float = 5.0
var heal_percent: float = 0.3

func _init() -> void:
	super(&"skill_divine_shield")

func execute(context: SkillContext) -> bool:
	if not context.caster:
		return false
	
	var target: BattleUnit = context.caster
	if context.target and context.target is BattleUnit:
		target = context.target as BattleUnit
	
	if target.current_hp <= 0:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var duration: float = shield_duration
	var max_hp_pct: float = heal_percent
	
	if skill_resource:
		duration = skill_resource.get_effect_duration(context.level)
		if duration <= 0:
			duration = shield_duration
		
		var value = skill_resource.get_effect_value(context.level)
		if value > 0:
			max_hp_pct = value / 100.0
	
	var shield_buff := Buff.new(&"divine_shield", "Divine Shield", Buff.BuffType.SHIELD)
	shield_buff.is_unique = true
	shield_buff.setup(duration, skill_id, { invincible = true })
	target.add_buff(shield_buff)
	
	var heal_amount := int(target.max_hp * max_hp_pct)
	target.heal(heal_amount)
	
	if target.unit_resource:
		print("[DivineShieldEffect] ", target.unit_resource.name, " gains Divine Shield for ", duration, "s and heals ", heal_amount, " HP")
	
	return true
