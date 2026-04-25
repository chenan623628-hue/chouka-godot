class_name ChainFrostEffect
extends SkillEffect

var bounce_count: int = 3
var bounce_radius: float = 200.0
var damage_multiplier: float = 0.8
var slow_duration: float = 3.0
var slow_amount: float = -0.5

func _init() -> void:
	skill_id = &"skill_chain_frost"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.target or not ctx.all_units:
		return false
	
	var hit_units: Array[BattleUnit] = []
	var current_target: BattleUnit = ctx.target
	
	for i in range(bounce_count):
		if not current_target:
			break
		
		if hit_units.has(current_target):
			current_target = _find_next_target(ctx.caster, current_target, hit_units, ctx.all_units)
			continue
		
		hit_units.append(current_target)
		
		var skill_resource := ResourceManager.get_skill(skill_id)
		var base_damage := ctx.caster.base_attack
		if skill_resource:
			base_damage = skill_resource.skill_value
		
		var damage := int(base_damage * pow(damage_multiplier, i))
		current_target.take_damage(damage, ctx.caster)
		SignalBus.unit_attacked.emit(ctx.caster, current_target, damage)
		
		var slow_buff := Buff.new(&"chain_frost_slow", "Chain Frost Slow", Buff.BuffType.SLOW)
		slow_buff.setup(slow_duration, &"chain_frost", { move_speed = slow_amount, attack_speed = slow_amount * 0.5 })
		current_target.add_buff(slow_buff)
		
		print("[ChainFrostEffect] Bounce ", i + 1, ": ", current_target.unit_resource.name, " takes ", damage, " damage and is slowed")
		
		current_target = _find_next_target(ctx.caster, current_target, hit_units, ctx.all_units)
	
	return hit_units.size() > 0

func _find_next_target(caster: BattleUnit, last_target: BattleUnit, hit_units: Array[BattleUnit], all_units: Array[Node2D]) -> BattleUnit:
	var closest: BattleUnit = null
	var closest_dist: float = INF
	
	for unit in all_units:
		if not is_instance_valid(unit):
			continue
		
		if unit == caster:
			continue
		
		if hit_units.has(unit):
			continue
		
		if unit.get_team() == caster.get_team():
			continue
		
		var dist := last_target.position.distance_to(unit.position)
		if dist <= bounce_radius and dist < closest_dist:
			closest = unit
			closest_dist = dist
	
	return closest
