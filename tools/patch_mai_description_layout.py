"""The 八门 panel's gate description box no longer covers the 一键开启 button: it is moved to the right of the button (its right edge stays where
it was) and set in a smaller font.

MaiDescriptionLayout (tools/client_src/scripts/.../jingMai/MaiDescriptionLayout.as) is added to MainLib.swf as one more DoABC tag, and
JingMaiPanel.createMaiView calls MaiDescriptionLayout.fit(_maiDescTextArea) right after it sizes and places that box.
Unlike the older patches this one starts from the CURRENT MainLib.swf (the state before it is kept once as MainLib.before-mai-desc-layout.swf.bak),
so every patch made since stays.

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

SCRIPT = 'com.mxw.uifl.controls.jingMai.JingMaiPanel'
CLASS = 'JingMaiPanel'
METHOD = 'createMaiView'
MODULE = 'MaiDescriptionLayoutModule'
HELPER = 'QName(PackageNamespace("com.mxw.uifl.controls.jingMai"),"MaiDescriptionLayout")'
DESCRIPTION = 'getproperty QName(PrivateNamespace(null,"667"),"_maiDescTextArea")'
PLACE = 'callpropvoid QName(PackageNamespace(""),"setPosition"), 2'
FIT = 'callpropvoid QName(PackageNamespace(""),"fit"), 1'


def fit_description(block: list[str]) -> list[str]:
    """Right after the description box is placed, call MaiDescriptionLayout.fit(box)."""
    if any('MaiDescriptionLayout' in line for line in block):
        raise ValueError('The description box is already fitted')
    places = [index for index, line in enumerate(block) if line.strip() == PLACE and block[index + 2].strip() == DESCRIPTION]
    if len(places) != 1:
        raise ValueError(f'expected one placement of the description box, found {len(places)}')
    after = places[0] + 1
    return block[:after] + [f'getlex {HELPER}', 'getlocal0', DESCRIPTION, FIT] + block[after:]


def compile_module(work: Path) -> bytes:
    sources = work / 'sources'
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.uifl.controls.jingMai.MaiDescriptionLayout;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [MaiDescriptionLayout];\n   }}\n}}\n',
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
        lines = export_class(with_class, SCRIPT, work / 'panel')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, fit_description(method_block(lines, METHOD)), work)
        if apply:
            backup = SWF.with_name('MainLib.before-mai-desc-layout.swf.bak')
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
