"""Add the 白眼 page to the client, beside 写轮眼 and 轮回眼 in the character window.

Three new classes (tools/client_src/scripts) are compiled with the Flex SDK against compile-only
stubs of the client classes they use (tools/client_src/stubs); their code block is added to
MainLib.swf as one more DoABC tag. Three existing methods then get a few lines each (FFDec
replaces just their bodies from edited P-code):

  ChannelClient.getProcessors      registers the ByakuganProcessor
  CharWindow2.createButtons        adds the 白眼 tab to the third (eye) tab group
  CharWindow2.createBingQiPanel    shows the ByakuganPanel for that tab

Run with --apply to write. The original is kept once as MainLib.before-byakugan-page.swf.bak and every
run starts from it, so the script can be re-run after the page's sources change.
"""
from pathlib import Path
import argparse
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from gen_gear_icons import write_tags  # noqa: E402
from patch_tsuchikage_model import read_swf  # noqa: E402

JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
ROOT = Path(__file__).resolve().parents[1]
FFDEC = ROOT.parent / 'ffdec_25.1.3/ffdec-cli.jar'
FLEX = ROOT.parent / 'jishui2.2.3/tools/_flex_sdk'
PLAYER_GLOBAL = FLEX / 'frameworks/libs/player/27.0/playerglobal.swc'
SOURCES = Path(__file__).resolve().parent / 'client_src'
SWF = ROOT / 'www/act_web_nya_208_isolated/asset/MainLib.swf'
DO_ABC = 82
MODULE = 'ByakuganModule'

BUILTIN_PUSH = 'callpropvoid QName(Namespace("http://adobe.com/AS3/2006/builtin"),"push"), 1'
CHAR_WINDOW = 'com.mxw.uifl.controls.char.CharWindow2'
CHANNEL_CLIENT = 'com.mxw.net.client.ChannelClient'
PANEL_FLAGS = 'getproperty QName(PrivateNamespace("com.mxw.uifl.controls.char:CharWindow2"),"_panelFlags")'
CURRENT_PANEL = 'QName(ProtectedNamespace("com.mxw.uifl.controls.char:BaseCharWindow"),"_currentPanel")'
MANAGER = 'QName(PackageNamespace("com.mxw.uifl.controls.byakugan"),"ByakuganManager")'
PROCESSOR = 'QName(PackageNamespace("com.mxw.net.client.handlers.channel"),"ByakuganProcessor")'
PANEL_LABEL, MISS_LABEL = 'ofs0900', 'ofs0901'


def run(command: list[object]) -> None:
    subprocess.run([str(part) for part in command], check=True, capture_output=True)


# --- compiling the new classes -------------------------------------------------

def compile_module(work: Path) -> bytes:
    """The SWF of the three new classes, compiled against the stubs of the client classes."""
    stubs, sources = work / 'stubs', work / 'sources'
    shutil.copytree(SOURCES / 'stubs', stubs)
    shutil.copytree(SOURCES / 'scripts', sources)
    (sources / f'{MODULE}.as').write_text(
        'package\n{\n   import com.mxw.net.client.handlers.channel.ByakuganProcessor;\n'
        '   import com.mxw.uifl.controls.byakugan.ByakuganManager;\n'
        '   import com.mxw.uifl.controls.byakugan.ByakuganPanel;\n   import flash.display.Sprite;\n\n'
        f'   public class {MODULE} extends Sprite\n   {{\n'
        '      public static const CLASSES:Array = [ByakuganProcessor,ByakuganManager,ByakuganPanel];\n   }\n}\n',
        encoding='utf-8')
    flex = ['-Dflexlib=' + str(FLEX / 'frameworks')]
    run([JAVA, *flex, '-jar', FLEX / 'lib/compc.jar', '-load-config=', '-source-path', stubs, '-include-sources', stubs,
         f'-external-library-path={PLAYER_GLOBAL}', '-output', work / 'stubs.swc'])
    run([JAVA, *flex, '-jar', FLEX / 'lib/mxmlc.jar', '-load-config=', '-static-link-runtime-shared-libraries=true',
         '-target-player=11.1', f'-external-library-path={PLAYER_GLOBAL}', f'-external-library-path+={work / "stubs.swc"}',
         f'-source-path+={sources}', f'-output={work / "module.swf"}', sources / f'{MODULE}.as'])
    return (work / 'module.swf').read_bytes()


# --- adding its code block to MainLib ----------------------------------------------

def module_code_blocks(module_swf: bytes) -> list[tuple[int, bytes]]:
    """The module's DoABC tags, renamed so they read as ours in a listing."""
    _, tags = read_swf(module_swf)
    blocks = []
    for code, payload in tags:
        if code == DO_ABC:
            flags = payload[:4]
            abc = payload[payload.index(b'\0', 4) + 1:]
            blocks.append((code, flags + MODULE.encode() + b'\0' + abc))
    return blocks


