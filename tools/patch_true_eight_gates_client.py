"""Teaches the client the sixth 八门 list, 真八门 (list 5; the server side is content_patches/add_true_eight_gates.py).

The client knew five lists and treated 仙八门 (list 4) as the last. Edited methods (FFDec p-code, each edit must match exactly once):
  JingMaiPanel (the overview refresh)       the 突破 button shows below list 5 instead of below list 4 (JingMaiSource.MAX_MAI is read as 5)
  JingMaiSource.getBaMenImage               list 5 draws the same dragon picture as list 4
  JingMaiSource.getMaiNames                 list 5 gets the gate names 真·开门 ... 真·死门 (it had none)
  Character.setMaiExploedCount              list 5 keeps the body aura of list 4 (the gates opened count on from 32)
  ThroughAllMaiWindow (createChildren, initView)   the 突破 window of list 4 -> 5 says 真•八门 instead of repeating the 仙•八门 text
The state before this patch is kept once as MainLib.before-true-eight-gates.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
import patch_byakugan_client as base  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body  # noqa: E402

base.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'    # the shared path points at a folder that has since moved

PANEL = 'com.mxw.uifl.controls.jingMai.JingMaiPanel'
SOURCE = 'com.mxw.uifl.controls.jingMai.JingMaiSource'
WINDOW = 'com.mxw.uifl.controls.jingMai.ThroughAllMaiWindow'
CHARACTER = 'com.mxw.roles.Character'

LANG = 'getlex QName(PackageNamespace("com.mxw.common.tools"),"LangUtil")'
GET = 'callproperty QName(PackageNamespace(""),"get"), 1'
GATE_NAMES = ('真·开门', '真·休门', '真·生门', '真·伤门', '真·杜门', '真·景门', '真·惊门', '真·死门')
TITLE = '开启真•八门'
LABEL_2 = '开启真•八门后仙•八门为你提升的属性将会继续保留'
LABEL_3 = '开通真•八门内穴道与每一门内穴道完整开通你将获得属性加成：'
NAME = '真•八门'
MIDDLE = "<br/><font color='#00ff00'>全部真•八门内穴道打通后，八门属性将大幅提升</font>"


def once(block: list[str], line: str) -> int:
    positions = [n for n, candidate in enumerate(block) if candidate == line]
    if len(positions) != 1:
        raise ValueError(f'expected one "{line}", found {len(positions)}')
    return positions[0]


def method_containing(lines: list[str], needle: str) -> str:
    where = once(lines, needle)
    start = max(n for n in range(where) if lines[n].startswith('trait method'))
    return lines[start].rsplit('"', 2)[-2]


def string_call(text: str) -> list[str]:
    return [f'pushstring "{text}"']


def panel_edit(block: list[str]) -> list[str]:
    at = once(block, 'getproperty QName(PackageNamespace(""),"MAX_MAI")')
    assert block[at - 1].startswith('getlex') and 'JingMaiSource' in block[at - 1]
    return block[:at - 1] + ['pushbyte 5'] + block[at + 1:]


def image_edit(block: list[str]) -> list[str]:
    at = next(n for n, line in enumerate(block) if line.startswith('lookupswitch'))
    head, labels = block[at].split('[')
    labels = labels.rstrip(']').split(', ')
    if len(labels) != 5:
        raise ValueError('expected five cases')
    return block[:at] + [f'{head}[{", ".join(labels + [labels[-1]])}]'] + block[at + 1:]


def names_edit(block: list[str]) -> list[str]:
    at = next(n for n, line in enumerate(block) if line.startswith('lookupswitch'))
    default = block[at].split()[1].rstrip(',')
    label = once(block, f'{default}:')
    if block[label + 1:label + 3] != ['label', 'newarray 0']:
        raise ValueError('the default of getMaiNames is not an empty array')
    zonglan = ['getlex QName(PackageNamespace("com.mxw.common.gameCommon.language"),"CN")', 'getproperty QName(PackageNamespace(""),"JINGMAI_SOURCE_ZONGLAN")']
    return block[:label + 2] + zonglan + [f'pushstring "{name}"' for name in GATE_NAMES] + ['newarray 9'] + block[label + 3:]


def aura_edit(block: list[str]) -> list[str]:
    positions = [n for n in range(len(block) - 1) if block[n] == 'pushbyte 4' and block[n + 1].startswith('ifne ')]
    if len(positions) != 1:
        raise ValueError(f'expected one list 4 test, found {len(positions)}')
    at = positions[0]
    return block[:at + 1] + [block[at + 1].replace('ifne', 'iflt', 1)] + block[at + 2:]


def drop_lang(block: list[str], keys: dict[str, str]) -> list[str]:
    """Each `getlex LangUtil / pushstring KEY / callproperty get` of the list becomes the literal string."""
    result, n = [], 0
    while n < len(block):
        if block[n] == LANG and n + 2 < len(block) and block[n + 1].startswith('pushstring "') and block[n + 2] == GET and block[n + 1][12:-1] in keys:
            result.append(f'pushstring "{keys[block[n + 1][12:-1]]}"')
            n += 3
        else:
            result.append(block[n])
            n += 1
    return result


def window_children_edit(block: list[str]) -> list[str]:
    """In front of the last (list 4 -> 仙) branch: a branch for list 4 with 真 texts and the pictures 4 and 5."""
    start = next(n for n, line in enumerate(block) if line == 'pushstring "THROUGHALLMAI_WINDOW_TITLE_4"') - 1
    while block[start] != 'findproperty QName(PackageNamespace(""),"title")':
        start -= 1
    entry = start - 1
    assert block[entry].endswith(':'), block[entry]
    end = next(n for n in range(start, len(block)) if block[n].endswith(':') and block[n].startswith('ofs'))
    branch = block[start:end]
    keys = {'THROUGHALLMAI_WINDOW_TITLE_4': TITLE, 'THROUGHALLMAI_WINDOW_XIAN_LABEL_2': LABEL_2, 'THROUGHALLMAI_WINDOW_XIAN_LABEL_3': LABEL_3}
    new = drop_lang(branch, keys)
    pictures = [n for n, line in enumerate(new) if line == 'pushbyte 3' or line == 'pushbyte 4']
    if len(pictures) != 2:
        raise ValueError('expected two picture numbers in the branch')
    new[pictures[0]], new[pictures[1]] = 'pushbyte 4', 'pushbyte 5'
    test = ['getlocal0', 'getproperty QName(PrivateNamespace("com.mxw.uifl.controls.jingMai:ThroughAllMaiWindow"),"_jingMaiSource")',
            'getproperty QName(PackageNamespace(""),"maiData")', 'getproperty QName(PackageNamespace(""),"listId")', 'pushbyte 4', 'ifne ofsT4rest']
    after_label = block[end]
    return block[:start] + test + new + [f'jump {after_label[:-1]}', 'ofsT4rest:'] + block[start:]


def window_view_edit(block: list[str]) -> list[str]:
    """In front of the last (仙) branch of initView: a branch for list 4 with 真 texts."""
    at = once(block, 'pushstring "THROUGHALLMAI_WINDOW_XIAN_BAMEN"') - 1
    assert block[at] == LANG and block[at - 1].endswith(':')
    end = next(n for n in range(at, len(block)) if block[n].endswith(':') and block[n].startswith('ofs'))
    branch = drop_lang(block[at:end], {'THROUGHALLMAI_WINDOW_XIAN_BAMEN': NAME, 'THROUGHALLMAI_WINDOW_MIDDLE_4': MIDDLE})
    test = ['getlocal2', 'pushbyte 4', 'ifne ofsV4rest']
    return block[:at] + test + branch + [f'jump {block[end][:-1]}', 'ofsV4rest:'] + block[at:]


STEPS = (
    (PANEL, None, 'getproperty QName(PackageNamespace(""),"MAX_MAI")', panel_edit),
    (SOURCE, 'getBaMenImage', None, image_edit),
    (SOURCE, 'getMaiNames', None, names_edit),
    (CHARACTER, 'setMaiExploedCount', None, aura_edit),
    (WINDOW, 'createChildren', None, window_children_edit),
    (WINDOW, 'initView', None, window_view_edit),
)


def patch(original: bytes, work: Path) -> bytes:
    current = work / 'step-0.swf'
    current.write_bytes(original)
    for number, (script, method, needle, edit) in enumerate(STEPS, start=1):
        cls = script.rsplit('.', 1)[-1]
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, cls))
        bodies = class_method_bodies(abc, cls)
        lines = export_class(current, script, work / f'export-{number}')
        name = method or method_containing(lines, needle)
        following = work / f'step-{number}.swf'
        replace_body(current, following, script, bodies[name], edit(method_block(lines, name)), work)
        current = following
    return current.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name(f'{SWF.stem}.before-true-eight-gates.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        patched = patch(original, Path(temp))
    if apply:
        if not backup.exists():
            backup.write_bytes(original)
        SWF.write_bytes(patched)
    print(SWF.name, 'patched' if apply else 'validated', len(patched))


if __name__ == '__main__':
    main()
