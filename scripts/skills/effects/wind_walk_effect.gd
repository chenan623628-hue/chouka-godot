class_name WindWalkEffect
extends SkillEffect

var duration: float = 6.0
var move_speed_bonus: float = 0.5
var attack_speed_bonus: float = 0.0

func _init() -> void:
	skill_id = &"skill_wind_walk"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dur := duration
	var ms_bonus := move_speed_bonus
	var as_bonus := attack_speed_bonus
	
	if skill_resource:
		dur = skill_resource.skill_value
		if skill_resource.skill_value2 > 0:
			ms_bonus = float(skill_resource.skill_value2) / 100.0
	
	var windwalk_buff := Buff.new(&"wind_walk", "Wind Walk", Buff.BuffType.INVISIBLE)
	windwalk_buff.setup(dur, &"wind_walk", {
		move_speed = ms_bonus,
		attack_speed = as_bonus,
		invisible = true
	})
	ctx.caster.add_buff(windwalk_buff)
	
	print("[WindWalkEffect] ", ctx.caster.unit_resource.name, " gains Wind Walk for ", dur, "s with ", int(ms_bonus * 100), "% move speed bonus")
	
	return true
