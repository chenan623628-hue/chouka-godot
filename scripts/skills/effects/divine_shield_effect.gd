class_name DivineShieldEffect
extends SkillEffect

var shield_duration: float = 5.0

func _init() -> void:
	skill_id = &"skill_divine_shield"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster:
		return false
	
	var target: BattleUnit = ctx.target if ctx.target else ctx.caster
	
	if target.current_hp <= 0:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var duration := shield_duration
	if skill_resource:
		duration = skill_resource.skill_value
	
	var shield_buff := Buff.new(&"divine_shield", "Divine Shield", Buff.BuffType.SHIELD)
	shield_buff.setup(duration, &"divine_shield", { invincible = true })
	target.add_buff(shield_buff)
	
	var max_hp_percent := 0.3
	if skill_resource and skill_resource.skill_value2 > 0:
		max_hp_percent = float(skill_resource.skill_value2) / 100.0
	
	var heal_amount := int(target.max_hp * max_hp_percent)
	target.heal(heal_amount)
	
	print("[DivineShieldEffect] ", target.unit_resource.name, " gains Divine Shield for ", duration, "s and heals ", heal_amount, " HP")
	
	return true
