class_name UnitResource
extends Resource

@export var id: StringName
@export var name: String
@export var race: int
@export var star: int
@export var job: int

@export var base_hp: int
@export var base_attack: int
@export var base_defense: int
@export var base_attack_speed: float
@export var base_move_speed: float
@export var attack_range: int

@export var crit_chance: float
@export var crit_damage: float

@export var skill_ids: Array[StringName]
@export var skill_unlock: Dictionary

func _init() -> void:
	id = &""
	name = ""
	race = SignalBus.UnitRace.HUMAN
	star = 1
	job = SignalBus.UnitJob.WARRIOR
	base_hp = 100
	base_attack = 10
	base_defense = 0
	base_attack_speed = 1.0
	base_move_speed = 1.0
	attack_range = 1
	crit_chance = 0.05
	crit_damage = 1.5
	skill_ids = []
	skill_unlock = {}
