class_name DotEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_dot")

func execute(context: SkillContext) -> bool:
	if not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var damage_per_tick: float = skill_resource.get_effect_value(context.level)
	if damage_per_tick <= 0:
		damage_per_tick = 8.0 + context.level * 7.0
	
	var duration: float = skill_resource.get_effect_duration(context.level)
	if duration <= 0:
		duration = 3.0 + context.level * 0.5
	
	var tick_interval: float = 1.0
	var total_ticks: int = int(ceil(duration / tick_interval))
	
	var dot_buff := Buff.new(&"poison", "中毒", Buff.BuffType.POISON)
	dot_buff.is_debuff = true
	dot_buff.is_unique = true
	dot_buff.max_stacks = 3
	dot_buff.tick_interval = tick_interval
	dot_buff.setup(duration, skill_id, {
		damage_per_tick = damage_per_tick,
		total_ticks = total_ticks
	})
	
	if context.target.has_method("add_buff"):
		context.target.call("add_buff", dot_buff)
	
	print("[DotEffect] Applied DoT: ", damage_per_tick, " damage/tick for ", duration, "s")
	return true
