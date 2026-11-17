"""Stage Fire Temple geography, combat definitions and native story quests.

Writes a candidate only. The art packer must replace the inherited artwork
before installation; no incomplete map is exposed to live players.
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import zlib

import amf3rt as amf
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_fire_temple import ROOT, ART, MAPS, MOBS
import fix_iwagakure_combat as earth

LIVE = ROOT / 'www/act_web_nya_208_isolated'
OUT = ART / 'gameplay-candidate'
MARKER = 'fire-temple-native-story-and-combat-v1'
NPCS = (
    (77, 65, '猿飞阿斯玛', '火之寺的僧众失联了。先救人，再找出袭击者。'),
    (78, 29, '奈良鹿丸', '飞段的术不是无解。别让他连续取得你的血，撤离能中断仪式。'),
    (79, 65, '山中井野', '我在替伤员稳定精神。林中的赏金斥候还在搜捕幸存者。'),
    (80, 69, '大和队长', '我来稳住撤离通道，地怨虞面具交给你。'),
    (81, 65, '旗木卡卡西', '活着带回情报，比逞强更重要。战报交给我。'),
)
QUESTS = (
    (9001, '火之寺·失联的僧众', 77, 79, (),
     '火之寺遭到袭击，先向井野确认幸存僧众的去向。',
     '寺里的联络突然断了。井野救回了几名僧人，去听听她掌握的情况。@我先去确认伤员情况。',
     '他们说袭击者穿着红云黑袍，林中还有赏金忍者。我们必须先打通救援通道。@明白，我会保护幸存者。', 50000, 10000, 3),
    (9002, '火之寺·林中的追猎者', 79, 78, ((1000055, 10, 114020000),),
     '在寺外密林击退10名赏金斥候，然后把搜集的线索带给鹿丸。',
     '伤员不能再被追上了。清理寺外密林的赏金斥候，鹿丸会分析他们的行动。@交给我。',
     '这些斥候只是外围。真正的威胁，是能独立行动的面具怪物。@那就先切断它们的支援。', 70000, 15000, 5),
    (9003, '火之寺·地怨虞的面具', 78, 80, ((1000056, 6, 114020000), (1000057, 6, 114030000)),
     '击退寺外密林的6只风面具、追击峡道的6只雷面具，向大和队长汇报。',
     '角都把不同属性的心脏分给面具。先拆掉风雷组合，免得救援队被夹击。@我会分开处理。',
     '做得好，撤离通道稳住了。但寺里还有火属性面具，不能让火势扩散。@我去压住火面具。', 90000, 20000, 8),
    (9004, '火之寺·守住撤离通道', 80, 78, ((1000058, 8, 114040000),),
     '击退火之寺的8只火面具，回到参道听鹿丸说明飞段的咒术。',
     '我用木遁掩护伤员。去火之寺击退火面具，回来后听鹿丸的作战计划。@我会让通道保持畅通。',
     '飞段的仪式会累积他对你的实际伤害，达到最大生命的一成就会咒杀。离开战场可中断仪式，别硬扛。@记住了，我会盯住咒术进度。', 110000, 30000, 10),
    (9005, '火之寺·破解不死之咒', 78, 77, ((2100026, 1, 114040000),),
     '击败火之寺的飞段。注意邪神咒印的累计伤害，回到阿斯玛处交付。',
     '别被他的挑衅打乱节奏。抓住镰刀挥空的破绽，咒印危险时及时撤离。@我不会让他完成仪式。',
     '干得漂亮。接下来是角都，别让黑线和属性忍术把你封在死角。@我会把最后的威胁清除。', 150000, 50000, 15),
    (9006, '火之寺·将意志带回木叶', 77, 81, ((2100025, 1, 114040000),),
     '击败火之寺的角都，把战报交给参道的卡卡西。',
     '寺里的战斗该结束了。击退角都，把敌人的能力和幸存者情况一起报告给卡卡西。@这次一定把大家带回去。',
     '情报已收到。井野护住伤员，大和守住退路，你和阿斯玛、鹿丸阻止了追击。木叶会记住每个人的努力。@我们一起回去。', 200000, 80000, 20),
)


def clone(node):
    return amf.Parser(amf.write(node)).value()


def pack(node):
    return zlib.compress(amf.write(node))


def skill(sid, rate=40, stance='attack1', level=40):
    return obj(stance=stance, skill=sid, skillRate=rate, level=level, attackAfter=900)


def add_names(root, kind, entries):
    strings = root['String']
    table = unpack(fields(strings)[kind])
    for key, values in entries.items():
        put(table, str(key), obj(**values))
    put(strings, kind, pack(table))


def patch(raw, manifest):
    if MARKER in manifest.get('projectOverlays', ()):
        return raw, manifest
    raw, manifest = earth.patch(raw, manifest)
    node = amf.Parser(raw).value()
    root = fields(node)
    for section, ids in (('Map1', [r[0] for r in MAPS]), ('Mob', [r[0] for r in MOBS]),
                         ('Npc', [str(r[0]).zfill(8) for r in NPCS]), ('Quest', [r[0] for r in QUESTS])):
        occupied = set(map(str, ids)) & fields(root[section]).keys()
        if occupied:
            raise ValueError(f'Unowned content IDs already occupied: {section} {occupied}')
    for index, (mid, source, name, stem, level, design, height) in enumerate(MOBS):
        mob = unpack(fields(root['Mob'])[str(source)])
        info = fields(mob)['info']
        boss = mid >= 2000000
        values = dict(level=level, boss=int(boss), firstAttack=1, canJump=1,
                      speed=180 if boss else 120, areaChase=900 if boss else 600,
                      maxHP=18000000 if boss else 85000+index*10000,
                      atk=16000 if boss else 6200+index*500,
                      exp=40000 if boss else 5200+index*300, eva=500, bsk=250,
                      maxMP=10000, fixDamage=0, petLink=0)
        values['def'] = 2500 if boss else 900
        for key, value in values.items():
            put(info, key, value)
        sid = (2003, 4001002, 3001002, 1001002, 3001002, 2003)[index]
        put(info, 'skill', obj(**{'0': skill(8000, 60), '1': skill(sid, 40, 'attack2' if boss else 'attack1')}))
        put(info, 'bianyi', obj())
        if not boss:
            put(mob, 'jump', obj(**{'0': clone(fields(fields(mob)['move'])['0'])}))
        put(root['Mob'], str(mid), pack(mob))
    add_names(root, 'Mob', {mid: dict(name=name) for mid, _, name, *_ in MOBS})
    for nid, source, name, dialogue in NPCS:
        put(root['Npc'], str(nid).zfill(8), fields(root['Npc'])[str(source).zfill(8)])
    add_names(root, 'Npc', {str(nid).zfill(8): dict(name=name, d0=dialogue) for nid, _, name, dialogue in NPCS})

    def life(mid, x, y, fh, kind='m'):
        return obj(type=kind, id=str(mid).zfill(8) if kind=='n' else str(mid), x=x, y=y-3,
                   fh=fh, rx0=x-220 if kind=='m' else x, rx1=x+220 if kind=='m' else x,
                   f=0, firstAttack=1, mobTime=300 if mid>=2000000 else 20)

    for mid, source, name, stem, _ in MAPS:
        m = unpack(fields(root['Map1'])[str(source)])
        put(fields(m)['info'], 'reqLevel', 100)
        portals = fields(m)['portal']
        if mid == 114010000:
            routes = {'1': (103010000, 'temple00'), '2': (114040000, 'east00'),
                      '3': (114020000, 'west00'), '4': (114030000, 'west00')}
        else:
            routes = {'0': (114010000, {114020000:'west00',114030000:'west01',114040000:'east00'}[mid])}
        for key, (target, dest) in routes.items():
            p = fields(portals)[key]
            put(p, 'tm', target)
            put(p, 'tn', dest)
        if mid==114010000:
            entries=[life(nid, x, -207, 9, 'n') for nid,x in ((77,255),(79,305),(78,360),(80,415),(81,475))]
        elif mid==114020000:
            entries=[life(1000055,x,1169,12) for x in (650,780,910,1040,1170,1300)]
            entries += [life(1000056,x,1000,14) for x in (1800,1950,2100,2250)]
        elif mid==114030000:
            entries=[life(1000057,x,1117,25) for x in (400,650,900,1150,1400,1650)]
            entries += [life(1000055,x,221,7) for x in (1900,2200,2450)]
        else:
            entries=[life(1000058,x,1108,1) for x in (300,550,800,1050,1300,1550,1800,2050)]
            entries += [life(2100026,700,95,73),life(2100025,1450,433,43)]
        put(m, 'life', obj(**{str(i): entry for i,entry in enumerate(entries)}))
        put(root['Map1'], str(mid), pack(m))
    add_names(root, 'Map', {mid: dict(mapName=name, streetName='火之国·火之寺') for mid, _, name, *_ in MAPS})
    border = unpack(fields(root['Map1'])['103010000'])
    portals = fields(border)['portal']
    if any(fields(p).get('pn')=='temple00' for p in fields(portals).values()):
        raise ValueError('Fire Temple entrance name already exists')
    entry = clone(fields(portals)['1'])
    for key,value in dict(pn='temple00', tm=114010000, tn='west02', x=2380, y=1035).items():
        put(entry,key,value)
    put(portals, str(max(map(int,fields(portals)))+1), entry)
    put(root['Map1'],'103010000',pack(border))
    for index, (qid, name, start, end, mobs, desc, intro, done, exp, money, pearls) in enumerate(QUESTS):
        conditions = obj(**{'mob':obj(**{str(i):obj(id=target,count=count,map=mapid) for i,(target,count,mapid) in enumerate(mobs)})}) if mobs else obj(npc=obj(**{'0':obj(id=end,say=obj())}))
        prerequisites = obj(lvmin=100)
        if index:
            put(prerequisites,'quest',obj(**{'0':obj(id=QUESTS[index-1][0],state=2)}))
        q = obj(info=obj(name=name,type='branch',desc=obj(**{'0':desc,'1':desc,'2':'火之寺的救援行动仍在继续。'})),
                npc=obj(**{'0':start,'1':end}), check=obj(**{'0':prerequisites,'1':conditions}),
                act=obj(**{'0':obj(),'1':obj(exp=exp,money=money,item=obj(**{'0':obj(id=16000016,count=pearls)}))}),
                say=obj(**{'0':obj(**{'0':intro}),'1':obj(**{'0':done,'stop':obj()})}))
        put(root['Quest'],str(qid),pack(q))
    data=amf.write(node)
    result=json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256']=hashlib.sha256(data).hexdigest()
    result.setdefault('projectOverlays',[]).append(MARKER)
    return data,result


def build():
    raw=(LIVE/'dat/GameData.dat').read_bytes()
    manifest=json.loads((LIVE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    data,manifest=patch(raw,manifest)
    (OUT/'dat').mkdir(parents=True,exist_ok=True)
    (OUT/'dat/GameData.dat').write_bytes(data)
    (OUT/'nya211-gamedata-authority.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('Gameplay candidate only; new art required before installation:',manifest['runtimeGameDataSha256'])


if __name__=='__main__':
    build()
