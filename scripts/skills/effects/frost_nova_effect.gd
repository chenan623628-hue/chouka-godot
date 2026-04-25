class_name FrostNovaEffect
extends SkillEffect

var radius: float = 200.0
var damage_value: int = 50
var slow_duration: float = 4.0
var slow_amount: float = -0.6

func _init() -> void:
	super(&"skill_frost_nova")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg: float = damage_value
	var duration: float = slow_duration
	var slow: float = slow_amount
	
	var base_attack: float = 10.0
	if context.source.has_method("get_base_attack"):
		base_attack = context.source.call("get_base_attack")
	
	if skill_resource:
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			dmg = value
		
		var dur := skill_resource.get_effect_duration(context.level)
		if dur > 0:
			duration = dur
	
	var hit_count: int = 0
	var caster_team: int = -1
	
	if context.source.has_method("get_team"):
		caster_team = context.source.call("get_team")
	
	for unit in context.all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == context.source:
			continue
		
		if unit.has_method("get_team") and caster_team >= 0:
			var target_team: int = unit.call("get_team")
			if target_team == caster_team:
				continue
		
		var dist: float = context.source.position.distance_to(unit.position)
		if dist > radius:
			continue
		
		if unit.has_method("take_damage"):
			unit.call("take_damage", int(dmg), context.source)
			hit_count += 1
		
		SignalBus.unit_attacked.emit(context.source, unit, int(dmg))
		
		var slow_buff := Buff.new(&"frost_nova_slow", "Frost Nova", Buff.BuffType.SLOW)
		slow_buff.is_debuff = true
		slow_buff.is_unique = true
		slow_buff.setup(duration, skill_id, { move_speed = slow, attack_speed = slow * 0.5 })
		
		if unit.has_method("add_buff"):
			unit.call("add_buff", slow_buff)
		
		print("[FrostNovaEffect] Freezes for ", int(dmg), " damage")
	
	return hit_count > 0