def add_code_blocks(mainlib: bytes, blocks: list[tuple[int, bytes]]) -> bytes:
    header, tags = read_swf(mainlib)
    last_abc = max(index for index, (code, _) in enumerate(tags) if code == DO_ABC)
    tags[last_abc + 1:last_abc + 1] = blocks
    body = write_tags(header, tags)
    return b'CWS' + mainlib[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


# --- the three hooks, edited as P-code -----------------------------------------------

def ffdec(*arguments: object) -> None:
    run([JAVA, '-jar', FFDEC, *arguments])


def export_class(swf: Path, script: str, folder: Path) -> list[str]:
    ffdec('-selectclass', script, '-format', 'script:pcode', '-export', 'script', folder, swf)
    exported = folder / 'scripts' / (script.replace('.', '/') + '.pcode')
    return [line.strip() for line in exported.read_text(encoding='utf-8').splitlines()]


def method_block(lines: list[str], name: str) -> list[str]:
    """The lines from `method` to `end ; body` of the method with this name."""
    starts = [n for n, line in enumerate(lines) if line.startswith('trait method') and line.endswith(f',"{name}")')]
    if len(starts) != 1:
        raise ValueError(f'{name}: expected one method, found {len(starts)}')
    start = next(n for n in range(starts[0], len(lines)) if lines[n] == 'method')
    return lines[start:next(n for n in range(start, len(lines)) if lines[n] == 'end ; body') + 1]


def single_index(block: list[str], line: str) -> int:
    positions = [n for n, candidate in enumerate(block) if candidate == line]
    if len(positions) != 1:
        raise ValueError(f'expected one "{line}", found {len(positions)}')
    return positions[0]


def register_processor(block: list[str]) -> list[str]:
    anchor = single_index(block, 'getproperty QName(PrivateNamespace("com.mxw.net.client:ChannelClient"),"rouquanProcessor_")')
    added = ['getlocal1', f'getlex {PROCESSOR}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0', BUILTIN_PUSH]
    return block[:anchor + 2] + added + block[anchor + 2:]


def add_tab(block: list[str]) -> list[str]:
    """After the 轮回眼 tab (and the label its level check jumps over) add the 白眼 tab."""
    anchor = single_index(block, 'pushstring "lunHuiYan"')
    if not block[anchor + 2].endswith(':'):
        raise ValueError('createButtons: the eye tab group is not where expected')
    added = ['getlocal1', 'pushstring "白眼"', BUILTIN_PUSH, 'getlocal0', PANEL_FLAGS, 'pushstring "byakugan"', BUILTIN_PUSH]
    return block[:anchor + 3] + added + block[anchor + 3:]


def show_panel(block: list[str]) -> list[str]:
    """Add a `byakugan` case: the string maps to switch slot 2, which opens the panel.

    The compiled switch is a chain of string tests that leave a slot number for a lookupswitch:

        pushstring "lunHuiYan" / getlocal2 / ifstrictne MISS / pushbyte 1 / jump DONE
        MISS: pushbyte -1
        DONE: kill 2 / lookupswitch DEFAULT, [slot 0, slot 1]
    """
    anchor = single_index(block, 'pushstring "lunHuiYan"')
    test, hit_value, jump, miss_label, miss_value, done_label, kill, switch = block[anchor + 2:anchor + 10]
    if not (test.startswith('ifstrictne ') and hit_value == 'pushbyte 1' and jump.startswith('jump ')
            and miss_label.endswith(':')
            and miss_value == 'pushbyte -1' and done_label.endswith(':') and kill == 'kill 2'
            and re.fullmatch(r'lookupswitch ofs\w+, \[ofs\w+, ofs\w+\]', switch)):
        raise ValueError('createBingQiPanel: the switch is not where expected')
    done = jump.split()[1]
    dispatch = [miss_label, 'pushstring "byakugan"', 'getlocal2', f'ifstrictne {MISS_LABEL}', 'pushbyte 2',
                f'jump {done}', f'{MISS_LABEL}:', miss_value]
    end = block[len(block) - 1 - block[::-1].index('returnvoid') - 1].rstrip(':')
    case = [f'{PANEL_LABEL}:', 'label', f'getlex {MANAGER}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0',
            'getproperty QName(PackageNamespace(""),"panel")', 'callpropvoid QName(PackageNamespace(""),"refresh"), 0',
            f'findproperty {CURRENT_PANEL}', f'getlex {MANAGER}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0',
            'getproperty QName(PackageNamespace(""),"panel")', f'setproperty {CURRENT_PANEL}', f'jump {end}']
    edited = block[:anchor + 5] + dispatch + [done_label, kill, switch[:-1] + f', {PANEL_LABEL}]'] + block[anchor + 10:]
    dispatch_start = next(n for n in range(len(edited) - 1) if edited[n] == 'getlocal1' and edited[n + 1] == 'setlocal2')
    return edited[:dispatch_start - 1] + case + edited[dispatch_start - 1:]


def replace_body(source: Path, target: Path, script: str, index: int, block: list[str], work: Path) -> None:
    body = work / f'{script.rsplit(".", 1)[-1]}-{index}.pcode'
    body.write_text('\n'.join(block) + '\n', encoding='utf-8')
    ffdec('-replace', source, target, script, body, index)


def add_hooks(source: Path, target: Path, work: Path) -> None:
    """Edit the three methods; their body indexes come from the ABC itself."""
    swf = source.read_bytes()
    bodies = {}
    for cls, script in (('CharWindow2', CHAR_WINDOW), ('ChannelClient', CHANNEL_CLIENT)):
        abc = next(blob for blob in abc_blobs(swf) if class_method_bodies(blob, cls))
        bodies[script] = class_method_bodies(abc, cls)
    window = export_class(source, CHAR_WINDOW, work / 'window')
    client = export_class(source, CHANNEL_CLIENT, work / 'client')
    steps = [
        (CHANNEL_CLIENT, 'getProcessors', client, register_processor),
        (CHAR_WINDOW, 'createButtons', window, add_tab),
        (CHAR_WINDOW, 'createBingQiPanel', window, show_panel),
    ]
    current = source
    for number, (script, method, lines, edit) in enumerate(steps):
        following = work / f'hooked-{number}.swf'
        replace_body(current, following, script, bodies[script][method], edit(method_block(lines, method)), work)
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-byakugan-page.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        with_classes = work / 'with-classes.swf'
        with_classes.write_bytes(add_code_blocks(original, module_code_blocks(compile_module(work))))
        patched = work / 'patched.swf'
        add_hooks(with_classes, patched, work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
