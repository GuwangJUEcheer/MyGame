"""Add the 仙人模式 page to the client: one more tab after 白眼 in the character window.

Same method as patch_byakugan_client.py (whose helpers it reuses): the new classes (SageProcessor, SageManager,
SagePanel, SageButton in tools/client_src/scripts) are compiled with the Flex SDK against the stubs and added to
MainLib.swf as one more DoABC tag, then three existing methods get a few lines each:

  ChannelClient.getProcessors      registers the SageProcessor (after the ByakuganProcessor)
  CharWindow2.createButtons        adds the 仙人 tab after the 白眼 tab (and drops the client's "暂未开启" placeholder tab)
  CharWindow2.createBingQiPanel    shows the SagePanel for that tab (switch slot 3, after 白眼's slot 2)

Run with --apply to write. The state before this page is kept once as MainLib.before-sage-page.swf.bak and every run
starts from it, so the script can be re-run after the page's sources change.
"""
from pathlib import Path
import argparse
import base64
import re
import shutil
import struct
import sys
import tempfile
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import patch_byakugan_client as base  # noqa: E402
from patch_byakugan_client import (  # noqa: E402
    BUILTIN_PUSH, CHANNEL_CLIENT, CHAR_WINDOW, CURRENT_PANEL, DO_ABC, FLEX, JAVA, PANEL_FLAGS, PLAYER_GLOBAL, SOURCES, SWF,
    add_code_blocks, method_block, replace_body, run, single_index,
)
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_tsuchikage_model import read_swf  # noqa: E402

MODULE = 'SageModule'
CLASSES = [('com.mxw.net.client.handlers.channel', 'SageProcessor'), ('com.mxw.uifl.controls.sage', 'SageManager'),
           ('com.mxw.uifl.controls.sage', 'SageButton'), ('com.mxw.uifl.controls.sage', 'SagePanel')]
MANAGER = 'QName(PackageNamespace("com.mxw.uifl.controls.sage"),"SageManager")'
PROCESSOR = 'QName(PackageNamespace("com.mxw.net.client.handlers.channel"),"SageProcessor")'
PANEL_LABEL, MISS_LABEL = 'ofs0910', 'ofs0911'
PREVIOUS_KEY, KEY, NEW_SLOT = 'byakugan', 'sage', 3


BANNER = SOURCES / 'art/sage_banner.jpg'
BANNER_CLASS = '''package com.mxw.uifl.controls.sage
{
   import flash.utils.ByteArray;

   public class SageBannerArt
   {

      private static const ALPHABET:String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

      private static const DATA:String = "%s";

      public static function bytes() : ByteArray
      {
         var _loc1_:ByteArray = new ByteArray();
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc5_ < DATA.length)
         {
            _loc3_ = _loc3_ << 6 | ALPHABET.indexOf(DATA.charAt(_loc5_));
            _loc2_ += 6;
            if(_loc2_ >= 8)
            {
               _loc2_ -= 8;
               _loc4_ = _loc3_ >> _loc2_ & 255;
               _loc1_.writeByte(_loc4_);
            }
            _loc5_++;
         }
         return _loc1_;
      }
   }
}
'''


def write_banner_art(sources: Path) -> None:
    """The banner picture (a crop of Naruto's 仙人模式) goes into the SWF as base64, decoded when the page opens."""
    data = base64.b64encode(BANNER.read_bytes()).decode().rstrip('=')
    (sources / 'com/mxw/uifl/controls/sage/SageBannerArt.as').write_text(BANNER_CLASS % data, encoding='utf-8')


def compile_module(work: Path) -> bytes:
    """The SWF of the new classes, compiled against the stubs of the client classes."""
    stubs, sources = work / 'stubs', work / 'sources'
    shutil.copytree(SOURCES / 'stubs', stubs)
    shutil.copytree(SOURCES / 'scripts', sources)
    write_banner_art(sources)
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


def module_code_blocks(module_swf: bytes) -> list[tuple[int, bytes]]:
    _, tags = read_swf(module_swf)
    blocks = []
    for code, payload in tags:
        if code == DO_ABC:
            flags = payload[:4]
            abc = payload[payload.index(b'\0', 4) + 1:]
            blocks.append((code, flags + MODULE.encode() + b'\0' + abc))
    return blocks


