class_name SkillContext
extends RefCounted

var source: Node2D
var target: Node2D
var all_units: Array[Node2D]
var level: int

var caster: BattleUnit
var skill_id: StringName

func _init(p_source: Node2D, p_target: Node2D, p_all_units: Array[Node2D], p_level: int) -> void:
	source = p_source
	target = p_target
	all_units = p_all_units
	level = p_level
	
	if p_source is BattleUnit:
		caster = p_source as BattleUnit
