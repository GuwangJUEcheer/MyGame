"""Equipment tooltips list the 附加属性 in two columns, so a piece with ten of them (六道) is not a screen tall.

A new class (tools/client_src/scripts/.../tips/TipColumns.as, compiled with the Flex SDK) is added to MainLib.swf as one more
DoABC tag; MToolTipZhuangBei.createEqpTipSprite then passes the attribute text through TipColumns.pack just before it colours it
(slot 76, `plusAttrText`). pack leaves short lists, and lists with a line too wide for half the tooltip, as they were.
The original is kept once as MainLib.before-tip-columns.swf.bak and every run starts from it.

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

SCRIPT = 'com.mxw.uifl.base.controls.tips.MToolTipZhuangBei'
CLASS = 'MToolTipZhuangBei'
METHOD = 'createEqpTipSprite'
MODULE = 'TipColumnsModule'
HELPER = 'QName(PackageNamespace("com.mxw.uifl.base.controls.tips"),"TipColumns")'
PACK = 'callproperty QName(PackageNamespace(""),"pack"), 1'
PLUS_ATTR_SLOT = ['getscopeobject 1', 'getslot 76']
COLOUR_CALL = 'findpropstrict QName(PackageNamespace(""),"setTextColor")'


def pack_plus_attributes(block: list[str]) -> list[str]:
    """Wrap the attribute text handed to setTextColor (the one read from slot 76 after the loop) in TipColumns.pack."""
    anchors = [n for n in range(len(block) - 4)
               if block[n] == COLOUR_CALL and block[n + 1:n + 3] == PLUS_ATTR_SLOT and block[n + 3].startswith('getlex ')
               and 'EqpData' in block[n + 3]]
    if len(anchors) != 1:
        raise ValueError(f'expected one setTextColor(plusAttrText, ...), found {len(anchors)}')
    at = anchors[0] + 1
    return block[:at] + [f'getlex {HELPER}'] + block[at:at + 2] + [PACK] + block[at + 2:]


def compile_module(work: Path) -> bytes:
    sources = work / 'sources'
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.uifl.base.controls.tips.TipColumns;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [TipColumns];\n   }}\n}}\n',
        encoding='utf-8')
    run([JAVA, '-Dflexlib=' + str(FLEX / 'frameworks'), '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=',
         '-static-link-runtime-shared-libraries=true', '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-tip-columns.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    patch_byakugan_client.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_class = work / 'with-class.swf'
        with_class.write_bytes(add_code_blocks(original, patch_byakugan_client.module_code_blocks(compile_module(work))))
        abc = next(blob for blob in abc_blobs(with_class.read_bytes()) if class_method_bodies(blob, CLASS, static=True))
        index = class_method_bodies(abc, CLASS, static=True)[METHOD]
        lines = export_class(with_class, SCRIPT, work / 'tip')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, pack_plus_attributes(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
