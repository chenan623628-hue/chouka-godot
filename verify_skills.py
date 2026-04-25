import json

with open('D:/couka/project_new/resources/exported_units.json', 'r', encoding='utf-8') as f:
    units_data = json.load(f)

with open('D:/couka/project_new/resources/exported_skills.json', 'r', encoding='utf-8') as f:
    skills_data = json.load(f)

all_skill_ids_from_units = set()
for race_name, race_units in units_data['units'].items():
    for unit in race_units:
        for skill_id in unit.get('skills', []):
            all_skill_ids_from_units.add(skill_id)

all_skill_ids_from_skills = set()
for skill in skills_data['skills']:
    all_skill_ids_from_skills.add(skill['id'])

print('='*60)
print('技能ID匹配验证')
print('='*60)
print(f'棋子中引用的技能数量: {len(all_skill_ids_from_units)}')
print(f'技能定义数量: {len(all_skill_ids_from_skills)}')
print()

missing = all_skill_ids_from_units - all_skill_ids_from_skills
if missing:
    print(f'[错误] 缺失的技能ID: {missing}')
else:
    print('[成功] 所有棋子引用的技能都有定义')

extra = all_skill_ids_from_skills - all_skill_ids_from_units
if extra:
    print(f'[提示] 有定义但暂无棋子使用的技能ID: {extra}')

print()
print('棋子引用的技能:')
for sid in sorted(all_skill_ids_from_units):
    print(f'  - {sid}')
