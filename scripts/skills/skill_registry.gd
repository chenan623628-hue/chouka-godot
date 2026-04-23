class_name SkillRegistry
extends Node

static var _effects: Dictionary = {}
static var _initialized: bool = false

static func register(effect: SkillEffect) -> void:
	if _effects.has(effect.skill_id):
		push_warning("[SkillRegistry] Skill already registered: " + str(effect.skill_id))
	_effects[effect.skill_id] = effect

static func execute(skill_id: StringName, context: SkillContext) -> bool:
	var effect: SkillEffect = _effects.get(skill_id, null)
	if effect == null:
		return false
	
	if effect.can_trigger(context):
		effect.execute(context)
		return true
	return false

static func has(skill_id: StringName) -> bool:
	return _effects.has(skill_id)

static func get_registered_ids() -> Array<StringName>:
	var ids: Array<StringName> = []
	for id in _effects:
		ids.append(id)
	return ids

static func mark_initialized() -> void:
	_initialized = true

static func is_initialized() -> bool:
	return _initialized
