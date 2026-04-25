class_name Buff
extends RefCounted

enum BuffType {
    STUN,
    SLOW,
    ROOT,
    POISON,
    BURN,
    HEAL_OVER_TIME,
    ATTACK_SPEED_BOOST,
    DAMAGE_BOOST,
    DEFENSE_BOOST,
    SHIELD,
    INVISIBLE,
    FRENZY,
    CUSTOM
}

var id: StringName
var name: String
var buff_type: BuffType = BuffType.CUSTOM
var duration: float = 0.0
var max_duration: float = 0.0
var source: StringName
var stack_count: int = 1
var max_stacks: int = 1
var is_permanent: bool = false
var is_debuff: bool = false
var effects: Dictionary = {}
var tick_interval: float = 0.0
var last_tick_time: float = 0.0
var can_dispel: bool = true
var is_unique: bool = false

signal ticked(damage: int, heal: int, buff: Buff)
signal expired(buff: Buff)
signal stack_added(new_stack: int)
signal stack_removed(remaining_stack: int)

func _init(p_id: StringName, p_name: String = "", p_type: BuffType = BuffType.CUSTOM) -> void:
	id = p_id
	name = p_name if not p_name.is_empty() else String(p_id)
	buff_type = p_type

func setup(p_duration: float, p_source: StringName = &"", p_effects: Dictionary = {}) -> void:
	duration = p_duration
	max_duration = p_duration
	source = p_source
	effects = p_effects.duplicate()
	is_permanent = p_duration <= 0

func update(delta: float) -> Dictionary:
	var result: Dictionary = {
		damage = 0,
		heal = 0,
		expired = false
	}
	
	if not is_permanent:
		duration -= delta
	
	if tick_interval > 0:
		last_tick_time += delta
		if last_tick_time >= tick_interval:
			last_tick_time = 0.0
			var tick_result = _on_tick()
			result.damage = tick_result.get("damage", 0)
			result.heal = tick_result.get("heal", 0)
			ticked.emit(result.damage, result.heal, self)
	
	if not is_permanent and duration <= 0:
		result.expired = true
		expired.emit(self)
	
	return result

func _on_tick() -> Dictionary:
	var result: Dictionary = { damage = 0, heal = 0 }
	
	if effects.has("damage_per_tick"):
		result.damage = int(effects["damage_per_tick"])
	
	if effects.has("heal_per_tick"):
		result.heal = int(effects["heal_per_tick"])
	
	return result

func add_stack() -> void:
	if max_stacks > 1 and stack_count < max_stacks:
		stack_count += 1
		stack_added.emit(stack_count)

func remove_stack() -> void:
	if stack_count > 1:
		stack_count -= 1
		stack_removed.emit(stack_count)
	else:
		duration = 0.0

func refresh_duration() -> void:
	if not is_permanent:
		duration = max_duration

func get_effect_value(key: String, default_value = 0) -> float:
	var base_value: float = float(effects.get(key, default_value))
	if stack_count > 1 and effects.has("stack_multiplier"):
		return base_value * (1.0 + float(effects["stack_multiplier"]) * (stack_count - 1))
	return base_value

func is_active() -> bool:
	return is_permanent or duration > 0

func get_remaining_percent() -> float:
	if is_permanent or max_duration <= 0:
		return 1.0
	return max(0.0, duration / max_duration)

func clone() -> Buff:
	var clone_buff := Buff.new(id, name, buff_type)
	clone_buff.duration = duration
	clone_buff.max_duration = max_duration
	clone_buff.source = source
	clone_buff.stack_count = stack_count
	clone_buff.max_stacks = max_stacks
	clone_buff.is_permanent = is_permanent
	clone_buff.is_debuff = is_debuff
	clone_buff.effects = effects.duplicate()
	clone_buff.tick_interval = tick_interval
	clone_buff.last_tick_time = last_tick_time
	clone_buff.can_dispel = can_dispel
	clone_buff.is_unique = is_unique
	return clone_buff
