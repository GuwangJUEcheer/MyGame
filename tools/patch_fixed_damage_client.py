"""A monster with a small authored fixDamage (1 to 10) takes exactly that from every hit, and the client shows exactly that.

Client.applyClientPveAttack rolls the hit itself from the player's attack and the monster's defence, so the 大蛇丸分身 and the
【晓】 messengers (fixDamage 2, a few hundred HP) floated millions over their heads while the server took 2 HP off, and the next
HP sync "healed" them. Right after the client's own five-hit-mouse rule, the hit becomes the monster's fixDamage (and is not a
critical) when that is between 1 and 10 - the same rule as the server's takes_fixed_damage.
The state before this patch is kept once as MainLib.before-fixed-damage.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body  # noqa: E402

SCRIPT = 'com.mxw.game.client.Client'
CLASS = 'Client'
METHOD = 'applyClientPveAttack'
FIVE_HIT_MOUSE = 'callproperty QName(PrivateNamespace("com.mxw.game.client:Client"),"isFiveHitMouse"), 1'
MOB_INFO = 'getproperty QName(PackageNamespace(""),"mobInfo")'
FIX_DAMAGE = 'getproperty QName(PackageNamespace(""),"fixDamage")'
DAMAGE_REGISTER, CRITICAL_REGISTER = 12, 14
LARGEST_FIXED_DAMAGE = 10        # as on the server: a bigger fixDamage is a Boss's damage to a player
SKIP = 'ofs9101'


def fix_damage_value() -> list[str]:
    return ['getlocal3', MOB_INFO, FIX_DAMAGE]


def use_fixed_damage(block: list[str]) -> list[str]:
    """After the five-hit-mouse rule: if 0 < fixDamage <= 10 the hit is fixDamage, not a critical."""
    mouse = [n for n, line in enumerate(block) if line == FIVE_HIT_MOUSE]
    if len(mouse) != 1 or not block[mouse[0] + 1].startswith('iffalse '):
        raise ValueError('applyClientPveAttack: the five-hit-mouse rule is not where expected')
    after_rule = block.index(block[mouse[0] + 1].split()[1] + ':')
    rule = [
        *fix_damage_value(), 'pushbyte 0', f'ifngt {SKIP}',
        *fix_damage_value(), f'pushbyte {LARGEST_FIXED_DAMAGE}', f'ifnle {SKIP}',
        *fix_damage_value(), f'setlocal {DAMAGE_REGISTER}',
        'pushfalse', f'setlocal {CRITICAL_REGISTER}',
        f'{SKIP}:',
    ]
    return block[:after_rule + 1] + rule + block[after_rule + 1:]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-fixed-damage.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)[METHOD]
        lines = export_class(source, SCRIPT, work / 'client')
        patched = work / 'patched.swf'
        replace_body(source, patched, SCRIPT, index, use_fixed_damage(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
