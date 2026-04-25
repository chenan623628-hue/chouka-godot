class_name DeathCoilEffect
extends SkillEffect

var damage_value: int = 100
var heal_value: int = 100

func _init() -> void:
	skill_id = &"skill_death_coil"

func execute(ctx: SkillContext) -> bool:
	if not ctx.caster or not ctx.target:
		return false
	
	var skill_resource := ResourceManager.get_skill(skill_id)
	var dmg := damage_value
	var heal := heal_value
	
	if skill_resource:
		dmg = skill_resource.skill_value
		heal = skill_resource.skill_value
	
	if ctx.target.get_team() == ctx.caster.get_team():
		ctx.target.heal(heal)
		print("[DeathCoilEffect] Heals ", ctx.target.unit_resource.name, " for ", heal, " HP")
	else:
		ctx.target.take_damage(dmg, ctx.caster)
		SignalBus.unit_attacked.emit(ctx.caster, ctx.target, dmg)
		print("[DeathCoilEffect] Damages ", ctx.target.unit_resource.name, " for ", dmg, " HP")
	
	return true
