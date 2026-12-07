"""Writes 数值一览.md and 数值一览-怪物.csv: every source of player power and every monster's numbers, as the live game computes them.

python export_balance_overview.py      (run in tools/; it reads GameData and the server's own formulas, and changes nothing)
"""
import csv
import statistics
from pathlib import Path

import fake_flash_server as game
import sage_mode
import test_training_arena as stub

ROOT = Path(__file__).resolve().parents[1]
CATALOG = game.GAME_DATA_CATALOG
SESSION = stub.arena()
STATS = ('atk', 'def', 'maxhp', 'maxmp')
LEVEL_BANDS = ((1, 20), (21, 40), (41, 60), (61, 80), (81, 100), (101, 120), (121, 140), (141, 160), (161, 180), (181, 250))
CLIFF_RATIO = 10
BIGGEST_STRENGTH = CATALOG.get_equipment_system_config('strength')['level25']['addRatio']


def number(value) -> str:
    return f'{int(value):,}'


def table(header, rows) -> str:
    lines = ['| ' + ' | '.join(header) + ' |', '|' + '---|' * len(header)]
    lines += ['| ' + ' | '.join(str(cell) for cell in row) + ' |' for row in rows]
    return '\n'.join(lines)


def stage_table(title: str, stage_count: int, attributes_of) -> str:
    rows = [(stage, *(number(attributes_of(stage).get(stat, 0)) for stat in STATS)) for stage in range(1, stage_count + 1)]
    return f'### {title}\n\n' + table(('阶', '攻击', '防御', '生命', '查克拉'), rows)


def growth_sections() -> tuple[str, dict[str, dict]]:
    r = SESSION
    systems = {
        '写轮眼': (CATALOG.cultivation_max_stage('XieLunYan'), r._xielunyan_current_attributes),
        '轮眼': (CATALOG.cultivation_max_stage('LunHuiYan'), r._lunhuiyan_current_attributes),
        '结印': (12, lambda stage: r._cultivation_attributes('JieYin', stage)),
        '柔拳': (8, lambda stage: r._rouquan_current_attributes(stage, '柔拳')),
    }
    text = [stage_table(f'{name}（共 {count} 阶，数字为该阶当前的总加成）', count, fn) for name, (count, fn) in systems.items()]
    full = {name: fn(count) for name, (count, fn) in systems.items()}
    full['白眼(满)'] = r._cultivation_attributes(game.BYAKUGAN_CONFIG, game.BYAKUGAN_OPEN_STAGE)
    return '\n\n'.join(text), full


def eight_gates_total() -> dict:
    r = SESSION
    progress = r.store.state.progression.stage_progress
    for list_id in range(1, CATALOG.mai_max_list_id() + 1):
        mai = CATALOG.get_mai_list(list_id).get('mai')
        for mai_id in (mai if isinstance(mai, dict) else {}):
            progress[f'八门:{list_id}:{mai_id}'] = 10_000
    total = r._mai_attribute_bonuses()
    progress.clear()
    return total


def sage_rows() -> str:
    rows = [(refines, *(number(sage_mode.attributes(dict(sage_mode.BENCHMARK), refines).get(stat, 0)) for stat in STATS))
            for refines in (0, 10, 50, 100)]
    return table(('精炼次数', '攻击', '防御', '生命', '查克拉'), rows)


def pet_rows() -> tuple[str, dict]:
    pets = []
    for raw_id in (key for key in CATALOG.raw_pets if str(key).isdigit()):
        pet_id = int(raw_id)
        for aptitude in range(1, 5):
            bounds = CATALOG.get_pet_potential_bounds(pet_id, aptitude)
            pets.append((bounds[1], pet_id, aptitude, bounds[0]))
    pets.sort(reverse=True)
    level = game.PET_MAX_LEVEL
    rows, best = [], {}
    for maximum, pet_id, aptitude, minimum in pets[:12]:
        values = dict(atk=SESSION._pet_attack_bonus(maximum, level), defence=SESSION._pet_defence_bonus(maximum, level),
                      hp=SESSION._pet_hp_bonus(maximum, level))
        best = best or values
        rows.append((CATALOG.get_pet_name(pet_id), aptitude, number(minimum), number(maximum), *(number(values[k]) for k in ('atk', 'defence', 'hp'))))
    return table(('宠物', '资质', '潜力下限', '潜力上限', f'{level}级攻击', f'{level}级防御', f'{level}级生命'), rows), best


