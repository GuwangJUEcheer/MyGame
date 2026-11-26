"""The 忍术 window gets a 一键升级 button: every ninjutsu that meets its upgrade conditions is upgraded at once.

UpgradeAllSkills (tools/client_src/scripts/.../skill/UpgradeAllSkills.as, compiled with the Flex SDK against the stubs of the client
classes it calls) is added to MainLib.swf as one more DoABC tag, and the end of SkillWindow.init, which builds the window, now also
calls UpgradeAllSkills.attach(this). The button sends the client's own single-skill upgrade request for each ninjutsu that can be
upgraded, so the server takes each one's gold exactly as for a click on its own 升级.
The state before this patch is kept once as MainLib.before-skill-upgrade-all.swf.bak and every run starts from it.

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

SCRIPT = 'com.mxw.uifl.controls.skill.SkillWindow'
CLASS = 'SkillWindow'
METHOD = 'init'
MODULE = 'UpgradeAllSkillsModule'
HELPER = 'QName(PackageNamespace("com.mxw.uifl.controls.skill"),"UpgradeAllSkills")'
ATTACH = 'callpropvoid QName(PackageNamespace(""),"attach"), 1'


def attach_button(block: list[str]) -> list[str]:
    """Just before the method returns, call UpgradeAllSkills.attach(this)."""
    if block.count('returnvoid') != 1:
        raise ValueError(f'expected one returnvoid in SkillWindow.init, found {block.count("returnvoid")}')
    end = block.index('returnvoid')
    return block[:end] + [f'getlex {HELPER}', 'getlocal0', ATTACH] + block[end:]


def compile_module(work: Path) -> bytes:
    stubs, sources = work / 'stubs', work / 'sources'
    shutil.copytree(SOURCES / 'stubs', stubs)
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.uifl.controls.skill.UpgradeAllSkills;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [UpgradeAllSkills];\n   }}\n}}\n',
        encoding='utf-8')
    flex = ['-Dflexlib=' + str(FLEX / 'frameworks')]
    run([JAVA, *flex, '-jar', FLEX / 'lib/compc.jar', '-load-config=', '-source-path', stubs, '-include-sources', stubs,
         f'-external-library-path={PLAYER_GLOBAL}', '-output', work / 'stubs.swc'])
    run([JAVA, *flex, '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=', '-static-link-runtime-shared-libraries=true',
         '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}', f'-external-library-path+={work / "stubs.swc"}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-skill-upgrade-all.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    patch_byakugan_client.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_class = work / 'with-class.swf'
        with_class.write_bytes(add_code_blocks(original, patch_byakugan_client.module_code_blocks(compile_module(work))))
        abc = next(blob for blob in abc_blobs(with_class.read_bytes()) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)[METHOD]
        lines = export_class(with_class, SCRIPT, work / 'skill')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, attach_button(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
