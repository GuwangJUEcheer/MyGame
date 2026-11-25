"""Tooltips keep their size and scroll with the mouse wheel when they are taller than three quarters of the screen.

MToolTip.setLocation shrank a tall tooltip until it fitted the screen, so a 六道 piece with all its attributes was too small to read.
MToolTip is a shared base class that Main.swf carries itself, and Main.swf's copy is the one the game runs, so this patch edits Main.swf
(the MToolTip in MainLib.swf is never used). TipScroll (tools/client_src/scripts/.../tips/TipScroll.as, compiled with the Flex SDK)
is added to Main.swf as one more DoABC tag
and setLocation now only calls TipScroll.place(this, _container, STAGE_WIDTH, STAGE_HEIGHT): the tooltip is clipped to 75% of the
screen height, a slim bar on its right edge shows where in the text you are, and the mouse wheel moves it while the mouse is over the item.
The state before this patch is kept once as Main.before-tip-scroll.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import (  # noqa: E402
    FLEX, JAVA, PLAYER_GLOBAL, SOURCES, SWF, add_code_blocks, export_class, method_block, replace_body, run,
)
import patch_byakugan_client  # noqa: E402

MAIN = SWF.parent.parent / 'Main.swf'
SCRIPT = 'com.mxw.uifl.base.controls.MToolTip'
CLASS = 'MToolTip'
METHOD = 'setLocation'
MODULE = 'TipScrollModule'
HELPER = 'QName(PackageNamespace("com.mxw.uifl.base.controls.tips"),"TipScroll")'
CONFIG = 'getlex QName(PackageNamespace("com.mxw.common.gameCommon.config"),"Config")'
CONTAINER = 'getproperty QName(ProtectedNamespace("com.mxw.uifl.base.controls:MToolTip"),"_container")'
SCREEN_SIZE = [CONFIG, 'getproperty QName(PackageNamespace(""),"STAGE_WIDTH")',
               CONFIG, 'getproperty QName(PackageNamespace(""),"STAGE_HEIGHT")']
PLACE = 'callpropvoid QName(PackageNamespace(""),"place"), 4'
PLACE_BODY = ['getlocal0', 'pushscope', f'getlex {HELPER}', 'getlocal0', 'getlocal0', CONTAINER, *SCREEN_SIZE, PLACE, 'returnvoid']
STACK_DEPTH = 7


def hand_placing_to_tip_scroll(block: list[str]) -> list[str]:
    """Replace the body of setLocation with `TipScroll.place(this, _container, STAGE_WIDTH, STAGE_HEIGHT)`."""
    expected = [CONTAINER, SCREEN_SIZE[1], SCREEN_SIZE[3]]
    if any(line not in block for line in expected):
        raise ValueError('this is not MToolTip.setLocation')
    if block.count('code') != 1 or block.count('end ; code') != 1:
        raise ValueError('expected one code section')
    start, end = block.index('code'), block.index('end ; code')
    patched = block[:start + 1] + PLACE_BODY + block[end:]
    return [f'maxstack {STACK_DEPTH}' if line.startswith('maxstack ') else line for line in patched]


def compile_module(work: Path) -> bytes:
    sources = work / 'sources'
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.uifl.base.controls.tips.TipScroll;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [TipScroll];\n   }}\n}}\n',
        encoding='utf-8')
    run([JAVA, '-Dflexlib=' + str(FLEX / 'frameworks'), '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=',
         '-static-link-runtime-shared-libraries=true', '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = MAIN.with_name('Main.before-tip-scroll.swf.bak')
    original = backup.read_bytes() if backup.exists() else MAIN.read_bytes()
    patch_byakugan_client.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_class = work / 'with-class.swf'
        with_class.write_bytes(add_code_blocks(original, patch_byakugan_client.module_code_blocks(compile_module(work))))
        abc = next(blob for blob in abc_blobs(with_class.read_bytes()) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)[METHOD]
        lines = export_class(with_class, SCRIPT, work / 'tip')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, hand_placing_to_tip_scroll(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, MAIN)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
