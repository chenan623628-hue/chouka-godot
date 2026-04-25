class_name EnemyUnit
extends BattleUnit

func _ready() -> void:
	team = UnitTeam.ENEMY

func setup(p_resource: UnitResource, p_star: int = 1) -> void:
	super.setup(p_resource, UnitTeam.ENEMY, p_star)

func find_target(player_units: Array[BattleUnit]) -> BattleUnit:
	if player_units.is_empty():
		return null
	
	var alive_players := player_units.filter(func(u: BattleUnit): return u.is_alive())
	if alive_players.is_empty():
		return null
	
	var job: int = unit_resource.job
	
	match job:
		SignalBus.UnitJob.TANK:
			return find_front_target(alive_players)
		SignalBus.UnitJob.RANGED, SignalBus.UnitJob.CASTER, SignalBus.UnitJob.HUNTER:
			return find_ranged_target(alive_players)
		SignalBus.UnitJob.SUPPORT:
			return find_support_target(alive_players)
		SignalBus.UnitJob.FLYING:
			return find_backline_target(alive_players)
		_:
			return find_nearest_target(alive_players)

func find_front_target(targets: Array[BattleUnit]) -> BattleUnit:
	if targets.is_empty():
		return null
	
	var sorted := targets.duplicate()
	sorted.sort_custom(func(a: BattleUnit, b: BattleUnit):
		return a.position.y < b.position.y
	)
	return sorted[0]

func find_backline_target(targets: Array[BattleUnit]) -> BattleUnit:
	if targets.is_empty():
		return null
	
	var backline := targets.filter(func(t: BattleUnit):
		var job: int = t.unit_resource.job
		return job == SignalBus.UnitJob.RANGED or job == SignalBus.UnitJob.CASTER or job == SignalBus.UnitJob.SUPPORT
	)
	
	if not backline.is_empty():
		return find_nearest_target(backline)
	
	return find_nearest_target(targets)

func find_ranged_target(targets: Array[BattleUnit]) -> BattleUnit:
	var in_range := targets.filter(func(t: BattleUnit): return can_attack(t))
	
	if not in_range.is_empty():
		var low_hp := in_range.filter(func(t: BattleUnit): return t.get_hp_percent() < 0.5)
		if not low_hp.is_empty():
			return find_nearest_target(low_hp)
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
			if child is BattleUnit and child.team == UnitTeam.ENEMY and child.is_alive():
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
