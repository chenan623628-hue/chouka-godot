class_name SkillEffectInitializer
extends Node

var _initialized: bool = false

func _ready() -> void:
	initialize_all_effects()

func initialize_all_effects() -> void:
	if _initialized:
		return
	
	print("[SkillEffectInitializer] Initializing all skill effects...")
	
	_register_basic_effects()
	_register_stun_effects()
	_register_dot_effects()
	_register_buff_effects()
	_register_aoe_effects()
	_register_special_effects()
	
	_initialized = true
	SkillRegistry.mark_initialized()
	
	print("[SkillEffectInitializer] Initialized ", SkillRegistry.get_registered_ids().size(), " skill effects")

func _register_basic_effects() -> void:
	var stun := StunEffect.new()
	stun.skill_id = &"skill_stun"
	SkillRegistry.register(stun)
	
	var slow := SlowEffect.new()
	slow.skill_id = &"skill_slow"
	SkillRegistry.register(slow)
	
	var root := RootEffect.new()
	root.skill_id = &"skill_root"
	SkillRegistry.register(root)
	
	var dot := DotEffect.new()
	dot.skill_id = &"skill_dot"
	SkillRegistry.register(dot)

func _register_stun_effects() -> void:
	var shield_bash := StunEffect.new()
	shield_bash.skill_id = &"skill_shield_bash"
	SkillRegistry.register(shield_bash)
	
	var cyclone := StunEffect.new()
	cyclone.skill_id = &"skill_cyclone"
	SkillRegistry.register(cyclone)
	
	var warstomp := WarStompEffect.new()
	SkillRegistry.register(warstomp)
	
	var bash := StunEffect.new()
	bash.skill_id = &"skill_bash"
	SkillRegistry.register(bash)
	
	var storm_bolt := StunEffect.new()
	storm_bolt.skill_id = &"skill_storm_bolt"
	SkillRegistry.register(storm_bolt)
	
	var ensnare := RootEffect.new()
	ensnare.skill_id = &"skill_ensnare"
	SkillRegistry.register(ensnare)
	
	var entangle := RootEffect.new()
	entangle.skill_id = &"skill_entangle"
	SkillRegistry.register(entangle)

func _register_dot_effects() -> void:
	var holy_strike := HolyStrikeEffect.new()
	SkillRegistry.register(holy_strike)
	
	var rot := DotEffect.new()
	rot.skill_id = &"skill_rot"
	SkillRegistry.register(rot)
	
	var unholy_explosion := UnholyExplosionEffect.new()
	SkillRegistry.register(unholy_explosion)
	
	var poison_arrow := DotEffect.new()
	poison_arrow.skill_id = &"skill_poison_arrow"
	SkillRegistry.register(poison_arrow)
	
	var boss_fire := DotEffect.new()
	boss_fire.skill_id = &"skill_boss_fire"
	SkillRegistry.register(boss_fire)
	
	var frost_breath := SlowEffect.new()
	frost_breath.skill_id = &"skill_frost_breath"
	SkillRegistry.register(frost_breath)

func _register_buff_effects() -> void:
	var frenzy := FrenzyEffect.new()
	frenzy.skill_id = &"skill_frenzy"
	SkillRegistry.register(frenzy)
	
	var devour := DevourEffect.new()
	SkillRegistry.register(devour)

func _register_aoe_effects() -> void:
	var boss_smash := AoeDamageEffect.new()
	boss_smash.skill_id = &"skill_boss_smash"
	SkillRegistry.register(boss_smash)
	
	var frost_nova := FrostNovaEffect.new()
	SkillRegistry.register(frost_nova)
	
	var chain_frost := ChainFrostEffect.new()
	SkillRegistry.register(chain_frost)
	
	var bladestorm := BladestormEffect.new()
	SkillRegistry.register(bladestorm)

func _register_special_effects() -> void:
	var death_coil := DeathCoilEffect.new()
	SkillRegistry.register(death_coil)
	
	var divine_shield := DivineShieldEffect.new()
	SkillRegistry.register(divine_shield)
	
	var resurrection := ResurrectionEffect.new()
	SkillRegistry.register(resurrection)
	
	var wind_walk := WindWalkEffect.new()
	SkillRegistry.register(wind_walk)
