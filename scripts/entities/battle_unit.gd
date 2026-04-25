class_name BattleUnit
extends CharacterBody2D

enum UnitTeam { PLAYER, ENEMY }
enum UnitState { IDLE, MOVING, ATTACKING, CASTING, DEAD }

var unit_resource: UnitResource
var team: UnitTeam = UnitTeam.PLAYER
var current_state: UnitState = UnitState.IDLE
var is_dead: bool = false

var current_hp: int = 100
var max_hp: int = 100
var base_attack: int = 10
var base_defense: int = 0
var base_attack_speed: float = 1.0
var base_move_speed: float = 100.0
var attack_range: int = 1

var crit_chance: float = 0.05
var crit_damage: float = 1.5

var attack_cooldown: float = 0.0
var target: BattleUnit = null
var buffs: Array[Buff] = []

var star_level: int = 1
var unique_id: String = ""

signal died(killer: BattleUnit)
signal attacked(target: BattleUnit, damage: int, is_crit: bool)
signal skill_triggered(skill_id: StringName, target: BattleUnit)
signal hp_changed(current: int, max: int)
signal state_changed(old_state: UnitState, new_state: UnitState)

func _ready() -> void:
	_connect_buff_signals()

func _connect_buff_signals() -> void:
	pass

func setup(p_resource: UnitResource, p_team: UnitTeam, p_star: int = 1) -> void:
	unit_resource = p_resource
	team = p_team
	star_level = p_star
	
	var star_multiplier: float = 1.0 + (star_level - 1) * 0.3
	
	max_hp = int(p_resource.base_hp * star_multiplier)
	current_hp = max_hp
	base_attack = int(p_resource.base_attack * star_multiplier)
	base_defense = int(p_resource.base_defense * star_multiplier)
	base_attack_speed = p_resource.base_attack_speed
	base_move_speed = p_resource.base_move_speed
	attack_range = p_resource.attack_range
	
	crit_chance = p_resource.crit_chance
	crit_damage = p_resource.crit_damage
	
	unique_id = "%s_%s_%d" % [String(p_resource.id), str(Time.get_ticks_msec()), randi() % 1000]
	
	print("[BattleUnit] Setup complete: ", p_resource.name, " (", star_level, " star)")

func get_effective_stats() -> Dictionary:
	var stats: Dictionary = {
		attack = base_attack,
		defense = base_defense,
		attack_speed = base_attack_speed,
		move_speed = base_move_speed,
		crit_chance = crit_chance,
		crit_damage = crit_damage
	}
	
	for buff in buffs:
		if not buff.is_active():
			continue
		
		if buff.effects.has("attack_speed"):
			stats.attack_speed *= (1.0 + buff.get_effect_value("attack_speed"))
		
		if buff.effects.has("move_speed"):
			stats.move_speed *= (1.0 + buff.get_effect_value("move_speed"))
		
		if buff.effects.has("attack_speed") and buff.effects["attack_speed"] <= -1.0:
			stats.attack_speed = 0.0
		
		if buff.effects.has("move_speed") and buff.effects["move_speed"] <= -1.0:
			stats.move_speed = 0.0
	
	return stats

func can_attack(p_target: BattleUnit) -> bool:
	if not p_target or p_target.is_dead:
		return false
	
	var stats := get_effective_stats()
	if stats.attack_speed <= 0:
		return false
	
	var dist: float = position.distance_to(p_target.position)
	var range_pixels: float = attack_range * 60.0
	return dist <= range_pixels

func attack(p_target: BattleUnit) -> Dictionary:
	if not p_target or p_target.is_dead:
		return { damage = 0, is_crit = false }
	
	var stats := get_effective_stats()
	attack_cooldown = 1.0 / stats.attack_speed
	
	var is_crit: bool = randf() < stats.crit_chance
	var damage: int = calculate_damage(stats.attack, p_target.base_defense)
	
	if is_crit:
		damage = int(damage * stats.crit_damage)
	
	p_target.take_damage(damage, self)
	
	attacked.emit(p_target, damage, is_crit)
	
	return { damage = damage, is_crit = is_crit }

func calculate_damage(attack_value: int, defense_value: int) -> int:
	var reduction: float = float(defense_value) / (defense_value + 100.0)
	var final_damage: float = attack_value * (1.0 - reduction)
	return max(1, int(floor(final_damage)))

func take_damage(amount: int, source: BattleUnit = null) -> void:
	if is_dead:
		return
	
	current_hp = max(0, current_hp - amount)
	hp_changed.emit(current_hp, max_hp)
	
	print("[BattleUnit] ", unit_resource.name, " took ", amount, " damage. HP: ", current_hp, "/", max_hp)
	
	if current_hp <= 0:
		die(source)

