"""高手速成 (the elite-copy and 百炼忍传 sweep window) was shown only from VIP 6 and its tip said "(VIP10可用)".

CharactorInfoPane.setVipLevel now always shows the 高手速成 button (the 贵宾 button keeps its VIP 6 rule), and the window's tip no longer names VIP.
The server accepts the sweep requests from everyone (fake_flash_server.py, _handle_vip_elite_sweep / _handle_vip_pve_sweep).
The state before this patch is kept once as MainLib.before-sweep-for-everyone.swf.bak and every run starts from it.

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

base.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'

PANE = 'com.mxw.uifl.controls.CharactorInfoPane'
MAIN = 'com.mxw.uifl.UIMain2'
PRIVATE = 'PrivateNamespace("com.mxw.uifl.controls:CharactorInfoPane")'
SET_VISIBILITY = 'setproperty QName(PackageNamespace(""),"vipBtnVisible")'
SHOW_SWEEP_BUTTON = [
    'getlocal0',
    f'getproperty QName({PRIVATE},"_gaoShouBtn")',
    'pushtrue',
    'setproperty QName(PackageNamespace(""),"visible")',
]
OLD_TIP = '(VIP10可用)'


def always_show_sweep_button(block: list[str]) -> list[str]:
    at = block.index(SET_VISIBILITY) + 1
    return block[:at] + SHOW_SWEEP_BUTTON + block[at:]


def tip_without_vip(block: list[str]) -> list[str]:
    changed = [line.replace(OLD_TIP, '') if OLD_TIP in line else line for line in block]
    if changed == block:
        raise ValueError('the tip was not found')
    return changed


def replace(source: Path, script: str, class_name: str, method: str, edit, work: Path) -> Path:
    abc = next(blob for blob in abc_blobs(source.read_bytes()) if class_method_bodies(blob, class_name))
    index = class_method_bodies(abc, class_name)[method]
    block = edit(method_block(export_class(source, script, work / f'{class_name}-{method}'), method))
    target = work / f'{class_name}-{method}.swf'
    replace_body(source, target, script, index, block, work)
    return target


def patch(original: bytes, work: Path) -> bytes:
    source = work / 'in.swf'
    source.write_bytes(original)
    step = replace(source, PANE, 'CharactorInfoPane', 'setVipLevel', always_show_sweep_button, work)
    step = replace(step, MAIN, 'UIMain2', 'showVipSweepWindow', tip_without_vip, work)
    return step.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name(f'{SWF.stem}.before-sweep-for-everyone.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        patched = patch(original, Path(temp))
    if apply:
        if not backup.exists():
            backup.write_bytes(original)
        SWF.write_bytes(patched)
    print(SWF.name, 'patched' if apply else 'validated')


if __name__ == '__main__':
    main()
