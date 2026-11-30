"""Redraws the 20 elemental jutsu (9503-9522) in the look of the game's own effects (glowing additive-blend light on black, painted by Seedream with the game's effects as references), big, ten frames with a burst, a white flash and a glow.

The skills, their damage, texts and owners are not touched; only each skill's picture record (frame count, anchor, timing) and its picture files.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_elemental_jutsu as plan
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from add_five_kage_skills import KageSkill, skill_record
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'elemental-jutsu-glow-v1'


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already enlarged')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs = {}
    for index, jutsu in enumerate(plan.JUTSU):
        skill_id, name, _ = plan.EFFECTS[jutsu.stem]
        key = f'{skill_id:07d}'
        if key not in fields(table):
            raise ValueError(f'{key} is not in the game yet')
        skill = KageSkill(skill_id, jutsu.stem, name, 'attack', 'feet' if jutsu.feet else 'body', plan.described(index, jutsu), debuff=jutsu.debuff)
        frames, origin = plan.frames_of(jutsu)
        bundle = f'Skill_000_skill_{key}_hit_0'
        put(table, key, skill_record(skill, root, bundle, len(frames), origin))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': frame for i, frame in enumerate(frames)})
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(shields.icon_image(frames[4]), f'Skill_000_skill_{key}_icon')
    put(root['Skill'], '000', story.pack(skills))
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
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB')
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