func heal(amount: int) -> void:
	if is_dead:
		return
	
	var old_hp: int = current_hp
	current_hp = min(max_hp, current_hp + amount)
	
	if current_hp != old_hp:
		hp_changed.emit(current_hp, max_hp)
		print("[BattleUnit] ", unit_resource.name, " healed for ", current_hp - old_hp, " HP")

func die(killer: BattleUnit = null) -> void:
	if is_dead:
		return
	
	is_dead = true
	current_state = UnitState.DEAD
	
	trigger_skills(SignalBus.SkillTriggerEvent.ON_DEAD, killer)
	
	died.emit(killer)
	print("[BattleUnit] ", unit_resource.name, " died!")

func add_buff(buff: Buff) -> void:
	if buff.is_unique:
		for i in range(buffs.size() - 1, -1, -1):
			if buffs[i].id == buff.id:
				if buff.max_stacks > 1:
					buffs[i].add_stack()
					buffs[i].refresh_duration()
				else:
					buffs[i].refresh_duration()
				return
	
	buff.ticked.connect(_on_buff_ticked)
	buff.expired.connect(_on_buff_expired)
	
	buffs.append(buff)
	print("[BattleUnit] Added buff: ", buff.name, " (", buff.id, ")")

func remove_buff(buff_id: StringName) -> void:
	for i in range(buffs.size() - 1, -1, -1):
		if buffs[i].id == buff_id:
			var buff := buffs[i]
			buff.ticked.disconnect(_on_buff_ticked)
			buff.expired.disconnect(_on_buff_expired)
			buffs.remove_at(i)
			print("[BattleUnit] Removed buff: ", buff.name)

func has_buff(buff_id: StringName) -> bool:
	for buff in buffs:
		if buff.id == buff_id and buff.is_active():
			return true
	return false

func get_buff(buff_id: StringName) -> Buff:
	for buff in buffs:
		if buff.id == buff_id and buff.is_active():
			return buff
	return null

func trigger_skills(event_type: int, p_target: BattleUnit = null) -> void:
	if not unit_resource:
		return
	
	for skill_id in unit_resource.skill_ids:
		var skill_resource := ResourceManager.get_skill(skill_id)
		if not skill_resource:
			continue
		
		if skill_resource.skill_type != SignalBus.SkillType.TRIGGER:
			continue
		
		if skill_resource.trigger_event != event_type:
			continue
		
		if skill_resource.trigger_chance < 1.0 and randf() > skill_resource.trigger_chance:
			continue
		
		var target_unit: BattleUnit = p_target if p_target else target
		if not target_unit:
			target_unit = self
		
		var all_units: Array[Node2D] = []
		if get_parent():
			for child in get_parent().get_children():
				if child is BattleUnit:
					all_units.append(child)
		
		var context := SkillContext.new(self, target_unit, all_units, star_level)
		
		var executed := SkillRegistry.execute(skill_id, context)
		
		if executed:
			skill_triggered.emit(skill_id, target_unit)
			SignalBus.skill_triggered.emit(skill_id, self, target_unit)

func update_buffs(delta: float) -> void:
	for i in range(buffs.size() - 1, -1, -1):
		var buff := buffs[i]
		var result := buff.update(delta)
		
		if result.damage > 0:
			take_damage(result.damage, null)
		
		if result.heal > 0:
			heal(result.heal)
		
		if result.expired:
			buff.ticked.disconnect(_on_buff_ticked)
			buff.expired.disconnect(_on_buff_expired)
			buffs.remove_at(i)

func _on_buff_ticked(damage: int, heal: int, buff: Buff) -> void:
	pass

func _on_buff_expired(buff: Buff) -> void:
	pass

func get_team() -> int:
	return team

func get_hp_percent() -> float:
	if max_hp <= 0:
		return 0.0
	return float(current_hp) / float(max_hp)

func is_alive() -> bool:
	return not is_dead and current_hp > 0

func set_state(new_state: UnitState) -> void:
	if current_state == new_state:
		return
	
	var old_state: UnitState = current_state
	current_state = new_state
	state_changed.emit(old_state, new_state)

func get_base_attack() -> int:
	return base_attack

func get_current_hp() -> int:
	return current_hp

func get_max_hp() -> int:
	return max_hp

func set_current_hp(hp: int) -> void:
	current_hp = clamp(hp, 0, max_hp)
	hp_changed.emit(current_hp, max_hp)

func set_dead(value: bool) -> void:
	is_dead = value

func get_unit_resource() -> UnitResource:
	return unit_resource
