"""A new Boss 雷影·艾 from the unused Mob_2000024 model, and the three transform cards he drops.

  Mob 2100200        雷影·艾: the 雷影's stats and 雷遁 skills (a copy of 2100022), standing in the Mob_2000024 art.
                     The art has no frame data in GameData (Mob 2000024 is a stub), so each frame's origin is put at the
                     bottom centre of its picture and the hit box is taken from the standing pose.
  ZhuangBei 1210700  Q版宇智波斑变身卡     (Char_10000119)
  ZhuangBei 1210701  黄色小忍者变身卡       (Char_10000120)
  ZhuangBei 1210702  大号黄色小忍者变身卡   (Char_10000121)
  icons              each card's own icon, cut from its Char model

The Boss is placed in 大蛇丸秘密基地 and drops one of the cards by the server (see FakeFlashSession).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import character_art, fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'raikage-ay-and-cards-v1'

LIGHTNING_SHADOW = 2_100_022
RAIKAGE_AY = 2_100_200
MODEL = 'Mob_2000024'
BOSS_NAME = '雷影·艾'
ANIMATIONS = ('stand', 'move', 'jump', 'hit1', 'die1', 'attack1', 'attack2', 'attack3')
HEAD_HEIGHT_RATIO = 0.78          # how far up the standing body the head point sits (the 雷影 template: 86 of 111)
EFFECT_FRAME_RATIO = 1.6          # a picture this much wider/taller than the standing body is an effect, not the body

CARD_TEMPLATE = 1_210_517
CARDS = (
    # id, name, Char model
    (1_210_700, 'Q版宇智波斑变身卡', 10_000_119),
    (1_210_701, '黄色小忍者变身卡', 10_000_120),
    (1_210_702, '大号黄色小忍者变身卡', 10_000_121),
)
CARD_ATTRIBUTES = 'atk:3000;def:1000;avd:400;bsk:200;wlkspeed:65;maxhp:5000;maxmp:80'
ATTRIBUTE_LABELS = {'atk': '攻击', 'def': '防御', 'avd': '闪避', 'bsk': '暴击', 'wlkspeed': '移动速度', 'maxhp': '生命', 'maxmp': '魔法'}
ICON_SIZE = 34


def item_key(item_id: int) -> str:
    return f'0{item_id}'


def attribute_text(attributes: str) -> str:
    pairs = (pair.split(':') for pair in attributes.split(';'))
    return '、'.join(f'{ATTRIBUTE_LABELS[name]}+{value}' for name, value in pairs)


def card_description(name: str) -> str:
    return f'装备后外观变成{name[:-3]}。{attribute_text(CARD_ATTRIBUTES)}。击败大蛇丸秘密基地里出现的雷影·艾获得。'


# --- the Boss ---------------------------------------------------------------------------------------------------

def frame_images(art_by_class: dict, animation: str) -> list[Image.Image]:
    images, index = [], 0
    while f'{MODEL}_{animation}_{index}' in art_by_class:
        images.append(art_by_class[f'{MODEL}_{animation}_{index}'])
        index += 1
    if not images:
        raise ValueError(f'{MODEL} has no {animation} frames')
    return images


def frame_record(class_name: str, image: Image.Image, delay, stand: Image.Image):
    width, height = image.size
    stand_width, stand_height = stand.size
    is_effect = width > stand_width * EFFECT_FRAME_RATIO or height > stand_height * EFFECT_FRAME_RATIO
    body_width, body_height = (stand_width, stand_height) if is_effect else (width, height)
    origin_x, origin_y = width // 2, height
    return obj(
        value=obj(className=class_name, swfName=MODEL), origin=obj(x=origin_x, y=origin_y), delay=delay,
        lt=obj(x=-(body_width // 2), y=-body_height), rb=obj(x=body_width - body_width // 2, y=0),
        head=obj(x=0, y=-round(body_height * HEAD_HEIGHT_RATIO)),
    )


def raikage_boss(mobs, art_by_class: dict):
    record = story.clone(unpack(fields(mobs)[str(LIGHTNING_SHADOW)]))
    stand = frame_images(art_by_class, 'stand')[0]
    for animation in ANIMATIONS:
        template_frames = fields(fields(record)[animation])
        delay = fields(next(iter(template_frames.values())))['delay']
        frames = obj()
        for index, image in enumerate(frame_images(art_by_class, animation)):
            put(frames, str(index), frame_record(f'{MODEL}_{animation}_{index}', image, delay, stand))
        put(record, animation, frames)
    return record


# --- the cards --------------------------------------------------------------------------------------------------

def card_icon(char_art: dict, model: int) -> Image.Image:
    body = char_art[f'Char_{model}_stand_0_body']
    body = body.crop(body.getchannel('A').getbbox())
    body.thumbnail((ICON_SIZE - 2, ICON_SIZE - 2), Image.Resampling.LANCZOS)
    icon = Image.new('RGBA', (ICON_SIZE, ICON_SIZE))
    icon.alpha_composite(body, ((ICON_SIZE - body.width) // 2, (ICON_SIZE - body.height) // 2))
    return icon


def add_cards(root) -> dict:
    zhuang_bei = root['ZhuangBei']
    template = unpack(fields(zhuang_bei)[item_key(CARD_TEMPLATE)])
    names, swfs = {}, {}
    for item_id, name, model in CARDS:
        if item_key(item_id) in fields(zhuang_bei):
            raise ValueError(f'Equipment id {item_id} already used')
        record = story.clone(template)
        info = fields(record)['info']
        swf_name = f'ZhuangBei_{item_key(item_id)}_info'
        put(info, 'icon', obj(value=obj(className=f'{swf_name}_icon', swfName=swf_name), origin=obj(x=17, y=17),
                              size=obj(height=ICON_SIZE, width=ICON_SIZE)))
        put(info, 'face', model)
        put(info, 'addAttr', CARD_ATTRIBUTES)
        put(info, 'timeLimit', 0)
        put(zhuang_bei, item_key(item_id), story.pack(record))
        text = card_description(name)
        names[str(item_id)] = dict(name=name, desc=text, detaildesc=text)
        char_art = character_art((LIVE / f'swf/Char/Char_{model}.swf').read_bytes())
        swfs[f'swf/ZhuangBei/{swf_name}.swf'] = art.single_swf(card_icon(char_art, model), f'{swf_name}_icon')
    story.add_names(root, 'ZhuangBei', names)
    return swfs


# --- the patch --------------------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if str(RAIKAGE_AY) in fields(mobs):
        raise ValueError('Template id is already occupied')
    model_art = character_art((LIVE / f'swf/Mob/{MODEL}.swf').read_bytes())
    put(mobs, str(RAIKAGE_AY), story.pack(raikage_boss(mobs, model_art)))
    story.add_names(root, 'Mob', {RAIKAGE_AY: dict(name=BOSS_NAME)})
    swfs = add_cards(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
