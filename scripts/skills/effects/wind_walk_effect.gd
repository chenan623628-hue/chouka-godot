class_name WindWalkEffect
extends SkillEffect

var duration: float = 6.0
var move_speed_bonus: float = 0.5
var attack_speed_bonus: float = 0.0

func _init() -> void:
	super(&"skill_wind_walk")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dur: float = duration
	var ms_bonus: float = move_speed_bonus
	var as_bonus: float = attack_speed_bonus
	
	if skill_resource:
		var duration_value := skill_resource.get_effect_duration(context.level)
		if duration_value > 0:
			dur = duration_value
		
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			ms_bonus = value / 100.0
	
	var windwalk_buff := Buff.new(&"wind_walk", "Wind Walk", Buff.BuffType.INVISIBLE)
	windwalk_buff.is_unique = true
	windwalk_buff.setup(dur, skill_id, {
		move_speed = ms_bonus,
		attack_speed = as_bonus,
		invisible = true
	})
	
	if context.source.has_method("add_buff"):
		context.source.call("add_buff", windwalk_buff)
	
	print("[WindWalkEffect] Gains Wind Walk for ", dur, "s with ", int(ms_bonus * 100), "% move speed bonus")
	
	return true
