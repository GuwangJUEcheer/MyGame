"""Teach the client's 写轮眼 window a 15th tab, 三大瞳术掌握, and show what it gives beyond the stage bars.

TongshuWindow builds its fourteen stage tabs by hand and several of its arrays and checks are sized for fourteen, so one more
tab takes a few small edits (each is a function below that refuses to run unless it finds exactly what it expects):

  createChildren     the eye images are made for fifteen stages (the new one wears 净眼's), the tab list gets a 15th button,
                     and barVisibleArr (which bars each tab shows) gets its 15th entry
  initView           the page counter counts fifteen
  updateBackground   the new tab keeps 净眼's background
  setExaltBtnEnbled  the stage-up button is shown up to stage 14 and "completed" is shown from stage 15 (it was 14)
  setTab             tells EyeMasteryPanel which tab is showing
Character.setXieLunYanState draws the eye look for stages up to 14 and the new stage keeps wearing 净眼's.
ChannelClient.getProcessors registers the EyeMasteryProcessor, which receives 闪避, 暴击 and the 精魄 eaten past the full bar.

EyeMasteryProcessor and EyeMasteryPanel (tools/client_src/scripts) are compiled with the Flex SDK against the stubs and added to
MainLib.swf as one more DoABC tag, as in patch_sage_client.py. The state before this patch is kept once as
MainLib.before-eye-mastery.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
import patch_byakugan_client as base  # noqa: E402
from patch_byakugan_client import (  # noqa: E402
    BUILTIN_PUSH, CHANNEL_CLIENT, FLEX, JAVA, PLAYER_GLOBAL, SOURCES, SWF, add_code_blocks, export_class, method_block,
    replace_body, run, single_index,
)

MODULE = 'EyeMasteryModule'
CLASSES = [('com.mxw.net.client.handlers.channel', 'EyeMasteryProcessor'), ('com.mxw.uifl.controls.jingMai', 'EyeMasteryPanel')]
PROCESSOR = 'QName(PackageNamespace("com.mxw.net.client.handlers.channel"),"EyeMasteryProcessor")'
PANEL = 'QName(PackageNamespace("com.mxw.uifl.controls.jingMai"),"EyeMasteryPanel")'
TONGSHU = 'com.mxw.uifl.controls.jingMai.TongshuWindow'
CHARACTER = 'com.mxw.roles.Character'
WINDOW = 'PrivateNamespace("com.mxw.uifl.controls.jingMai:TongshuWindow")'

STAGES = 15
LAST_LOOK_STAGE = 14               # the client has eye look swfs up to 净眼
LAST_EYE_IMAGE = 12                # Tongshu's eye12 is 净眼's picture
LAST_BACKGROUND = 11               # updateBackground's index for 净眼
TAB_NAME = '三大瞳术掌握'
BARS_SHOWN_BY_THE_NEW_TAB = 9


def replace_line(block: list[str], old: str, new: str) -> list[str]:
    at = single_index(block, old)
    return block[:at] + [new] + block[at + 1:]


def insert_after(block: list[str], anchor: str, lines: list[str]) -> list[str]:
    at = single_index(block, anchor)
    return block[:at + 1] + lines + block[at + 1:]


def insert_before_return(block: list[str], lines: list[str]) -> list[str]:
    at = single_index(block, 'returnvoid')
    return block[:at] + lines + block[at:]


def clamp(getter: str, setter: str, top: int, label: str) -> list[str]:
    """`if (value > top) value = top` for the local named by the getter/setter lines."""
    return [getter, f'pushbyte {top}', f'ifngt {label}', f'pushbyte {top}', setter, f'{label}:']


def raise_maxstack(block: list[str], old: int, new: int) -> list[str]:
    return replace_line(block, f'maxstack {old}', f'maxstack {new}')


# --- TongshuWindow -------------------------------------------------------------------------------------------------

def create_children(block: list[str]) -> list[str]:
    """Eye images for fifteen stages, a 15th tab button, and the 15th entry of barVisibleArr."""
    loop_test = next(n for n, line in enumerate(block) if line == 'pushbyte 15' and block[n - 1] == 'getlocal 12' and block[n + 1].startswith('iflt '))
    block = block[:loop_test] + [f'pushbyte {STAGES + 1}'] + block[loop_test + 1:]
    eye_index = next(n for n, line in enumerate(block) if line == 'setlocal 15' and block[n - 1] == 'convert_i')
    block = block[:eye_index + 1] + clamp('getlocal 15', 'setlocal 15', LAST_EYE_IMAGE, 'ofs9001') + block[eye_index + 1:]
    button_width = ['getlocal0', f'getproperty QName({WINDOW},"widthBtn")']
    add_button = [
        'findpropstrict QName(PackageNamespace(""),"MButtonF")', 'constructprop QName(PackageNamespace(""),"MButtonF"), 0',
        'dup', 'getlocal0', 'swap', *button_width, f'pushstring "{TAB_NAME}"',
        f'callpropvoid QName({WINDOW},"setPositionBtnInBox"), 3', f'newarray {STAGES}',
    ]
    at = single_index(block, 'newarray 14')
    block = block[:at] + add_button + block[at + 1:]
    block = insert_before_return(block, ['getlocal0', f'getproperty QName({WINDOW},"barVisibleArr")',
                                         f'pushbyte {BARS_SHOWN_BY_THE_NEW_TAB}', BUILTIN_PUSH])
    return raise_maxstack(block, 15, 30)


def init_view(block: list[str]) -> list[str]:
    return replace_line(block, 'pushbyte 14', f'pushbyte {STAGES}')


def update_background(block: list[str]) -> list[str]:
    return insert_after(block, 'setlocal 4', clamp('getlocal 4', 'setlocal 4', LAST_BACKGROUND, 'ofs9003'))


def exalt_button(block: list[str]) -> list[str]:
    """The stage-up button goes on to the new tab; "completed" is for the last stage, now 15."""
    return replace_line(block, 'pushbyte 14', f'pushbyte {STAGES}')


def set_tab(block: list[str]) -> list[str]:
    tell_panel = ['getlex ' + PANEL, 'getlocal0', 'getlocal0', f'getproperty QName({WINDOW},"_index")',
                  'callpropvoid QName(PackageNamespace(""),"onTab"), 2']
    return raise_maxstack(insert_before_return(block, tell_panel), 3, 6)


# --- the rest ---------------------------------------------------------------------------------------------------------

def eye_look(block: list[str]) -> list[str]:
    """setXieLunYanState(stage): a stage above 14 is drawn as 14."""
    return insert_after(block, 'debug 1, "_loc3_", 2, 2626', clamp('getlocal1', 'setlocal1', LAST_LOOK_STAGE, 'ofs9002'))


def register_processor(block: list[str]) -> list[str]:
    anchor = single_index(block, 'getproperty QName(PrivateNamespace("com.mxw.net.client:ChannelClient"),"rouquanProcessor_")')
    added = ['getlocal1', f'getlex {PROCESSOR}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0', BUILTIN_PUSH]
    return block[:anchor + 2] + added + block[anchor + 2:]


STEPS = [
    (TONGSHU, 'TongshuWindow', 'createChildren', create_children),
    (TONGSHU, 'TongshuWindow', 'initView', init_view),
    (TONGSHU, 'TongshuWindow', 'updateBackground', update_background),
    (TONGSHU, 'TongshuWindow', 'setExaltBtnEnbled', exalt_button),
    (TONGSHU, 'TongshuWindow', 'setTab', set_tab),
    (CHARACTER, 'Character', 'setXieLunYanState', eye_look),
    (CHANNEL_CLIENT, 'ChannelClient', 'getProcessors', register_processor),
]


def compile_module(work: Path) -> bytes:
    """The SWF of the new classes, compiled against the stubs of the client classes."""
    stubs, sources = work / 'stubs', work / 'sources'
    shutil.copytree(SOURCES / 'stubs', stubs)
    shutil.copytree(SOURCES / 'scripts', sources)
    imports = ''.join(f'   import {package}.{name};\n' for package, name in CLASSES)
    names = ','.join(name for _, name in CLASSES)
    (sources / f'{MODULE}.as').write_text(
        f'package\n{{\n{imports}   import flash.display.Sprite;\n\n   public class {MODULE} extends Sprite\n   {{\n'
        f'      public static const CLASSES:Array = [{names}];\n   }}\n}}\n', encoding='utf-8')
    flex = ['-Dflexlib=' + str(FLEX / 'frameworks')]
    run([JAVA, *flex, '-jar', FLEX / 'lib/compc.jar', '-load-config=', '-source-path', stubs, '-include-sources', stubs,
         f'-external-library-path={PLAYER_GLOBAL}', '-output', work / 'stubs.swc'])
    run([JAVA, *flex, '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=', '-static-link-runtime-shared-libraries=true',
         '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}', f'-external-library-path+={work / "stubs.swc"}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


def hook(source: Path, target: Path, work: Path) -> None:
    swf = source.read_bytes()
    exported: dict[str, list[str]] = {}
    current = source
    for number, (script, class_name, method, edit) in enumerate(STEPS):
        if script not in exported:
            exported[script] = export_class(source, script, work / class_name)
        abc = next(blob for blob in abc_blobs(swf) if class_method_bodies(blob, class_name))
        following = work / f'hooked-{number}.swf'
        replace_body(current, following, script, class_method_bodies(abc, class_name)[method], edit(method_block(exported[script], method)), work)
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-eye-mastery.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    base.MODULE = MODULE
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_classes = work / 'with-classes.swf'
        with_classes.write_bytes(add_code_blocks(original, base.module_code_blocks(compile_module(work))))
        patched = work / 'patched.swf'
        hook(with_classes, patched, work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
