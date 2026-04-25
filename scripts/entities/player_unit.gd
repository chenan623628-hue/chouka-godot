class_name PlayerUnit
extends BattleUnit

func _ready() -> void:
	team = UnitTeam.PLAYER

func setup(p_resource: UnitResource, p_star: int = 1) -> void:
	super.setup(p_resource, UnitTeam.PLAYER, p_star)

func find_target(enemy_units: Array[BattleUnit]) -> BattleUnit:
	if enemy_units.is_empty():
		return null
	
	var alive_enemies := enemy_units.filter(func(u: BattleUnit): return u.is_alive())
	if alive_enemies.is_empty():
		return null
	
	var job: int = unit_resource.job
	
	match job:
		SignalBus.UnitJob.TANK:
			return find_front_target(alive_enemies)
		SignalBus.UnitJob.RANGED, SignalBus.UnitJob.CASTER, SignalBus.UnitJob.HUNTER:
			return find_ranged_target(alive_enemies)
		SignalBus.UnitJob.SUPPORT:
			return find_support_target(alive_enemies)
		_:
			return find_nearest_target(alive_enemies)

func find_front_target(targets: Array[BattleUnit]) -> BattleUnit:
	if targets.is_empty():
		return null
	
	var sorted := targets.duplicate()
	sorted.sort_custom(func(a: BattleUnit, b: BattleUnit):
		return a.position.y > b.position.y
	)
	return sorted[0]

func find_ranged_target(targets: Array[BattleUnit]) -> BattleUnit:
	var in_range := targets.filter(func(t: BattleUnit): return can_attack(t))
	
	if not in_range.is_empty():
		return find_nearest_target(in_range)
	
	return find_nearest_target(targets)

func find_nearest_target(targets: Array[BattleUnit]) -> BattleUnit:
	if targets.is_empty():
		return null
	
	var nearest := targets[0]
	var min_dist: float = position.distance_to(nearest.position)
	
	for target in targets:
		var dist: float = position.distance_to(target.position)
		if dist < min_dist:
			min_dist = dist
			nearest = target
	
	return nearest

func find_support_target(targets: Array[BattleUnit]) -> BattleUnit:
	var allies: Array[BattleUnit] = []
	if get_parent():
		for child in get_parent().get_children():
			if child is BattleUnit and child.team == UnitTeam.PLAYER and child.is_alive():
				allies.append(child)
	
	var injured_allies := allies.filter(func(a: BattleUnit):
		return a.get_hp_percent() < 0.7 and a != self
	)
	
	if not injured_allies.is_empty():
		injured_allies.sort_custom(func(a: BattleUnit, b: BattleUnit):
			return a.get_hp_percent() < b.get_hp_percent()
		)
		return null
	
	return find_nearest_target(targets)

func move_towards_target(delta: float) -> void:
	if not target or not target.is_alive():
		return
	
	var stats := get_effective_stats()
	if stats.move_speed <= 0:
		return
	
	var dir: Vector2 = position.direction_to(target.position)
	velocity = dir * stats.move_speed * delta * 60.0
	
	if velocity.length_squared() > 0:
		move_and_slide()
		set_state(UnitState.MOVING)
