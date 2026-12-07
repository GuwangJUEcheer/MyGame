"""The 白眼 page learns the second stage, 转生眼 (patch_byakugan_client.py added the page).

Three classes of the page are replaced in MainLib.swf by their new sources in client_src (compiled by FFDec, the Flex compiler is gone):
  ByakuganProcessor  the status packet carries a third number, the luck (祝福值); request 3 asks for the break-through
  ByakuganManager    keeps the luck
  ByakuganPanel      stage 2 shows the UISwf_BaiYan2 banner, the first button becomes 突破转生眼 once the 白眼 bar is full (and shows the luck), the second pours
                     叛忍精魄, later 六道精华

The state before this patch is kept once as MainLib.before-tenseigan.swf.bak and every run starts from it. Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import patch_byakugan_client as byakugan  # noqa: E402
from patch_byakugan_client import SWF, SOURCES, export_class, ffdec  # noqa: E402

byakugan.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'
CLASSES = (
    ('com.mxw.net.client.handlers.channel.ByakuganProcessor', 'scripts/com/mxw/net/client/handlers/channel/ByakuganProcessor.as'),
    ('com.mxw.uifl.controls.byakugan.ByakuganManager', 'scripts/com/mxw/uifl/controls/byakugan/ByakuganManager.as'),
    ('com.mxw.uifl.controls.byakugan.ByakuganPanel', 'scripts/com/mxw/uifl/controls/byakugan/ByakuganPanel.as'),
)


def patch(original: Path, work: Path) -> Path:
    current = original
    for number, (script, source) in enumerate(CLASSES):
        following = work / f'step-{number}.swf'
        ffdec('-replace', current, following, script, SOURCES / source)
        current = following
    return current


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-tenseigan.swf.bak')
    if apply and not backup.exists():
        shutil.copyfile(SWF, backup)
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'in.swf'
        shutil.copyfile(backup if backup.exists() else SWF, source)
        result = patch(source, work)
        check = export_class(result, CLASSES[2][0], work / 'check')
        if not any('UISwf_BaiYan2_Image' in line for line in check):
            raise ValueError('the new panel is not in the result')
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
