class_name FrostNovaEffect
extends SkillEffect

var radius: float = 200.0
var damage_value: int = 50
var slow_duration: float = 4.0
var slow_amount: float = -0.6

func _init() -> void:
	skill_id = &"skill_frost_nova"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg := damage_value
	var duration := slow_duration
	var slow := slow_amount
	
	if skill_resource:
		dmg = skill_resource.skill_value
		if skill_resource.skill_value2 > 0:
			slow = -float(skill_resource.skill_value2) / 100.0
	
	var hit_count := 0
	
	for unit in ctx.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == ctx.caster:
			continue
		
		if unit.get_team() == ctx.caster.get_team():
			continue
		
		if ctx.caster.position.distance_to(unit.position) > radius:
			continue
		
		unit.take_damage(dmg, ctx.caster)
		SignalBus.unit_attacked.emit(ctx.caster, unit, dmg)
		
		var slow_buff := Buff.new(&"frost_nova_slow", "Frost Nova", Buff.BuffType.SLOW)
		slow_buff.setup(duration, &"frost_nova", { move_speed = slow, attack_speed = slow * 0.5 })
		unit.add_buff(slow_buff)
		
		hit_count += 1
		print("[FrostNovaEffect] Freezes ", unit.unit_resource.name, " for ", dmg, " damage and slows them")
	
	return hit_count > 0
