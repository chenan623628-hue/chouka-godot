class_name FrostNovaEffect
extends SkillEffect

var radius: float = 200.0
var damage_value: int = 50
var slow_duration: float = 4.0
var slow_amount: float = -0.6

func _init() -> void:
	super(&"skill_frost_nova")

func execute(context: SkillContext) -> bool:
	if not context.caster or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_value
	var duration: float = slow_duration
	var slow: float = slow_amount
	
	if skill_resource:
		dmg = skill_resource.get_effect_value(context.level)
		if dmg <= 0:
			dmg = damage_value
		
		var dur := skill_resource.get_effect_duration(context.level)
		if dur > 0:
			duration = dur
	
	var hit_count := 0
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.caster:
			continue
		
		if not (unit is BattleUnit):
			continue
		
		var target_unit: BattleUnit = unit as BattleUnit
		if target_unit.get_team() == context.caster.get_team():
			continue
		
		if context.caster.position.distance_to(unit.position) > radius:
			continue
		
		target_unit.take_damage(int(dmg), context.caster)
		SignalBus.unit_attacked.emit(context.caster, target_unit, int(dmg))
		
		var slow_buff := Buff.new(&"frost_nova_slow", "Frost Nova", Buff.BuffType.SLOW)
		slow_buff.is_debuff = true
		slow_buff.is_unique = true
		slow_buff.setup(duration, skill_id, { move_speed = slow, attack_speed = slow * 0.5 })
		target_unit.add_buff(slow_buff)
		
		hit_count += 1
		if target_unit.unit_resource:
			print("[FrostNovaEffect] Freezes ", target_unit.unit_resource.name, " for ", int(dmg), " damage")
	
	return hit_count > 0
