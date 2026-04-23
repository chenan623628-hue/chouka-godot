class_name SkillEffect
extends RefCounted

var skill_id: StringName

func _init(p_skill_id: StringName) -> void:
	skill_id = p_skill_id

func execute(context: SkillContext) -> void:
	push_error("SkillEffect.execute() must be overridden: " + str(skill_id))

func can_trigger(context: SkillContext) -> bool:
	return true
