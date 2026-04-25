class_name ResurrectionEffect
extends SkillEffect

var hp_percent: float = 0.5
var range: float = 300.0

func _init() -> void:
	super(&"skill_resurrection")

func execute(context: SkillContext) -> bool:
	if not context.source or not context.all_units:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var hp_pct: float = hp_percent
	
	if skill_resource:
		var value := skill_resource.get_effect_value(context.level)
		if value > 0:
			hp_pct = value / 100.0
	
	var resurrected_count: int = 0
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
			if target_team != caster_team:
				continue
		
		var dist: float = context.source.position.distance_to(unit.position)
		if dist > range:
			continue
		
		var current_hp: int = 0
		var max_hp: int = 0
		var is_dead: bool = false
		
		if unit.has_method("get_current_hp"):
			current_hp = unit.call("get_current_hp")
		if unit.has_method("get_max_hp"):
			max_hp = unit.call("get_max_hp")
		if unit.has_method("is_dead"):
			is_dead = unit.call("is_dead")
		
		if current_hp <= 0 or is_dead:
			var heal_amount := int(max_hp * hp_pct)
			
			if unit.has_method("set_current_hp"):
				unit.call("set_current_hp", heal_amount)
			if unit.has_method("set_state"):
				unit.call("set_state", 0)
			if unit.has_method("set_dead"):
				unit.call("set_dead", false)
			
			resurrected_count += 1
			print("[ResurrectionEffect] Resurrected with ", heal_amount, " HP")
	
	return resurrected_count > 0
