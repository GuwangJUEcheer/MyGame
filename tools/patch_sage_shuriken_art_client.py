"""The 仙法螺旋手里剑 (shuriken stage 8) flies and hits with its own pictures, the other stages keep theirs.

ShoulijianSkillEffect draws every shuriken from skill 9200 (the ball in flight) and skill 0 (the hit). Two of its methods change, as P-code
(FFDec replaces just those method bodies):

  constructor   skillId = SLJ_EFFECT + 2 * (anqi_stage >= 8)       9200, or 9202 for the 仙法螺旋手里剑 (paint_sage_rasengan_effects.py)
  applyDamage   createHit(0) -> createHit(skillId * (skillId > 9200))   skill 0's hit for the old stages, 9202's dome for stage 8

The server tells the client stage 8 only while 仙人模式 is on (else 7), so the pictures follow the same rule as the damage.
The original is kept once as MainLib.before-sage-shuriken-art.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, replace_body, single_index  # noqa: E402

SCRIPT = 'com.mxw.skills.effects.ShoulijianSkillEffect'
CLASS = 'ShoulijianSkillEffect'
CONSTRUCTOR_BODY = 10_597          # the constructor has no trait name; its body index comes from the class's method table (applyDamage is 10,599)
STAGE_OF_THE_SAGE_SHURIKEN, STAGE_PICTURE_OFFSET, BASE_SKILL = 8, 2, 9200
SKILL_ID = 'QName(ProtectedNamespace("com.mxw.skills.effects:AbstractSkillEffect"),"skillId")'


def block_starting_at(lines: list[str], marker: str) -> list[str]:
    """The method from its `method` line to `end ; body`; `marker` is a line that only this method has."""
    inside = single_index(lines, marker)
    start = max(n for n in range(inside) if lines[n] == 'method')
    return lines[start:next(n for n in range(start, len(lines)) if lines[n] == 'end ; body') + 1]


def stage_dependent_skill_id(block: list[str]) -> list[str]:
    anchor = single_index(block, 'getproperty QName(PackageNamespace(""),"SLJ_EFFECT")')
    assert block[anchor + 1] == f'initproperty {SKILL_ID}'
    extra = ['getlocal1', 'getproperty QName(PackageNamespace(""),"anqi_stage")', f'pushbyte {STAGE_OF_THE_SAGE_SHURIKEN}',
             'greaterequals', 'convert_i', f'pushbyte {STAGE_PICTURE_OFFSET}', 'multiply', 'add', 'convert_i']
    return block[:anchor + 1] + extra + block[anchor + 1:]


def stage_dependent_hit(block: list[str]) -> list[str]:
    create_hit = single_index(block, 'findpropstrict QName(ProtectedNamespace("com.mxw.skills.effects:AbstractSkillEffect"),"createHit")')
    assert block[create_hit + 1] == 'pushbyte 0'
    skill_id = ['getlocal0', f'getproperty {SKILL_ID}']
    replacement = skill_id + skill_id + [f'pushshort {BASE_SKILL}', 'greaterthan', 'convert_i', 'multiply', 'convert_i']
    return block[:create_hit + 1] + replacement + block[create_hit + 2:]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-sage-shuriken-art.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
        apply_damage_body = class_method_bodies(abc, CLASS)['applyDamage']
        assert apply_damage_body == CONSTRUCTOR_BODY + 2, 'the constructor body index moved'
        lines = export_class(source, SCRIPT, work / 'effect')
        constructor = block_starting_at(lines, 'param QName(PackageNamespace("com.mxw.data"),"AnQiDamageInfo")')
        apply_damage = block_starting_at(lines, 'param QName(PackageNamespace("com.mxw.roles"),"AbstractLifeObject")')
        first, patched = work / 'first.swf', work / 'patched.swf'
        replace_body(source, first, SCRIPT, CONSTRUCTOR_BODY, stage_dependent_skill_id(constructor), work)
        replace_body(first, patched, SCRIPT, apply_damage_body, stage_dependent_hit(apply_damage), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
