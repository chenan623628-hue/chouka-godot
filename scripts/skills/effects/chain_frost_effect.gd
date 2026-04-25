class_name ChainFrostEffect
extends SkillEffect

var bounce_count: int = 3
var bounce_radius: float = 200.0
var damage_multiplier: float = 0.8
var slow_duration: float = 3.0
var slow_amount: float = -0.5

func _init() -> void:
	super(&"skill_chain_frost")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.target or not context.all_units:
		return false
	
	var hit_units: Array[Node2D] = []
	var current_target: Node2D = context.target
	
	for i in range(bounce_count):
		if not current_target:
			break
		
		if hit_units.has(current_target):
			current_target = _find_next_target(context.source, current_target, hit_units, context.all_units)
			continue
		
		hit_units.append(current_target)
		
		var skill_resource := ResourceManager.get_skill(skill_id)
		var base_damage: float = 10.0
		var duration: float = slow_duration
		
		if context.source.has_method("get_base_attack"):
			base_damage = context.source.call("get_base_attack")
		
		if skill_resource:
			var value := skill_resource.get_effect_value(context.level)
			if value > 0:
				base_damage = value
			
			var dur := skill_resource.get_effect_duration(context.level)
			if dur > 0:
				duration = dur
		
		var damage := int(base_damage * pow(damage_multiplier, i))
		if current_target.has_method("take_damage"):
			current_target.call("take_damage", damage, context.source)
		
		SignalBus.unit_attacked.emit(context.source, current_target, damage)
		
		var slow_buff := Buff.new(&"chain_frost_slow", "Chain Frost Slow", Buff.BuffType.SLOW)
		slow_buff.is_debuff = true
		slow_buff.is_unique = true
		slow_buff.setup(duration, skill_id, { move_speed = slow_amount, attack_speed = slow_amount * 0.5 })
		
		if current_target.has_method("add_buff"):
			current_target.call("add_buff", slow_buff)
		
		print("[ChainFrostEffect] Bounce ", i + 1, ": takes ", damage, " damage")
		
		current_target = _find_next_target(context.source, current_target, hit_units, context.all_units)
	
	return hit_units.size() > 0

func _find_next_target(caster: Node2D, last_target: Node2D, hit_units: Array[Node2D], all_units: Array[Node2D]) -> Node2D:
	var closest: Node2D = null
	var closest_dist: float = float("inf")
	var caster_team: int = -1
	
	if caster.has_method("get_team"):
		caster_team = caster.call("get_team")
	
	for unit in all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == caster:
			continue
		
		if hit_units.has(unit):
			continue
		
		if unit.has_method("get_team") and caster_team >= 0:
			var target_team: int = unit.call("get_team")
			if target_team == caster_team:
				continue
		
		var dist := last_target.position.distance_to(unit.position)
		if dist <= bounce_radius and dist < closest_dist:
			closest = unit
			closest_dist = dist
	
	return closest
