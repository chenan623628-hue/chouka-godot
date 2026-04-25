class_name WarStompEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_warstomp")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var duration: float = skill_resource.get_effect_duration(context.level)
	if duration <= 0:
		duration = 1.5 + context.level * 0.3
	
	var radius: float = 120.0 + context.level * 20.0
	var hit_count: int = 0
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.source:
			continue
		
		if unit.has_method("get_team") and context.source.has_method("get_team"):
			var source_team = context.source.call("get_team")
			var target_team = unit.call("get_team")
			if source_team == target_team:
				continue
		
		var dist: float = context.source.position.distance_to(unit.position)
		if dist <= radius:
			var stun_buff := Buff.new(&"stun", "眩晕", Buff.BuffType.STUN)
			stun_buff.is_debuff = true
			stun_buff.is_unique = true
			stun_buff.setup(duration, skill_id, {
				attack_speed = -1.0,
				move_speed = -1.0
			})
			
			if unit.has_method("add_buff"):
				unit.call("add_buff", stun_buff)
			
			hit_count += 1
	
	print("[WarStompEffect] Stunned ", hit_count, " enemies in radius ", radius)
	return hit_count > 0
