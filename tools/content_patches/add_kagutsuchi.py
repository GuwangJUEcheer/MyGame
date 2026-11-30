"""加具土命: a new 奥义禁术 after 天照, with its skill book (item 6000135).

  須佐能乎 shows up, draws a fire bow and looses an arrow wrapped in black flame; the target burns in black flames, sealed and losing
  blood every second. It is 天照 made stronger, and it needs the full 须佐 (写轮眼 stage 8) to learn:

                 天照                          加具土命
    level        60                            80
    写轮眼       stage 5                       stage 8
    blood lost   4% + 0.2% per level, 6 s      6% + 0.3% per level, 8 s
    cooldown     240                           300
    chakra       20 per level                  30 per level

The skill is a copy of 天照 (the server's tian_zhao effect does the sealing and the burning); the caster's picture (須佐 drawing the bow)
and the target's (black flames) are painted by an image model (tools/client_src/art/susanoo_archer and black_fire). The book joins the
奥义禁书 the server protects from the auto-sale and drops from world and elite-copy bosses at 1%.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'kagutsuchi-forbidden-jutsu-v1'
ART = Path(__file__).resolve().parents[1] / 'client_src/art'
SKILL_ID, SOURCE_SKILL_ID = 3206, 3205
BOOK_ID, SOURCE_BOOK_ID = 6_000_135, 6_000_058
SKILL_KEY, SOURCE_SKILL_KEY = f'{SKILL_ID:07d}', f'{SOURCE_SKILL_ID:07d}'
BOOK_KEY, SOURCE_BOOK_KEY = f'0{BOOK_ID}', f'0{SOURCE_BOOK_ID}'
CASTER_SIZE, CASTER_ANCHOR = 700, (0.5, 0.9)
TARGET_SIZE, TARGET_ANCHOR = 520, (0.5, 0.93)
CASTER_DELAY, TARGET_DELAY = 120, 120
BOOK_PRICE = 200_000
SKILL_TEXT = ('究极奥义禁术，须佐能乎现身，拉开火弓射出缠绕黑炎的箭，被射中的人被黑炎吞没。\r\n'
              '忍术作用：使对手一段时间内处于封印状态并持续掉血（对BOSS无效）。\r\n'
              '持续时间：每提高一层，增加每次损失血量valueLevel%。')
BOOK_TEXT = '写轮眼究极奥义禁术，使用后可习得《加具土命》'


def pictures(directory: str, size: int) -> list[Image.Image]:
    paths = sorted((ART / directory).glob('frame-*.png'))
    if not paths:
        raise ValueError(f'no frames in {directory}')
    return [Image.open(path).convert('RGBA').resize((size, size), Image.Resampling.LANCZOS) for path in paths]


def frame_rows(template, bundle: str, frames: list[Image.Image], size: int, anchor: tuple[float, float], delay: int):
    """The skill's frame records, each a copy of `template` pointing at its own picture."""
    rows, made = {}, {}
    for index, picture in enumerate(frames):
        name = f'{bundle}_{index}'
        row = story.clone(template)
        put(row, 'value', obj(swfName=bundle, className=name))
        put(row, 'origin', obj(x=round(size * anchor[0]), y=round(size * anchor[1])))
        put(row, 'delay', delay)
        rows[str(index)] = row
        made[name] = picture
    return obj(**rows), made


def new_skill_record(table) -> tuple:
    record = story.clone(fields(table)[SOURCE_SKILL_KEY])
    swfs = {}
    caster_bundle, target_bundle = f'Skill_000_skill_{SKILL_KEY}_effect', f'Skill_000_skill_{SKILL_KEY}_hit_0'
    caster_template = fields(fields(record)['effect'])['0']
    caster_rows, caster_made = frame_rows(caster_template, caster_bundle, pictures('susanoo_archer', CASTER_SIZE), CASTER_SIZE, CASTER_ANCHOR, CASTER_DELAY)
    put(record, 'effect', caster_rows)
    target_template = fields(fields(fields(record)['hit'])['0'])['0']
    target_rows, target_made = frame_rows(target_template, target_bundle, pictures('black_fire', TARGET_SIZE), TARGET_SIZE, TARGET_ANCHOR, TARGET_DELAY)
    put(fields(record)['hit'], '0', target_rows)
    info = fields(record)['info']
    put(fields(info)['desc'], 'name', '加具土命,须佐射出黑炎之箭,封印+每秒掉血')
    put(fields(info)['desc'], 'range', 3)
    put(fields(info)['cool_down'], 'cdBase', 300)
    opening = fields(info)['open']
    put(opening, 'reqLevel', 80)
    put(opening, 'reqBook', str(BOOK_ID))
    put(opening, 'reqXielunyan', 8)
    effect = fields(fields(info)['type_attack'])['effect']
    for key, value in dict(valueBase=6, valueLevel=0.3, timeBase=8000, value2Base=15).items():
        put(effect, key, value)
    put(info, 'consumeZqLevel', 30)
    swfs[f'swf/Skill/{caster_bundle}.swf'] = bundles.compile_swf(caster_bundle, caster_made)
    swfs[f'swf/Skill/{target_bundle}.swf'] = bundles.compile_swf(target_bundle, target_made)
    return record, swfs


def add_skill(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    if SKILL_KEY in fields(table):
        raise ValueError('Skill id already used')
    record, swfs = new_skill_record(table)
    put(table, SKILL_KEY, record)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {SKILL_KEY: dict(name='加具土命', desc=f'效果说明：{SKILL_TEXT}', gain='击杀野外BOSS有几率获得忍术秘籍')})
    return swfs


def add_book(root) -> None:
    books = fields(root['JiNengShu'])
    if BOOK_KEY in books:
        raise ValueError('Book id already used')
    record = story.clone(unpack(books[SOURCE_BOOK_KEY]))
    put(fields(record)['spec'], 'skillid', SKILL_ID)
    put(fields(record)['info'], 'price', BOOK_PRICE)
    put(fields(record)['info'], 'reqLevel', 80)
    put(root['JiNengShu'], BOOK_KEY, story.pack(record))
    story.add_names(root, 'JiNengShu', {str(BOOK_ID): dict(name='加具土命', desc=BOOK_TEXT)})


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_skill(root)
    add_book(root)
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
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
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
