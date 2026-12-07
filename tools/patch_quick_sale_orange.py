"""The one-click equipment sale window (QuickSaleWindow) also offers 橙品及以下 (orange and below).

Its quality drop-down is built from the resource string SHOP_QUICKSALE_COLORARR and mapped to aptitude numbers through `_colorArr`, which the constructor
builds as [1, 2, 3, 4] (purple was the last, patch_quick_sale_purple.py). Both get one more entry: the label "橙品及以下" and the value 5.
The server honours any maximum aptitude the client sends (equipment with gems set in it and anything above +20 is still kept).

  * MainLib.swf: the constructor's p-code (FFDec) builds [1, 2, 3, 4, 5]; the label string gets "橙品及以下" in its traditional and simplified forms
  * Main.swf holds the same label strings in its resource table and gets the same replacement

The state before this patch is kept once as <name>.before-quick-sale-orange.swf.bak and every run starts from it. Run with --apply to write.
"""
from pathlib import Path
import argparse
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import patch_byakugan_client as byakugan  # noqa: E402
import patch_quick_sale_level_180 as window  # noqa: E402
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, replace_body  # noqa: E402

byakugan.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'
OLD_COLOURS = ('1', '2', '3', '4')
NEW_COLOURS = (*OLD_COLOURS, '5')
OLD_LABELS = ('白品及以下,绿品及以下,蓝品及以下,紫品及以下', '白品及以下,綠品及以下,藍品及以下,紫品及以下')
NEW_LABELS = tuple(label + ',橙品及以下' for label in OLD_LABELS)


def label_pairs() -> list[tuple[bytes, bytes]]:
    return [(window.encode_u30(len(old.encode())) + old.encode(), window.encode_u30(len(new.encode())) + new.encode()) for old, new in zip(OLD_LABELS, NEW_LABELS)]


def with_orange(block: list[str]) -> list[str]:
    old = [f'pushbyte {value}' for value in OLD_COLOURS] + ['newarray 4']
    new = [f'pushbyte {value}' for value in NEW_COLOURS] + ['newarray 5']
    starts = [n for n in range(len(block) - len(old) + 1) if block[n:n + len(old)] == old]
    if len(starts) != 1:
        raise ValueError(f'expected one colour array, found {len(starts)}')
    return block[:starts[0]] + new + block[starts[0] + len(old):]


def patch_code(original: bytes, work: Path) -> bytes:
    """Replace the constructor's body (its index is next to the listed ones; the neighbour after which the array really has five entries is kept)."""
    source = work / 'in.swf'
    source.write_bytes(original)
    abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, window.CLASS))
    listed = class_method_bodies(abc, window.CLASS).values()
    lines = export_class(source, window.SCRIPT, work / 'before')
    start, end = window.constructor_block(lines)
    block = with_orange(lines[start:end])
    for attempt, index in enumerate((min(listed) - 1, max(listed) + 1, max(listed) + 2)):
        target = work / f'out-{attempt}.swf'
        replace_body(source, target, window.SCRIPT, index, block, work)
        after = export_class(target, window.SCRIPT, work / f'after-{attempt}')
        patched_start, patched_end = window.constructor_block(after)
        if 'newarray 5' in after[patched_start:patched_end] and len(after) == len(lines) + 1:
            return target.read_bytes()
    raise ValueError('could not find the constructor body to replace')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    window.label_pairs = label_pairs
    root = SWF.parents[1]
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        results = {}
        for path, with_code in ((SWF, True), (root / 'Main.swf', False)):
            backup = path.with_name(f'{path.stem}.before-quick-sale-orange.swf.bak')
            original = backup.read_bytes() if backup.exists() else path.read_bytes()
            changed = patch_code(original, work) if with_code else original
            results[path] = (backup, original, window.patch_labels(changed))
        for path, (backup, original, patched) in results.items():
            if apply:
                if not backup.exists():
                    backup.write_bytes(original)
                path.write_bytes(patched)
            print(path.name, 'patched' if apply else 'validated')


if __name__ == '__main__':
    main()
