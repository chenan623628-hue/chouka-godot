class_name SkillResource
extends Resource

@export var id: StringName
@export var name: String
@export var skill_type: int
@export var description: String

@export var level_effects: Dictionary
@export var trigger_event: int
@export var trigger_chance: float

func _init() -> void:
	id = &""
	name = ""
	skill_type = SignalBus.SkillType.TRIGGER
	description = ""
	level_effects = {}
	trigger_event = SignalBus.SkillTriggerEvent.ON_ATTACK
	trigger_chance = 1.0

func get_effect_value(level: int) -> float:
	var key = str(level)
	if level_effects.has(key):
		return float(level_effects[key].get("value", 0))
	return 0.0

func get_effect_duration(level: int) -> float:
	var key = str(level)
	if level_effects.has(key):
		return float(level_effects[key].get("duration", 0))
	return 0.0
