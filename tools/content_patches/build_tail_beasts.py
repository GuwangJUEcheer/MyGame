"""Build nine-tail fusion and Team 7 prize candidates, preserving live overlays.

Original One/Two-Tails animations are reused; Five/Six/Seven use model-painted
sprite sheets. Nothing is installed until --apply, after tests pass.
"""
from __future__ import annotations

import argparse
from datetime import datetime
import hashlib
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import zlib

from PIL import Image, ImageDraw, ImageFont

import amf3rt as amf
from build_iwagakure_art import art_from_swf, pack_swf, single_swf, swf_parts, symbols
from gen_gear_icons import encode_bitmap
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_tail_beasts import ART, ROOT

LIVE = ROOT / 'www/act_web_nya_208_isolated'
AUDIT = ROOT / 'output/tail-fusion-audit'
BASELINE = AUDIT / 'baseline'
CANDIDATE = AUDIT / 'candidate'
PRIZES = ((15029001, 50), (11010091, 800), (15040001, 5))
# selection, template, soul item, skill, skill source, Chinese name, model source
BEASTS = (
    (0, 405, 16000210, 127, 123, '一尾（守鹤）', 6000000),
    (1, 406, 16000211, 128, 122, '二尾（又旅）', 6000002),
    (4, 407, 16000212, 129, 124, '五尾（穆王）', 'kokuo'),
    (5, 408, 16000213, 130, 112, '六尾（犀犬）', 'saiken'),
    (6, 409, 16000214, 131, 113, '七尾（重明）', 'chomei'),
)
SKILL_NAMES = {127: '砂缚封印', 128: '幽蓝焰蚀', 129: '沸遁冲击', 130: '溶酸侵蚀', 131: '鳞粉迷障'}
SKILL_DESCRIPTIONS = {
    127: '【被动技能】攻击时有2%的几率使目标定身2秒。',
    128: '【被动技能】攻击时有2%的几率使目标中毒2秒。',
    129: '【被动技能】攻击时有2%的几率忽视目标100%防御，持续3秒。',
    130: '【被动技能】攻击时有2%的几率使目标防御降低20%，持续10秒。',
    131: '【被动技能】攻击时有2%的几率使目标闪避降低20%，持续10秒。',
}
CLASSES = ('com.mxw.uifl.controls.pet.PetManager', 'en_US$message_properties')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def clone(node):
    return amf.Parser(amf.write(node)).value()


def resource(relative, data):
    path = CANDIDATE / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def model_frames(root, source):
    """Return complete per-action poses anchored to the pet's ground origin."""
    if isinstance(source, int):
        mob = fields(unpack(fields(root['Mob'])[str(source)]))
        art = art_from_swf((LIVE / f'swf/Mob/Mob_{source}.swf').read_bytes())
        scale = .47 if source == 6000000 else .40
        result = {}
        for action, original in (('stand0', 'stand'), ('move', 'move'), ('attack', 'attack1'), ('jump', 'jump')):
            frames = []
            for _, row in sorted(fields(mob[original]).items(), key=lambda item: int(item[0])):
                row = fields(row)
                frame = art[fields(row['value'])['className']]
                frame = frame.resize((round(frame.width * scale), round(frame.height * scale)), Image.Resampling.LANCZOS)
                origin = fields(row['origin'])
                frames.append((frame, (round(origin['x'] * scale), round(origin['y'] * scale))))
            result[action] = frames
        return result
    sheet = Image.open(ART / 'originals' / f'{source}.png').convert('RGBA')
    if sheet.size != (1024, 1024) or sheet.getchannel('A').getextrema()[0] != 0:
        raise ValueError(f'Expected a native transparent 4x4 sprite sheet: {source}')
    result = {}
    for row, action in enumerate(('stand0', 'move', 'attack', 'jump')):
        frames = []
        for column in range(4):
            cell = sheet.crop((column * 256, row * 256, (column + 1) * 256, (row + 1) * 256))
            cell.putalpha(cell.getchannel('A').point(lambda v: 0 if v < 16 else v))
            box = cell.getchannel('A').point(lambda v: 255 if v >= 64 else 0).getbbox()
            if not box or box[2] - box[0] < 30 or box[3] - box[1] < 30:
                raise ValueError(f'Missing pose {source} {action} {column}')
            frames.append((cell.resize((320, 320), Image.Resampling.LANCZOS), (160, 280)))
        result[action] = frames
    return result


