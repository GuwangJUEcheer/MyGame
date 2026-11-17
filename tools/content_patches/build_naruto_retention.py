"""Keep the daily 18:30 Naruto trial alive until the next daily round."""
import argparse
from datetime import datetime
import hashlib
import json
from pathlib import Path
import shutil
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amf3rt as amf

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / 'www/act_web_nya_208_isolated'
AUDIT = ROOT / 'output/naruto-retention-audit'
BASELINE = AUDIT / 'baseline'
CANDIDATE = AUDIT / 'candidate'


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build():
    container = amf.Parser((BASELINE / 'GameData.dat').read_bytes()).value()
    huodong = dict(container.dynamic)['Huodong']
    events = amf.Parser(zlib.decompress(dict(huodong.dynamic)['monster'])).value()
    for key in ('8', '9', '10'):
        row = dict(events.dynamic)[key]
        assert 'lastTime' in dict(row.dynamic)
        assert tuple(dict(dict(row.dynamic)['mobs'].dynamic).values()) == (5200017,)
        row.dynamic = [(name, 86400 if name == 'lastTime' else value) for name, value in row.dynamic]
    packed = zlib.compress(amf.write(events))
    huodong.dynamic = [(name, packed if name == 'monster' else value) for name, value in huodong.dynamic]
    (CANDIDATE / 'dat').mkdir(parents=True, exist_ok=True)
    target = CANDIDATE / 'dat/GameData.dat'
    target.write_bytes(amf.write(container))
    manifest = json.loads((BASELINE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    manifest['runtimeGameDataSha256'] = digest(target)
    overlay = 'naruto-trial-retained-until-next-daily-round'
    if overlay not in manifest['projectOverlays']:
        manifest['projectOverlays'].append(overlay)
    (CANDIDATE / 'nya211-gamedata-authority.json').write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('Built Naruto retention candidate:', digest(target))


def install():
    relatives = ('dat/GameData.dat', 'nya211-gamedata-authority.json')
    for relative in relatives:
        if (LIVE / relative).read_bytes() != (BASELINE / Path(relative).name).read_bytes():
            raise ValueError('Live data changed since baseline: ' + relative)
    backup = ROOT / 'backups' / datetime.now().strftime('naruto-retention-%Y%m%d-%H%M%S')
    backup.mkdir(parents=True, exist_ok=False)
    records = []
    for relative in relatives:
        target = LIVE / relative
        saved = backup / target.relative_to(ROOT)
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(target, saved)
        records.append(dict(path=target.relative_to(ROOT).as_posix(), existed=True,
                            before_sha256=digest(saved), after_sha256=digest(CANDIDATE / relative)))
    (backup / 'files.json').write_text(json.dumps(records, indent=2) + '\n', encoding='utf-8')
    rollback = (ROOT / 'backups/sasuke-naruto-trials-20261115-002051/restore.ps1').read_text(encoding='utf-8-sig')
    (backup / 'restore.ps1').write_text(
        rollback.replace('Sasuke and Naruto trials restored.', 'Naruto trial retention restored.'), encoding='utf-8-sig')
    for relative in relatives:
        target = LIVE / relative
        staged = target.with_suffix(target.suffix + '.retention.tmp')
        shutil.copy2(CANDIDATE / relative, staged)
        staged.replace(target)
    (AUDIT / 'backup.json').write_text(json.dumps({'path': str(backup)}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('Installed; rollback:', backup / 'restore.ps1')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    install() if args.apply else build()
