class_name UnholyExplosionEffect
extends SkillEffect

func _init() -> void:
	super(&"skill_unholy_explosion")

func execute(context: SkillContext) -> bool:
	if not context.source:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	if not skill_resource:
		return false
	
	var explosion_damage: float = skill_resource.get_effect_value(context.level)
	if explosion_damage <= 0:
		explosion_damage = 80.0 + context.level * 40.0
	
	var radius: float = 150.0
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
			if unit.has_method("take_damage"):
				unit.call("take_damage", int(explosion_damage), context.source)
			hit_count += 1
	
	print("[UnholyExplosionEffect] Explosion dealt ", explosion_damage, " damage to nearby enemies")
	return hit_count > 0