def equipment_tables() -> str:
    strength = CATALOG.get_equipment_system_config('strength')
    strength_rows = [(index, f"+{index}", f"{strength[f'level{index}']['addRatio']}%", f"×{1 + strength[f'level{index}']['addRatio'] / 100:.2f}")
                     for index in range(1, len(strength) + 1) if f'level{index}' in strength]
    plus = CATALOG.get_equipment_system_config('plus')
    plus_rows = []
    for stage in sorted((key for key in plus if key.startswith('stage')), key=lambda key: int(key[5:])):
        weapon = plus[stage].get('EquipA', {})
        plus_rows.append((stage, ' / '.join(f"{row['type']} {row['valueFrom']}-{row['valueTo']}" for row in weapon.values())))
    best: dict[tuple[int, int], int] = {}
    for raw_id in CATALOG.raw_item_sections['ZhuangBei']:
        definition = CATALOG.get_equipment_definition(CATALOG._as_int(raw_id))
        if definition is None or definition.required_level < 1 or str(definition.type_name).startswith('EquipSZ'):
            continue
        key = (definition.required_level // 10 * 10, definition.base_attr_type)
        best[key] = max(best.get(key, 0), definition.base_attr_value)
    tier_rows = [(f'{level}-{level + 9}级', *(number(best.get((level, kind), 0)) for kind in (4, 5, 1))) for level in sorted({key[0] for key in best})]
    return '\n\n'.join((
        '### 装备强化（强化值 = 装备基础属性 × 比例）\n\n' + table(('等级', '强化', '加成比例', '基础值倍数'), strength_rows),
        '### 装备基础属性（各等级段里最高的一件）\n\n' + table(('等级段', '基础攻击', '基础防御', '基础生命'), tier_rows),
        '### 附加属性（武器类 EquipA，各阶范围）\n\n' + table(('阶', '属性范围'), plus_rows),
    ))


def transform_card_rows() -> str:
    rows = []
    for raw_id in CATALOG.raw_item_sections['ZhuangBei']:
        definition = CATALOG.get_equipment_definition(CATALOG._as_int(raw_id))
        if definition is not None and str(definition.type_name).startswith('EquipSZ'):
            values = dict(definition.additional_attributes)
            rows.append((values.get(4, 0), definition.item_id, CATALOG.get_item_definition(definition.item_id).name, values.get(5, 0), values.get(1, 0)))
    rows.sort(reverse=True)
    shown = [(number(a), i, n, number(d), number(h)) for a, i, n, d, h in rows[:15]]
    return table(('攻击', '物品号', '名称', '防御', '生命'), shown) + f'\n\n（变身卡共 {len(rows)} 张）'


def monster_data():
    rows = []
    for raw_id in (key for key in CATALOG.raw_mobs if str(key).isdigit()):
        definition = CATALOG.get_monster_definition(int(raw_id))
        if definition is not None and definition.level > 0:
            rows.append((int(raw_id), definition.name, definition.level, definition.boss, definition.max_hp, definition.attack, definition.defence, definition.experience))
    return rows


def monster_sections(rows) -> str:
    def band_rows(boss: bool):
        result = []
        for low, high in LEVEL_BANDS:
            group = [row for row in rows if low <= row[2] <= high and row[3] == boss]
            if group:
                cells = (f'{number(statistics.median(row[index] for row in group))}（最高 {number(max(row[index] for row in group))}）' for index in (4, 5, 6))
                result.append((f'{low}-{high}', len(group), *cells))
        return result
    top = sorted((row for row in rows if row[3]), key=lambda row: -row[4])[:30]
    return '\n\n'.join((
        '### 小怪（按等级段，中位数）\n\n' + table(('等级段', '数量', '生命', '攻击', '防御'), band_rows(False)),
        '### Boss（按等级段，中位数）\n\n' + table(('等级段', '数量', '生命', '攻击', '防御'), band_rows(True)),
        '### 血量最高的 30 个 Boss\n\n' + table(('编号', '名称', '等级', '生命', '攻击', '防御'), [(r[0], r[1], r[2], number(r[4]), number(r[5]), number(r[6])) for r in top]),
    ))


def cliffs(full: dict[str, dict]) -> str:
    """Places where one step is at least TEN times the one before it: these are the jumps worth a look."""
    found = []

    def check(system: str, labels, values):
        for (earlier, later), (before, after) in zip(zip(labels, labels[1:]), zip(values, values[1:])):
            if before > 0 and after / before >= CLIFF_RATIO:
                found.append((system, f'{earlier} → {later}', number(before), number(after), f'×{after / before:.0f}'))

    stages = range(1, CATALOG.cultivation_max_stage('XieLunYan') + 1)
    check('写轮眼攻击', [f'第{n}阶' for n in stages], [SESSION._xielunyan_current_attributes(n).get('atk', 0) for n in stages])
    strength = CATALOG.get_equipment_system_config('strength')
    levels = [n for n in range(1, 26) if f'level{n}' in strength]
    check('装备强化比例', [f'+{n}' for n in levels], [strength[f'level{n}']['addRatio'] for n in levels])
    best: dict[int, int] = {}
    for raw_id in CATALOG.raw_item_sections['ZhuangBei']:
        definition = CATALOG.get_equipment_definition(CATALOG._as_int(raw_id))
        if definition and definition.required_level >= 100 and definition.base_attr_type == 4 and not str(definition.type_name).startswith('EquipSZ'):
            tier = definition.required_level // 10 * 10
            if tier % 20 == 0 or tier >= 130:
                best[tier] = max(best.get(tier, 0), definition.base_attr_value)
    tiers = sorted(best)
    check('装备基础攻击', [f'{t}级段' for t in tiers], [best[t] for t in tiers])
    plus = CATALOG.get_equipment_system_config('plus')
    plus_stages = sorted((k for k in plus if k.startswith('stage')), key=lambda k: int(k[5:]))
    top_attack = [max((row['valueTo'] for row in plus[k].get('EquipA', {}).values() if row['type'] == 'atk'), default=0) for k in plus_stages]
    check('附加属性攻击上限', plus_stages, top_attack)
    return table(('系统', '档位', '前一档', '后一档', '倍数'), found) if found else '（没有）'


def fight_estimates(totals: dict, boss: dict) -> str:
    """One hit each way between a character with every system above (no gear) and the median 150-200 level boss."""
    boss_defence = boss['def']
    to_boss = max(1, totals['atk'] - boss_defence)
    to_player = boss['atk'] * 100 / (100 + totals['def'])
    return table(('', '数值'), [
        ('玩家（上表合计）打一下中位数 Boss', f'{number(to_boss)} 点（Boss 生命 {number(boss["hp"])}，约 {boss["hp"] / to_boss:.0f} 下）'),
        ('中位数 Boss 打一下玩家', f'{to_player:,.1f} 点（玩家生命 {number(totals["maxhp"])}，约 {totals["maxhp"] / max(to_player, 0.01):,.0f} 下才倒）'),
    ])


def build() -> str:
    growth_text, full = growth_sections()
    gates = eight_gates_total()
    pet_text, best_pet = pet_rows()
    sage_full = sage_mode.attributes(dict(sage_mode.BENCHMARK), 0)
    monsters = monster_data()
    totals = {stat: sum(part.get(stat, 0) for part in (*full.values(), gates, sage_full)) for stat in STATS}
    totals['atk'] += best_pet['atk']
    totals['def'] += best_pet['defence']
    totals['maxhp'] += best_pet['hp']
    strong_bosses = [row for row in monsters if row[3] and 150 <= row[2] <= 200]
    boss_median = {name: statistics.median(row[index] for row in strong_bosses) for name, index in (('atk', 5), ('def', 6), ('hp', 4))}
    summary = table(('来源', '攻击', '防御', '生命'), [
        *((name, *(number(attrs.get(stat, 0)) for stat in ('atk', 'def', 'maxhp'))) for name, attrs in full.items()),
        ('八门（全部开满）', *(number(gates.get(stat, 0)) for stat in ('atk', 'def', 'maxhp'))),
        (f'仙术（10级，未精炼；另加 +{sage_mode.BOOSTED_STAT_RATE_PERCENT}% 攻防暴闪）', *(number(sage_full.get(stat, 0)) for stat in ('atk', 'def', 'maxhp'))),
        ('宠物（最高潜力，180级，未算梦幻度）', number(best_pet['atk']), number(best_pet['defence']), number(best_pet['hp'])),
        ('**以上合计（还没算装备、变身卡、仙术百分比）**', *(number(totals[s]) for s in ('atk', 'def', 'maxhp'))),
        ('150-200级 Boss 的中位数', number(boss_median['atk']), number(boss_median['def']), number(boss_median['hp'])),
    ])
    return f'''# 火影世界 数值一览

由 `tools/export_balance_overview.py` 按当前游戏数据和服务器公式生成，只读，没有改任何东西。

## 0. 先看这几条结论

1. **写轮眼一个系统就压过其余所有成长系统。** 满级 {CATALOG.cultivation_max_stage('XieLunYan')} 阶：攻击 {number(full['写轮眼']['atk'])}、防御 {number(full['写轮眼']['def'])}、生命 {number(full['写轮眼']['maxhp'])}。结印、柔拳、轮眼同期只有几千到一万。
2. **两条伤害公式不一样，是膨胀的放大器。**
   - 玩家打怪：`伤害 = max(1, 攻击 − max(0, 怪防御 − 敏捷/2)) × 技能%`。这是**减法**：怪防御大于攻击，就只剩 1 点。
   - 怪打玩家：`伤害 = 怪攻击 × 100 ÷ (100 + 玩家防御)`。这是**除法**：玩家防御到几十万，怪的攻击几乎打不动。
   - 所以玩家防御越高越接近无敌，怪要有威胁只能把攻击堆到天文数字，反过来又逼着玩家堆防御。
3. **强化 +25 是 ×{1 + BIGGEST_STRENGTH / 100:.2f}**（基础属性乘 {1 + BIGGEST_STRENGTH / 100:.2f} 倍），是装备侧最大的杠杆。
4. **仙术另外给 +{sage_mode.BOOSTED_STAT_RATE_PERCENT}% 攻击/防御/暴击/闪避**，加在上面所有加成之后，相当于总量再乘 {1 + sage_mode.BOOSTED_STAT_RATE_PERCENT / 100:.0f}。

## 0.5 一个满配玩家和 Boss 互相打一下

{fight_estimates(totals, boss_median)}

（只算了上面 8 个来源，没算装备、变身卡和仙术的 +300%，实际还会更高。）

## 0.6 "断崖"：相邻档位涨了十倍以上的地方

{cliffs(full)}

## 1. 人物攻击/防御/生命由什么叠成

`攻击 = 加点(每5点+8) + 装备 + 成长系统(写轮眼/轮眼/结印/柔拳/白眼/仙术/八门/宠物/精魄/被动技能) + 罪恶值加成`，再按"道具/家族/仙术/技能"的百分比叠一次。
防御、生命同理（加点每5点：防御 +10、生命 +40、查克拉 +20）。

## 2. 各来源的合计与 Boss 对比（不含装备）

{summary}

## 3. 成长系统分阶数值

{growth_text}

### 八门（全部开满的总加成）

{table(('攻击', '防御', '生命', '查克拉'), [tuple(number(gates.get(stat, 0)) for stat in STATS)])}

### 仙术（10 级基准，按精炼次数）

{sage_rows()}

仙术开启后：攻击/防御/暴击/闪避另加 {sage_mode.BOOSTED_STAT_RATE_PERCENT}%；仙术招式倍率 = {sage_mode.ART_BASE_MULTIPLIER} + {sage_mode.ART_MULTIPLIER_PER_LEVEL} × 仙人等级。

## 4. 宠物潜力

公式（原版 PetAddValue，潜力超过 1400 后有衰减）：
- 攻击 `(2·p/300 + 0.003)·等级 + 0.0000388·p² + 0.018·p − 0.231`
- 防御 `(0.006·p − 0.005)·等级 + 0.000032·p² + 0.008·p + 0.905`
- 生命 `(0.02·p − 0.002)·等级 + 0.00012·p² + 0.057·p − 2.803`

再叠宠物被动百分比，梦幻度最多再 ×2。宠物等级上限 {game.PET_MAX_LEVEL}。下表假设该项潜力取到上限。

{pet_text}

## 5. 装备

{equipment_tables()}

### 变身卡（攻击最高的 15 张）

{transform_card_rows()}

## 6. 怪物

{monster_sections(monsters)}

全部怪物的明细见 `数值一览-怪物.csv`（{len(monsters)} 条）。
'''


def main() -> None:
    (ROOT / '数值一览.md').write_text(build(), encoding='utf-8')
    with open(ROOT / '数值一览-怪物.csv', 'w', encoding='utf-8-sig', newline='') as handle:
        writer = csv.writer(handle)
        writer.writerow(('编号', '名称', '等级', 'Boss', '生命', '攻击', '防御', '经验'))
        writer.writerows(sorted(monster_data(), key=lambda row: (row[2], row[0])))
    print('wrote 数值一览.md and 数值一览-怪物.csv')


if __name__ == '__main__':
    main()
