"""The one-click equipment sale window (QuickSaleWindow, opened from the weapon merchant and from the bag) offers levels up to 180.

The level drop-down was 20, 40, ... 120 (labels "N级及以下"). It now runs on to 140, 160 and 180:
  * MainLib.swf: the window's constructor builds `_levelArr`; its p-code is replaced with the longer array (FFDec) and the label
    string SHOP_QUICKSALE_LEVELARR, in both its traditional and simplified forms, gets the three new entries.
  * Main.swf holds the same label strings in its resource table and gets the same replacement.
The server reads the chosen number as "sell equipment of this level or lower" (QUICK_SALE_ANY_LEVEL_FROM is now 180).
The state before this patch is kept once as <name>.before-quick-sale-level-180.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import struct
import sys
import tempfile
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, replace_body  # noqa: E402

SCRIPT = 'com.mxw.uifl.controls.QuickSaleWindow'
CLASS = 'QuickSaleWindow'
OLD_LEVELS = (20, 40, 60, 80, 100, 120)
NEW_LEVELS = (*OLD_LEVELS, 140, 160, 180)
MAX_STACK_FOR_NINE = 12


def label_text(levels: tuple[int, ...], word: str) -> bytes:
    return ','.join(f'{level}{word}' for level in levels).encode('utf-8')


def encode_u30(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


def label_pairs() -> list[tuple[bytes, bytes]]:
    pairs = []
    for word in ('級及以下', '级及以下'):
        old, new = label_text(OLD_LEVELS, word), label_text(NEW_LEVELS, word)
        pairs.append((encode_u30(len(old)) + old, encode_u30(len(new)) + new))
    return pairs


def patch_labels(data: bytes) -> bytes:
    """Replace the label strings inside the one ABC tag that holds them; refuse anything unexpected."""
    if data[:3] not in (b'FWS', b'CWS'):
        raise ValueError('Unsupported SWF compression')
    raw = zlib.decompress(data[8:]) if data[:3] == b'CWS' else data[8:]
    pairs = label_pairs()
    if all(raw.count(new) == 1 and old not in raw for old, new in pairs):
        return data
    if any(raw.count(old) != 1 for old, _ in pairs):
        raise ValueError('Expected every label string exactly once')
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    while pos < len(raw):
        start = pos
        header = struct.unpack_from('<H', raw, pos)[0]
        pos += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from('<I', raw, pos)[0]
            pos += 4
        payload = raw[pos:pos + length]
        if tag in (72, 82) and all(old in payload for old, _ in pairs):
            for old, new in pairs:
                payload = payload.replace(old, new, 1)
            tag_header = struct.pack('<HI', (tag << 6) | 63, len(payload))
            raw = raw[:start] + tag_header + payload + raw[pos + length:]
            header = data[:4] + struct.pack('<I', len(raw) + 8)
            return header + (zlib.compress(raw) if data[:3] == b'CWS' else raw)
        pos += length
    raise ValueError('The label strings were not inside one ABC tag')


def constructor_block(lines: list[str]) -> tuple[int, int]:
    """Start and end line of the constructor's `method` ... `end ; body` block."""
    declared = [n for n, line in enumerate(lines) if line == f'public function {CLASS}()']
    if len(declared) != 1:
        raise ValueError(f'expected one constructor, found {len(declared)}')
    start = next(n for n in range(declared[0], len(lines)) if lines[n] == 'method')
    return start, next(n for n in range(start, len(lines)) if lines[n] == 'end ; body') + 1


def longer_level_array(block: list[str]) -> list[str]:
    """pushbyte 20..120 / newarray 6 becomes the nine levels / newarray 9, with the stack the longer array needs."""
    old = [f'pushbyte {level}' for level in OLD_LEVELS] + ['newarray 6']
    new = [f'pushbyte {level}' if level < 128 else f'pushshort {level}' for level in NEW_LEVELS] + ['newarray 9']
    starts = [n for n in range(len(block) - len(old) + 1) if block[n:n + len(old)] == old]
    if len(starts) != 1:
        raise ValueError(f'expected one level array, found {len(starts)}')
    patched = block[:starts[0]] + new + block[starts[0] + len(old):]
    stack = [n for n, line in enumerate(patched) if line.startswith('maxstack ')]
    if len(stack) != 1:
        raise ValueError('expected one maxstack line')
    patched[stack[0]] = f'maxstack {MAX_STACK_FOR_NINE}'
    return patched


def patch_code(original: bytes, work: Path) -> bytes:
    """Replace the constructor's body. Its body index is not listed with the other methods, so the neighbours of the listed ones are
    tried and the one after which the constructor really has the longer array is kept."""
    source = work / 'in.swf'
    source.write_bytes(original)
    abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
    listed = class_method_bodies(abc, CLASS).values()
    lines = export_class(source, SCRIPT, work / 'before')
    start, end = constructor_block(lines)
    block = longer_level_array(lines[start:end])
    for attempt, index in enumerate((min(listed) - 1, max(listed) + 1, max(listed) + 2)):
        target = work / f'out-{attempt}.swf'
        replace_body(source, target, SCRIPT, index, block, work)
        after = export_class(target, SCRIPT, work / f'after-{attempt}')
        patched_start, patched_end = constructor_block(after)
        if 'newarray 9' in after[patched_start:patched_end] and len(after) == len(lines) + 3:
            return target.read_bytes()
    raise ValueError('could not find the constructor body to replace')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    root = SWF.parents[1]
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        results = {}
        for path, with_code in ((SWF, True), (root / 'Main.swf', False)):
            backup = path.with_name(f'{path.stem}.before-quick-sale-level-180.swf.bak')
            original = backup.read_bytes() if backup.exists() else path.read_bytes()
            changed = patch_code(original, work) if with_code else original
            results[path] = (backup, original, patch_labels(changed))
        for path, (backup, original, patched) in results.items():
            if apply:
                if not backup.exists():
                    backup.write_bytes(original)
                path.write_bytes(patched)
            print(path.name, 'patched' if apply else 'validated')


if __name__ == '__main__':
    main()
