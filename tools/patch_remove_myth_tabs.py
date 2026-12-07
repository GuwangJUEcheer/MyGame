"""The 装备打造 window loses its 神话属性锻造 and 神话重置 tabs: 神话 equipment is gone (the server already refuses its actions).

MythTabRemover (tools/client_src/scripts/.../equip/MythTabRemover.as) is added to MainLib.swf as one more DoABC tag, and the end of
EquipStrengthWindow.filtrateTabBtn, which builds the tab list, now calls MythTabRemover.remove(tabBtnNameS, tabBtnWidthS).
Starts from the CURRENT MainLib.swf (the state before is kept once as MainLib.before-remove-myth-tabs.swf.bak), so every patch made since stays.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import re
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import (  # noqa: E402
    FLEX, JAVA, PLAYER_GLOBAL, SOURCES, SWF, add_code_blocks, export_class, method_block, replace_body, run,
)
import patch_byakugan_client  # noqa: E402

SCRIPT = 'com.mxw.uifl.controls.equip.EquipStrengthWindow'
CLASS = 'EquipStrengthWindow'
METHOD = 'filtrateTabBtn'
MODULE = 'MythTabRemoverModule'
HELPER = 'QName(PackageNamespace("com.mxw.uifl.controls.equip"),"MythTabRemover")'
REMOVE = 'callpropvoid QName(PackageNamespace(""),"remove"), 2'
FIELD = re.compile(r'getproperty (QName\(PrivateNamespace\([^)]*\),"(tabBtnNameS|tabBtnWidthS)"\))')


def remove_myth_tabs(block: list[str]) -> list[str]:
    """Just before the method returns, call MythTabRemover.remove(this.tabBtnNameS, this.tabBtnWidthS)."""
    if any('MythTabRemover' in line for line in block):
        raise ValueError('The myth tabs are already removed')
    if block.count('returnvoid') != 1:
        raise ValueError(f'expected one returnvoid in {METHOD}, found {block.count("returnvoid")}')
    fields = {match.group(2): match.group(1) for line in block if (match := FIELD.search(line))}
    if set(fields) != {'tabBtnNameS', 'tabBtnWidthS'}:
        raise ValueError('the tab name and width lists were not found in the method')
    end = block.index('returnvoid')
    call = [f'getlex {HELPER}', 'getlocal0', f'getproperty {fields["tabBtnNameS"]}',
            'getlocal0', f'getproperty {fields["tabBtnWidthS"]}', REMOVE]
    return block[:end] + call + block[end:]


def compile_module(work: Path) -> bytes:
    sources = work / 'sources'
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.uifl.controls.equip.MythTabRemover;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [MythTabRemover];\n   }}\n}}\n',
        encoding='utf-8')
    run([JAVA, '-Dflexlib=' + str(FLEX / 'frameworks'), '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=',
         '-static-link-runtime-shared-libraries=true', '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    original = SWF.read_bytes()
    patch_byakugan_client.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_class = work / 'with-class.swf'
        with_class.write_bytes(add_code_blocks(original, patch_byakugan_client.module_code_blocks(compile_module(work))))
        abc = next(blob for blob in abc_blobs(with_class.read_bytes()) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)[METHOD]
        lines = export_class(with_class, SCRIPT, work / 'window')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, remove_myth_tabs(method_block(lines, METHOD)), work)
        if apply:
            backup = SWF.with_name('MainLib.before-remove-myth-tabs.swf.bak')
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
