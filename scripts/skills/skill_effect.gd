class_name SkillEffect
extends RefCounted

var skill_id: StringName

func _init(p_skill_id: StringName) -> void:
	skill_id = p_skill_id

func execute(context: SkillContext) -> bool:
	push_error("SkillEffect.execute() must be overridden: " + str(skill_id))
	return false

func can_trigger(context: SkillContext) -> bool:
	return true