def register_processor(block: list[str]) -> list[str]:
    anchor = single_index(block, 'getproperty QName(PrivateNamespace("com.mxw.net.client:ChannelClient"),"rouquanProcessor_")')
    added = ['getlocal1', f'getlex {PROCESSOR}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0', BUILTIN_PUSH]
    return block[:anchor + 2] + added + block[anchor + 2:]


def add_tab(block: list[str]) -> list[str]:
    """Right after the 白眼 tab's two pushes, add the 仙人 tab."""
    anchor = single_index(block, f'pushstring "{PREVIOUS_KEY}"')
    if block[anchor + 1] != BUILTIN_PUSH:
        raise ValueError('createButtons: the 白眼 tab is not where expected')
    added = ['getlocal1', 'pushstring "仙人"', BUILTIN_PUSH, 'getlocal0', PANEL_FLAGS, f'pushstring "{KEY}"', BUILTIN_PUSH]
    return remove_placeholder_tab(block[:anchor + 2] + added + block[anchor + 2:])


def remove_placeholder_tab(block: list[str]) -> list[str]:
    """The client's own 仙人模式 tab only says "暂未开启"; this page replaces it."""
    placeholder = ['getlocal1', 'pushstring "仙人模式"', BUILTIN_PUSH, 'getlocal0', PANEL_FLAGS, 'pushstring "xianRenMode"', BUILTIN_PUSH]
    start = single_index(block, 'pushstring "仙人模式"') - 1
    if block[start:start + len(placeholder)] != placeholder:
        raise ValueError('createButtons: the placeholder 仙人模式 tab is not where expected')
    return block[:start] + block[start + len(placeholder):]


def show_panel(block: list[str]) -> list[str]:
    return add_panel_case(block, PREVIOUS_KEY, KEY, NEW_SLOT, PANEL_LABEL, MISS_LABEL)


def add_panel_case(block: list[str], previous_key: str, key: str, slot: int, panel_label: str, miss_label_name: str) -> list[str]:
    """Add a `key` case after `previous_key`'s in the string-test chain, as one more slot of the lookupswitch (SageManager's panel)."""
    anchor = single_index(block, f'pushstring "{previous_key}"')
    test, hit_value, jump, miss_label, miss_value, done_label, kill, switch = block[anchor + 2:anchor + 10]
    if not (test.startswith('ifstrictne ') and hit_value == f'pushbyte {slot - 1}' and jump.startswith('jump ')
            and miss_label.endswith(':') and miss_value == 'pushbyte -1' and done_label.endswith(':') and kill == 'kill 2'
            and re.fullmatch(r'lookupswitch ofs\w+, \[(ofs\w+(, )?)+\]', switch)):
        raise ValueError('the string-test switch is not where expected')
    done = jump.split()[1]
    dispatch = [miss_label, f'pushstring "{key}"', 'getlocal2', f'ifstrictne {miss_label_name}', f'pushbyte {slot}',
                f'jump {done}', f'{miss_label_name}:', miss_value]
    end = block[len(block) - 1 - block[::-1].index('returnvoid') - 1].rstrip(':')
    case = [f'{panel_label}:', 'label', f'getlex {MANAGER}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0',
            'getproperty QName(PackageNamespace(""),"panel")', 'callpropvoid QName(PackageNamespace(""),"refresh"), 0',
            f'findproperty {CURRENT_PANEL}', f'getlex {MANAGER}', 'callproperty QName(PackageNamespace(""),"getInstance"), 0',
            'getproperty QName(PackageNamespace(""),"panel")', f'setproperty {CURRENT_PANEL}', f'jump {end}']
    edited = block[:anchor + 5] + dispatch + [done_label, kill, switch[:-1] + f', {panel_label}]'] + block[anchor + 10:]
    dispatch_start = next(n for n in range(len(edited) - 1) if edited[n] == 'getlocal1' and edited[n + 1] == 'setlocal2')
    return edited[:dispatch_start - 1] + case + edited[dispatch_start - 1:]


def add_hooks(source: Path, target: Path, work: Path) -> None:
    swf = source.read_bytes()
    bodies = {}
    for cls, script in (('CharWindow2', CHAR_WINDOW), ('ChannelClient', CHANNEL_CLIENT)):
        abc = next(blob for blob in abc_blobs(swf) if class_method_bodies(blob, cls))
        bodies[script] = class_method_bodies(abc, cls)
    window = base.export_class(source, CHAR_WINDOW, work / 'window')
    client = base.export_class(source, CHANNEL_CLIENT, work / 'client')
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
    backup = SWF.with_name('MainLib.before-sage-page.swf.bak')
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