def pet_resource(root, template, source):
    """Reuse the existing animated BitmapData SWF wrapper with fully replaced art."""
    pet = clone(unpack(fields(root['Pet'])['00000401']))
    definition = fields(pet)
    old, new = 'Pet_00000401', f'Pet_{template:08d}'
    poses = model_frames(root, source)
    replacements = {}
    for action, sequence in poses.items():
        current = fields(definition[action])
        for position, (key, frame) in enumerate(sorted(current.items(), key=lambda item: int(item[0]))):
            frame = fields(frame)
            # Loop evenly; the original jump has one frame and uses the rising pose.
            image, origin = sequence[position * len(sequence) // len(current)]
            old_class = fields(frame['value'])['className']
            replacements[old_class] = image
            put(current[key], 'value', obj(swfName=new, className=old_class.replace(old, new)))
            put(current[key], 'origin', obj(x=origin[0], y=origin[1]))
    portrait = poses['stand0'][0][0].copy()
    portrait = portrait.crop(portrait.getchannel('A').getbbox())
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    icon = Image.new('RGBA', (62, 62))
    icon.alpha_composite(portrait, ((62 - portrait.width) // 2, (62 - portrait.height) // 2))
    replacements[old + '_info_portrait'] = icon
    put(fields(definition['info'])['portrait'], 'value', obj(swfName=new, className=new + '_info_portrait'))
    raw = (LIVE / f'swf/Pet/{old}.swf').read_bytes()
    header, tags = swf_parts(raw)
    exports = symbols(tags)
    if set(exports.values()) != set(replacements):
        raise ValueError('Not every original model bitmap has a replacement')
    rebuilt = []
    for code, payload in tags:
        if code in (6, 20, 21, 35, 36):
            character = struct.unpack_from('<H', payload)[0]
            code, payload = 36, encode_bitmap(36, character, replacements[exports[character]])
        elif code in (76, 82):
            payload = payload.replace(old.encode(), new.encode())  # identical string lengths
        rebuilt.append((code, payload))
    packed = pack_swf(raw, header, rebuilt)
    if set(art_from_swf(packed)) != {key.replace(old, new) for key in replacements}:
        raise ValueError('Compiled pet has unresolved bitmap exports')
    resource(f'swf/Pet/{new}.swf', packed)
    return pet, icon, poses


def build():
    raw = (BASELINE / 'GameData.dat').read_bytes()
    if (LIVE / 'dat/GameData.dat').read_bytes() != raw:
        raise ValueError('Live data changed since the baseline; rebuild from a reviewed baseline')
    # Keep the root object: fields returns a view of child objects, not a new AMF root.
    container = amf.Parser(raw).value()
    root = fields(container)
    strings = fields(root['String'])
    material_strings = unpack(strings['FuZhuWuPin'])
    pet_strings = unpack(strings['Pet'])
    skill_strings = unpack(strings['PetSkill'])
    pet_skills = unpack(fields(root['Skill'])['PetSkill'])
    previews = []
    for _, pet_id, soul_id, skill_id, skill_source, name, source in BEASTS:
        if (f'{pet_id:08d}' in fields(root['Pet']) or str(soul_id) in fields(root['FuZhuWuPin'])
                or str(skill_id) in fields(pet_skills)):
            raise ValueError(f'An added content ID is already occupied: {pet_id}/{soul_id}')
        pet, portrait, poses = pet_resource(root, pet_id, source)
        info = fields(fields(pet)['info'])
        put(fields(pet)['info'], 'name', name)
        put(info['evolution'], 'needItemId', soul_id)
        put(fields(fields(pet)['skills'])['default'], '0', obj(skillid=skill_id))
        put(root['Pet'], f'{pet_id:08d}', zlib.compress(amf.write(pet)))
        put(pet_strings, str(pet_id), obj(name=name))
        material = clone(unpack(fields(root['FuZhuWuPin'])['16000150']))
        icon = portrait.resize((34, 34), Image.Resampling.LANCZOS)
        material_name = f'FuZhuWuPin_{soul_id}_info'
        value = obj(swfName=material_name, className=material_name + '_icon')
        put(fields(fields(material)['info'])['icon'], 'value', value)
        put(root['FuZhuWuPin'], str(soul_id), zlib.compress(amf.write(material)))
        resource(f'swf/FuZhuWuPin/{material_name}.swf', single_swf(icon, material_name + '_icon'))
        put(material_strings, str(soul_id), obj(name=f'尾兽残魂({name[:2]})',
            desc=f'收集6000个可用于宠物融魂，获得{name}；需要卓越资质、总梦幻度70及3000万金币。', detaildesc='宠物融魂道具'))
        skill = clone(fields(pet_skills)[str(skill_source)])
        skill_name = f'Skill_PetSkill_{skill_id}'
        put(fields(skill)['icon'], 'value', obj(swfName=skill_name, className=skill_name + '_icon'))
        put(fields(fields(skill)['info'])['open'], 'reqBook', '0')
        put(fields(fields(skill)['info'])['type_attack'], 'trigger', obj(probBase=2, probLevel=0))
        put(pet_skills, str(skill_id), skill)
        source_string = fields(skill_strings)[str(skill_source)]
        skill_string = clone(source_string)
        put(skill_string, 'name', SKILL_NAMES[skill_id])
        put(skill_string, 'desc', SKILL_DESCRIPTIONS[skill_id])
        if skill_id == 127:
            put(skill_string, 'buffDesc', '目标定身，持续时间duration秒')
        elif skill_id == 129:
            put(skill_string, 'buffDesc', '忽视目标100%防御，持续时间duration秒')
        # The native tooltip builds numeric effects from GameData; preserve the supported description tokens.
        put(skill_strings, str(skill_id), skill_string)
        resource(f'swf/Skill/{skill_name}.swf', single_swf(icon, skill_name + '_icon'))
        previews.append((name, poses))
    # The old Nine-Tails template incorrectly gave the Eight-Tails skill (123),
    # while its native preview already displays 126. Align future fusions only.
    nine = unpack(fields(root['Pet'])['00000404'])
    put(fields(fields(nine)['skills'])['default'], '0', obj(skillid=126))
    put(root['Pet'], '00000404', zlib.compress(amf.write(nine)))
    put(root['String'], 'FuZhuWuPin', zlib.compress(amf.write(material_strings)))
    put(root['String'], 'Pet', zlib.compress(amf.write(pet_strings)))
    put(root['String'], 'PetSkill', zlib.compress(amf.write(skill_strings)))
    put(root['Skill'], 'PetSkill', zlib.compress(amf.write(pet_skills)))
    box = unpack(fields(root['LiBao'])['11010091'])
    pool = fields(fields(fields(box)['spec'])['params'])['items']
    souls = (16000210, 16000211, 16000150, 16000151, 16000212, 16000213, 16000214, 16000152, 16000178)
    put(pool, '0', amf.Obj('', [], [], [(str(i), obj(id=item, weight=100, count=1, bind=0)) for i, item in enumerate(souls)], True))
    put(root['LiBao'], '11010091', zlib.compress(amf.write(box)))
    libao_strings = unpack(strings['LiBao'])
    put(fields(libao_strings)['11010091'], 'desc', '开启后随机获得一尾至九尾的尾兽残魂之一，各尾兽残魂概率相同。')
    put(root['String'], 'LiBao', zlib.compress(amf.write(libao_strings)))
    fuben = unpack(fields(root['Etc'])['FuBen'])
    row = fields(fuben)['4']
    put(row, 'prize', amf.Obj('', [], [], [(str(i), obj(itemid=item, quantity=count)) for i, (item, count) in enumerate(PRIZES)], True))
    put(row, 'prizeDesc', '传说装备打造石×50、尾兽残魂宝箱×800、梦幻灵珠×5')
    put(root['Etc'], 'FuBen', zlib.compress(amf.write(fuben)))
    resource('dat/GameData.dat', amf.write(container))
    manifest = json.loads((BASELINE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    manifest['runtimeGameDataSha256'] = sha(amf.write(container))
    for overlay in ('team-seven-clear-prizes', 'all-nine-tail-beast-fusion-and-cultivation'):
        if overlay not in manifest['projectOverlays']:
            manifest['projectOverlays'].append(overlay)
    resource('nya211-gamedata-authority.json', (json.dumps(manifest, ensure_ascii=False, indent=2) + '\n').encode('utf-8'))
    preview(previews)
    return manifest['runtimeGameDataSha256']


def preview(rows):
    canvas = Image.new('RGB', (1050, len(rows) * 235), '#b8bdc3')
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype('C:/Windows/Fonts/msyh.ttc', 20)
    for row, (name, poses) in enumerate(rows):
        draw.text((15, row * 235 + 4), name + '  待机 / 移动 / 攻击 / 跳跃', fill='#151b25', font=font)
        for column, action in enumerate(('stand0', 'move', 'attack', 'jump')):
            image = poses[action][min(2, len(poses[action]) - 1)][0].copy()
            image.thumbnail((240, 190))
            canvas.paste(image, (column * 260 + (260 - image.width) // 2, row * 235 + 38 + (190 - image.height) // 2), image)
    canvas.save(AUDIT / 'new-tail-beasts-preview.jpg')


def compile_client(java, ffdec):
    original = LIVE / 'asset/MainLib.swf'
    if original.read_bytes() != (BASELINE / 'MainLib.swf').read_bytes():
        raise ValueError('Live client changed since baseline')
    scripts = AUDIT / 'client-build'
    command = [str(java), '-jar', str(ffdec)]
    subprocess.run(command + ['-selectclass', ','.join(CLASSES), '-export', 'script', str(scripts), str(original)], check=True)
    arguments = []
    for name in CLASSES:
        script = scripts / 'scripts' / Path(*name.split('.')).with_suffix('.as')
        text = script.read_text(encoding='utf-8-sig')
        changes = (
            [('[0,0,125,124,0,0,0,123,126]', '[127,128,125,124,129,130,131,123,126]'),
             ('[0,0,401,402,0,0,0,403,404]', '[405,406,401,402,407,408,409,403,404]')]
            if name == CLASSES[0] else
            [('一尾$0#二尾$0#三尾$1#四尾$1#五尾$0#六尾$0#七尾$0#八尾$1#九尾$1',
              '一尾$1#二尾$1#三尾$1#四尾$1#五尾$1#六尾$1#七尾$1#八尾$1#九尾$1'), ('七尾尾(重明)', '七尾(重明)')]
        )
        for old, new in changes:
            if text.count(old) != 1:
                raise ValueError('Unexpected client patch point: ' + old)
            text = text.replace(old, new, 1)
        script.write_text(text, encoding='utf-8')
        arguments.extend((name, str(script)))
    output = CANDIDATE / 'asset/MainLib.swf'
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(command + ['-replace', str(original), str(output)] + arguments, check=True)
    subprocess.run(command + ['-selectclass', ','.join(CLASSES), '-export', 'script', str(AUDIT / 'client-verification'), str(output)], check=True)
    manager = (AUDIT / 'client-verification/scripts/com/mxw/uifl/controls/pet/PetManager.as').read_text(encoding='utf-8-sig')
    language = (AUDIT / 'client-verification/scripts/en_US$message_properties.as').read_text(encoding='utf-8-sig')
    if '[405,406,401,402,407,408,409,403,404]' not in manager or '[127,128,125,124,129,130,131,123,126]' not in manager:
        raise ValueError('Compiled fusion mappings were not retained')
    if '一尾$1#二尾$1#三尾$1#四尾$1#五尾$1#六尾$1#七尾$1#八尾$1#九尾$1' not in language:
        raise ValueError('Compiled fusion buttons were not enabled')
    sys.path.insert(0, str(ROOT / 'tools'))
    from patch_money_drop_icons import patch_swf
    if patch_swf(output.read_bytes()) != output.read_bytes():
        raise ValueError('Prior money-icon patch lost')


def install():
    for relative in ('dat/GameData.dat', 'asset/MainLib.swf', 'nya211-gamedata-authority.json'):
        if (LIVE / relative).read_bytes() != (BASELINE / Path(relative).name).read_bytes():
            raise ValueError('Live assets changed since review: ' + relative)
    backup = ROOT / 'backups' / datetime.now().strftime('tail-beasts-and-team7-%Y%m%d-%H%M%S')
    backup.mkdir(parents=True, exist_ok=False)
    files = [(path, LIVE / path.relative_to(CANDIDATE)) for path in CANDIDATE.rglob('*') if path.is_file()]
    records = []
    for source, target in files:
        relative = target.relative_to(ROOT).as_posix()
        old = target.read_bytes() if target.exists() else None
        if old is not None:
            saved = backup / relative
            saved.parent.mkdir(parents=True, exist_ok=True)
            saved.write_bytes(old)
        records.append(dict(path=relative, existed=old is not None, before_sha256=sha(old) if old is not None else None, after_sha256=sha(source.read_bytes())))
    for relative in ('tools/fake_flash_server.py', 'tools/test_monster_rewards.py'):
        old = BASELINE / Path(relative).name
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(old, saved)
        records.append(dict(path=relative, existed=True, before_sha256=sha(old.read_bytes()), after_sha256=sha((ROOT / relative).read_bytes())))
    for source, target in sorted(files, key=lambda item: item[1].suffix in ('.dat', '.json')):
        target.parent.mkdir(parents=True, exist_ok=True)
        staged = target.with_suffix(target.suffix + '.tails.tmp')
        shutil.copy2(source, staged)
        staged.replace(target)
    (backup / 'files.json').write_text(json.dumps(records, indent=2), encoding='utf-8')
    rollback = '''param([switch]$Force)
$ErrorActionPreference = 'Stop'
$gameRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$records = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'files.json') -Raw | ConvertFrom-Json
foreach ($record in $records) {
    $target = [IO.Path]::GetFullPath((Join-Path $gameRoot $record.path))
    if (-not $target.StartsWith($gameRoot + [IO.Path]::DirectorySeparatorChar)) { throw 'Invalid rollback path' }
    if ((Test-Path -LiteralPath $target) -and -not $Force -and (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower() -ne $record.after_sha256) { throw "Newer changes exist: $target" }
    if ($record.existed -and (Get-FileHash -LiteralPath (Join-Path $PSScriptRoot $record.path) -Algorithm SHA256).Hash.ToLower() -ne $record.before_sha256) { throw 'Backup checksum mismatch' }
}
foreach ($record in $records) {
    $target = Join-Path $gameRoot $record.path
    if ($record.existed) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $record.path) -Destination $target -Force }
    elseif (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
}
Write-Output 'Tail beasts and Team 7 restored. Restart server and reopen client.'
'''
    (backup / 'restore.ps1').write_text(rollback, encoding='utf-8-sig')
    print('Backup:', backup)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--client-only', action='store_true')
    parser.add_argument('--apply', action='store_true')
    parser.add_argument('--java', type=Path)
    parser.add_argument('--ffdec', type=Path)
    args = parser.parse_args()
    if args.apply:
        install()
    elif args.client_only:
        compile_client(args.java, args.ffdec)
    else:
        print('Candidate GameData SHA256:', build())


if __name__ == '__main__':
    main()
