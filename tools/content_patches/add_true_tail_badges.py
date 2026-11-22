"""真一尾 .. 真十尾徽章: ten more badge stages after the 十尾徽章, each twice as strong as the one before.

The badge sits in the same slot and goes up the same way (the 徽章打造 menu), but its stages are paid with the surplus
尾兽徽章打造石: the stage 真N needs the stones of all ten kinds, N of each (真一尾 one of each, 真九尾 nine of each, ...).
The materials are checked by the server (see FakeFlashSession._stage_up_badge); the window still shows one stone and the
count N, so the badge's text says what else is needed.

  1410012 .. 1410021   真一尾 .. 真十尾徽章
  attributes           the 十尾徽章's, x2 for 真一尾, x4 for 真二尾, ... x1024 for 真十尾
  icon                 the N尾徽章's own icon with a soft gold border
  1410011.next         now 1410012 (it was 0), and huiZhangStageUp gets a row for each stage so the window offers it

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image, ImageChops, ImageFilter

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'true-tail-badges-v1'
TEN_TAILS = 1_410_011
FIRST_TRUE = TEN_TAILS + 1
STAGES = 10
DISPLAYED_STONE = 13_200_009           # the window shows this stone (the 十尾徽章打造石) and how many of each are needed
NUMERALS = '一二三四五六七八九十'
GOLD, GLOW = (255, 206, 72), (255, 228, 140)


def item_key(item_id: int) -> str:
    return f'0{item_id}'


def true_id(stage: int) -> int:
    return TEN_TAILS + stage


def scaled_attributes(text: str, multiplier: int) -> str:
    return ';'.join(f'{name}:{int(value) * multiplier}' for name, value in (pair.split(':') for pair in text.split(';')))


def gold_framed(icon: Image.Image) -> Image.Image:
    """The badge with a soft gold line around its outline and a faint glow outside it."""
    icon = icon.convert('RGBA')
    alpha = icon.getchannel('A')
    inner = alpha.filter(ImageFilter.MaxFilter(3))
    outer = alpha.filter(ImageFilter.MaxFilter(5))
    line = ImageChops.subtract(inner, alpha).point(lambda value: min(235, value))
    glow = ImageChops.subtract(outer, inner).filter(ImageFilter.GaussianBlur(0.6)).point(lambda value: value * 4 // 10)
    result = Image.new('RGBA', icon.size)
    result.alpha_composite(Image.merge('RGBA', (*Image.new('RGB', icon.size, GLOW).split(), glow)))
    result.alpha_composite(Image.merge('RGBA', (*Image.new('RGB', icon.size, GOLD).split(), line)))
    result.alpha_composite(icon)
    return result


def badge_icon(item_id: int) -> Image.Image:
    drawing = art.art_from_swf((LIVE / f'swf/ZhuangBei/ZhuangBei_{item_key(item_id)}_info.swf').read_bytes())
    return list(drawing.values())[0].convert('RGBA')


def names_for(stage: int, original: dict) -> dict:
    tail = NUMERALS[stage - 1]
    if stage < STAGES:
        upgrade = f'进阶到真{NUMERALS[stage]}尾需要1~10尾徽章打造石各{stage + 1}个。'
    else:
        upgrade = '已是最高阶。'
    text = f'{tail}尾尾兽查克拉淬炼出的真正勋章，金光流转，属性是上一阶的两倍。{upgrade}'
    return dict(name=f'真{tail}尾徽章', desc=text, detaildesc=text)


def add_items(root) -> dict:
    zhuang_bei = root['ZhuangBei']
    names_table = unpack(fields(root['String'])['ZhuangBei'])
    ten_tails = story.clone(unpack(fields(zhuang_bei)[item_key(TEN_TAILS)]))
    swfs, new_names = {}, {}
    for stage in range(1, STAGES + 1):
        new_id = true_id(stage)
        if item_key(new_id) in fields(zhuang_bei):
            raise ValueError('Equipment id already used')
        record = story.clone(ten_tails)
        info = fields(record)['info']
        swf_name = f'ZhuangBei_{item_key(new_id)}_info'
        put(info, 'icon', obj(value=obj(className=f'{swf_name}_icon', swfName=swf_name), origin=obj(x=17, y=17),
                              size=obj(height=34, width=34)))
        put(info, 'addAttr', scaled_attributes(fields(info)['addAttr'], 2 ** stage))
        put(info, 'next', new_id + 1 if stage < STAGES else 0)
        put(zhuang_bei, item_key(new_id), story.pack(record))
        new_names[str(new_id)] = names_for(stage, fields(fields(names_table)[str(TEN_TAILS)]))
        swfs[f'swf/ZhuangBei/{swf_name}.swf'] = art.single_swf(gold_framed(badge_icon(1_410_001 + stage)), f'{swf_name}_icon')
    ten_record = unpack(fields(zhuang_bei)[item_key(TEN_TAILS)])
    put(fields(ten_record)['info'], 'next', FIRST_TRUE)
    put(zhuang_bei, item_key(TEN_TAILS), story.pack(ten_record))
    story.add_names(root, 'ZhuangBei', new_names)
    return swfs


def add_stage_up_rows(root) -> None:
    equip_system = unpack(fields(root['Etc'])['EquipSystem'])
    rows = fields(equip_system)['huiZhangStageUp']
    for index in range(STAGES):
        put(rows, str(TEN_TAILS + index), obj(needItemId=DISPLAYED_STONE, needItemCnt=index + 1))
    put(root['Etc'], 'EquipSystem', story.pack(equip_system))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_items(root)
    add_stage_up_rows(root)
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
