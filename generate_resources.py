import json
import os

RACE_ENUM = {
    "human": 0,
    "orc": 1,
    "undead": 2,
    "nightelf": 3,
    "neutral": 4
}

JOB_ENUM = {
    "farmer": 0,
    "warrior": 1,
    "tank": 2,
    "ranged": 3,
    "caster": 4,
    "support": 5,
    "hunter": 6,
    "flying": 7
}

SKILL_TYPE_ENUM = {
    "passive": 0,
    "active": 1,
    "trigger": 2
}

TRIGGER_EVENT_ENUM = {
    "onAttack": 0,
    "onHit": 1,
    "onDead": 2,
    "onHpBelow": 3,
    "onKill": 4
}


def format_value(v):
    if isinstance(v, str):
        return f'"{v}"'
    elif isinstance(v, bool):
        return str(v).lower()
    elif isinstance(v, dict):
        return format_dict(v)
    elif isinstance(v, list):
        items = [format_value(item) for item in v]
        return "[" + ", ".join(items) + "]"
    else:
        return str(v)

def format_dict(d):
    items = []
    for k, v in d.items():
        items.append(f'"{k}": {format_value(v)}')
    return "{" + ", ".join(items) + "}"


def generate_unit_tres(unit_data, race_name):
    base_stats = unit_data.get("baseStats", {})
    skill_ids = unit_data.get("skills", [])
    skill_unlock = unit_data.get("skillUnlock", {})
    
    skill_ids_str = ", ".join([f'&"{sid}"' for sid in skill_ids]) if skill_ids else ""
    skill_unlock_str = format_dict(skill_unlock) if skill_unlock else "{}"
    
    race = RACE_ENUM.get(race_name.lower(), 0)
    job = JOB_ENUM.get(unit_data.get("job", "warrior").lower(), 1)
    
    content = f'''[gd_resource type="Resource" script_class="UnitResource" load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/resources/unit_resource.gd" id="1_script"]

[resource]
script = ExtResource("1_script")
id = &"{unit_data['id']}"
name = "{unit_data['name']}"
race = {race}
star = {unit_data.get('star', 1)}
job = {job}
base_hp = {int(base_stats.get('hp', 100))}
base_attack = {int(base_stats.get('attack', 10))}
base_defense = {int(base_stats.get('defense', 0))}
base_attack_speed = {float(base_stats.get('attackSpeed', 1.0))}
base_move_speed = {float(base_stats.get('moveSpeed', 1.0))}
attack_range = {int(base_stats.get('range', 1))}
crit_chance = {float(base_stats.get('crit', 0.05))}
crit_damage = {float(base_stats.get('critDamage', 1.5))}
skill_ids = PackedStringArray({skill_ids_str})
skill_unlock = {skill_unlock_str}
'''
    return content


def generate_skill_tres(skill_data):
    skill_type = SKILL_TYPE_ENUM.get(skill_data.get("type", "trigger").lower(), 2)
    level_effects = skill_data.get("levelEffects", {})
    trigger = skill_data.get("trigger", {})
    
    level_effects_str = format_dict(level_effects)
    
    trigger_event = TRIGGER_EVENT_ENUM.get(trigger.get("event", "onAttack"), 0)
    trigger_chance = float(trigger.get("chance", 1.0))
    
    content = f'''[gd_resource type="Resource" script_class="SkillResource" load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/resources/skill_resource.gd" id="1_script"]

[resource]
script = ExtResource("1_script")
id = &"{skill_data['id']}"
name = "{skill_data['name']}"
skill_type = {skill_type}
description = "{skill_data.get('description', '')}"
level_effects = {level_effects_str}
trigger_event = {trigger_event}
trigger_chance = {trigger_chance}
'''
    return content


def main():
    units_file = 'D:/couka/project_new/resources/exported_units.json'
    skills_file = 'D:/couka/project_new/resources/exported_skills.json'
    
    units_dir = 'D:/couka/project_new/resources/units'
    skills_dir = 'D:/couka/project_new/resources/skills'
    
    os.makedirs(units_dir, exist_ok=True)
    os.makedirs(skills_dir, exist_ok=True)
    
    with open(units_file, 'r', encoding='utf-8') as f:
        units_data = json.load(f)
    
    with open(skills_file, 'r', encoding='utf-8') as f:
        skills_data = json.load(f)
    
    unit_count = 0
    for race_name, race_units in units_data['units'].items():
        for unit in race_units:
            content = generate_unit_tres(unit, race_name)
            file_path = os.path.join(units_dir, f"{unit['id']}.tres")
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"[生成] Unit: {unit['id']} -> {file_path}")
            unit_count += 1
    
    skill_count = 0
    for skill in skills_data['skills']:
        content = generate_skill_tres(skill)
        file_path = os.path.join(skills_dir, f"{skill['id']}.tres")
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"[生成] Skill: {skill['id']} -> {file_path}")
        skill_count += 1
    
    print()
    print("="*60)
    print("生成完成")
    print("="*60)
    print(f"生成 UnitResource: {unit_count} 个")
    print(f"生成 SkillResource: {skill_count} 个")
    print(f"Unit 目录: {units_dir}")
    print(f"Skill 目录: {skills_dir}")


if __name__ == "__main__":
    main()
