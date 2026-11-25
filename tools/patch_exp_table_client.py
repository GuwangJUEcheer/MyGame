"""The client's experience bar knows the levels past 120: ExpTable hands them to ExtendedExp instead of repeating level 120's value.

ExpTable ends at level 120, so the bar's total stayed at that value for every level above it while the server asks 4% more per
level (EXP_BY_LEVEL). ExtendedExp (tools/client_src/scripts/com/mxw/data/ExtendedExp.as, compiled with the Flex SDK) is added to
MainLib.swf as one more DoABC tag, and the branch of ExpTable.getExpNeededForLevel for a level past the table now returns
ExtendedExp.beyond(level, last value). The state before this patch is kept once as MainLib.before-exp-table.swf.bak and every run starts from it.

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

SCRIPT = 'com.mxw.data.ExpTable'
CLASS = 'ExpTable'
METHOD = 'getExpNeededForLevel'
MODULE = 'ExtendedExpModule'
HELPER = 'QName(PackageNamespace("com.mxw.data"),"ExtendedExp")'
BEYOND = 'callproperty QName(PackageNamespace(""),"beyond"), 2'
LEVEL_ARGUMENT = 'getlocal1'
RETURN_LAST_ROW = ['getlex {table}', 'getlex {table}', 'getproperty QName(PackageNamespace(""),"length")', 'decrement']
STACK_DEPTH = 5


def hand_levels_past_the_table_to_extended_exp(block: list[str]) -> list[str]:
    """Replace `return exp[exp.length - 1]` with `return ExtendedExp.beyond(level, exp[exp.length - 1])`."""
    table = next((line.split('getlex ', 1)[1] for line in block if line.startswith('getlex ') and line.endswith('"exp")')), None)
    last_row = [line.format(table=table) for line in RETURN_LAST_ROW]
    starts = [n for n in range(len(block) - 5) if table and block[n:n + 4] == last_row]
    if len(starts) != 1 or not block[starts[0] + 4].startswith('getproperty MultinameL') or block[starts[0] + 5] != 'returnvalue':
        raise ValueError(f'expected one `return exp[exp.length - 1]`, found {len(starts)}')
    at = starts[0]
    patched = block[:at] + [f'getlex {HELPER}', LEVEL_ARGUMENT] + block[at:at + 5] + [BEYOND] + block[at + 5:]
    return [f'maxstack {STACK_DEPTH}' if line.startswith('maxstack ') else line for line in patched]


def compile_module(work: Path) -> bytes:
    sources = work / 'sources'
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.data.ExtendedExp;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n      public static const CLASSES:Array = [ExtendedExp];\n   }}\n}}\n',
        encoding='utf-8')
    run([JAVA, '-Dflexlib=' + str(FLEX / 'frameworks'), '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=',
         '-static-link-runtime-shared-libraries=true', '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-exp-table.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    patch_byakugan_client.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_class = work / 'with-class.swf'
        with_class.write_bytes(add_code_blocks(original, patch_byakugan_client.module_code_blocks(compile_module(work))))
        abc = next(blob for blob in abc_blobs(with_class.read_bytes()) if class_method_bodies(blob, CLASS, static=True))
        index = class_method_bodies(abc, CLASS, static=True)[METHOD]
        lines = export_class(with_class, SCRIPT, work / 'exp')
        patched = work / 'patched.swf'
        replace_body(with_class, patched, SCRIPT, index, hand_levels_past_the_table_to_extended_exp(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
