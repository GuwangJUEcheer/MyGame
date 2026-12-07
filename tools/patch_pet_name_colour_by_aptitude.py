"""A pet's name over its head took its colour from the quality word inside the name ("稀有", "卓越"...), so renaming a pet changed its colour.

Pet.showName now looks the pet up in the player's own pet data (PetDataManage.getPetData(petUniqueId)) and, when found, colours the name by its real
aptitude exactly as the pet window does; pets the client has no data for (other players' pets) keep the old rule.
The state before this patch is kept once as MainLib.before-pet-name-colour.swf.bak and every run starts from it.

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

SCRIPT = 'com.mxw.roles.Pet'
CLASS = 'Pet'
PET_DATA_LOCAL = 4
AFTER_CHAIN = 'ofs0186'
SKIP = 'ofsOwnPetData'
WHITE = ['pushint 16777215', 'convert_i', 'setlocal3']
OWN_PET_COLOUR = [
    'getlex QName(PackageNamespace("com.mxw.game.client"),"PetDataManage")',
    'callproperty QName(PackageNamespace(""),"getInstance"), 0',
    'getlocal0',
    'getproperty QName(PackageNamespace(""),"petSpawnInfo")',
    'getproperty QName(PackageNamespace(""),"petUniqueId")',
    'callproperty QName(PackageNamespace(""),"getPetData"), 1',
    f'setlocal {PET_DATA_LOCAL}',
    f'getlocal {PET_DATA_LOCAL}',
    f'iffalse {SKIP}',
    'getlex QName(PackageNamespace("com.mxw.data.enums"),"PetAptitude")',
    f'getlocal {PET_DATA_LOCAL}',
    'getproperty QName(PackageNamespace(""),"aptitude")',
    'getlocal2',
    'callproperty QName(PackageNamespace(""),"getApitudeColor"), 2',
    'convert_i',
    'setlocal3',
    f'jump {AFTER_CHAIN}',
    f'{SKIP}:',
]


def colour_by_aptitude(block: list[str]) -> list[str]:
    start = next(n for n in range(len(block) - 2) if block[n:n + 3] == WHITE)
    result = block[:start + 3] + OWN_PET_COLOUR + block[start + 3:]
    return ['localcount 5' if line == 'localcount 4' else line for line in result]


def patch(original: bytes, work: Path) -> bytes:
    source = work / 'in.swf'
    source.write_bytes(original)
    abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
    index = class_method_bodies(abc, CLASS)['showName']
    block = colour_by_aptitude(method_block(export_class(source, SCRIPT, work / 'before'), 'showName'))
    target = work / 'out.swf'
    replace_body(source, target, SCRIPT, index, block, work)
    after = method_block(export_class(target, SCRIPT, work / 'after'), 'showName')
    if not any('getPetData' in line for line in after):
        raise ValueError('the patched showName does not look the pet up')
    return target.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name(f'{SWF.stem}.before-pet-name-colour.swf.bak')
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
