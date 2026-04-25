class_name SlowEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_slow")

func execute(context: SkillContext) -> bool:
	if not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var slow_percent: float = skill_resource.get_effect_value(context.level)
	if slow_percent <= 0:
		slow_percent = 25.0 + context.level * 10.0
	
	var duration: float = skill_resource.get_effect_duration(context.level)
	if duration <= 0:
		duration = 3.0 + context.level * 0.5
	
	var slow_buff := Buff.new(&"slow", "减速", Buff.BuffType.SLOW)
	slow_buff.is_debuff = true
	slow_buff.is_unique = true
	slow_buff.setup(duration, skill_id, {
		attack_speed = -slow_percent / 100.0,
		move_speed = -slow_percent / 100.0
	})
	
	if context.target.has_method("add_buff"):
		context.target.call("add_buff", slow_buff)
	
	print("[SlowEffect] Slowed target by ", slow_percent, "% for ", duration, "s")
	return true
