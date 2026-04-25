class_name StunEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_stun")

func execute(context: SkillContext) -> bool:
	if not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var duration: float = skill_resource.get_effect_duration(context.level)
	if duration <= 0:
		duration = 1.0 + context.level * 0.2
	
	var stun_buff := Buff.new(&"stun", "眩晕", Buff.BuffType.STUN)
	stun_buff.is_debuff = true
	stun_buff.is_unique = true
	stun_buff.setup(duration, skill_id, {
		attack_speed = -1.0,
		move_speed = -1.0,
		can_act = false
	})
	
	if context.target.has_method("add_buff"):
		context.target.call("add_buff", stun_buff)
	
	print("[StunEffect] Stunned target for ", duration, "s")
	return true
