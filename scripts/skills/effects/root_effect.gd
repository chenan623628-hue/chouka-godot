class_name RootEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_root")

func execute(context: SkillContext) -> bool:
	if not context.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var duration: float = skill_resource.get_effect_duration(context.level)
	if duration <= 0:
		duration = 2.0 + context.level * 0.3
	
	var root_buff := Buff.new(&"root", "定身", Buff.BuffType.ROOT)
	root_buff.is_debuff = true
	root_buff.is_unique = true
	root_buff.setup(duration, skill_id, {
		move_speed = -1.0,
		can_move = false
	})
	
	if context.target.has_method("add_buff"):
		context.target.call("add_buff", root_buff)
	
	print("[RootEffect] Rooted target for ", duration, "s")
	return true
