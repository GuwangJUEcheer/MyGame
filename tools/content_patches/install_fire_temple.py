"""Install the verified region with checksums and a guarded rollback."""
import argparse
from datetime import datetime
import difflib
import hashlib
import json
from pathlib import Path
import shutil

from prepare_fire_temple import ROOT, ART
from build_fire_temple_art import CANDIDATE, LIVE


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def install():
    audit=ROOT/'output/fire-temple-audit'
    tests=json.loads((audit/'tests.json').read_text(encoding='utf-8'))
    if not tests.get('passed'):
        raise ValueError('Related tests must pass before installation')
    receipt=json.loads((ART/'build-receipt.json').read_text(encoding='utf-8'))
    if digest(LIVE/'dat/GameData.dat')!=receipt['source_sha256']:
        raise ValueError('GameData changed since candidate preparation; rebuild first')
    if digest(CANDIDATE/'dat/GameData.dat')!=receipt['candidate_sha256']:
        raise ValueError('Candidate checksum changed')
    manifest=json.loads((CANDIDATE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    if manifest['runtimeGameDataSha256']!=receipt['candidate_sha256']:
        raise ValueError('Candidate authority manifest does not match')
    baseline=Path((audit/'backup-path.txt').read_text(encoding='utf-8'))
    server=ROOT/'tools/fake_flash_server.py'
    original=baseline/'tools/fake_flash_server.py'
    diff=''.join(difflib.unified_diff(original.read_text(encoding='utf-8').splitlines(True),
        server.read_text(encoding='utf-8').splitlines(True),fromfile='before/fake_flash_server.py',tofile='after/fake_flash_server.py'))
    (audit/'server.diff').write_text(diff,encoding='utf-8')
    backup=ROOT/'backups'/datetime.now().strftime('fire-temple-%Y%m%d-%H%M%S')
    backup.mkdir(parents=True,exist_ok=False)
    records=[]
    for path in sorted(CANDIDATE.rglob('*')):
        if not path.is_file():continue
        relative=path.relative_to(CANDIDATE)
        target=LIVE/relative
        key=target.relative_to(ROOT).as_posix()
        records.append(dict(path=key,existed=target.exists(),before_sha256=digest(target) if target.exists() else None,after_sha256=digest(path)))
        if target.exists():
            saved=backup/key;saved.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(target,saved)
    server_key=server.relative_to(ROOT).as_posix()
    saved=backup/server_key;saved.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(original,saved)
    records.append(dict(path=server_key,existed=True,before_sha256=digest(original),after_sha256=digest(server)))
    (backup/'files.json').write_text(json.dumps(records,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    rollback=r'''param([switch]$Force)
$ErrorActionPreference='Stop'
$gameRoot=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$records=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'files.json') -Raw | ConvertFrom-Json
foreach($record in $records) {
 $target=[IO.Path]::GetFullPath((Join-Path $gameRoot $record.path))
 if(-not $target.StartsWith($gameRoot+[IO.Path]::DirectorySeparatorChar)){throw 'Invalid rollback path'}
 if((Test-Path -LiteralPath $target) -and -not $Force -and (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower() -ne $record.after_sha256){throw "Newer changes exist: $target"}
 if($record.existed -and (Get-FileHash -LiteralPath (Join-Path $PSScriptRoot $record.path) -Algorithm SHA256).Hash.ToLower() -ne $record.before_sha256){throw 'Backup checksum mismatch'}
}
foreach($record in $records) {
 $target=[IO.Path]::GetFullPath((Join-Path $gameRoot $record.path))
 if($record.existed){Copy-Item -LiteralPath (Join-Path $PSScriptRoot $record.path) -Destination $target -Force}
 elseif(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
}
Write-Output 'Fire Temple restored. Restart the local server and reopen the client.'
'''
    (backup/'restore.ps1').write_text(rollback,encoding='utf-8-sig')
    # Native resources first; GameData and authority manifest last.
    order=sorted(CANDIDATE.rglob('*'),key=lambda p:p.name in ('GameData.dat','nya211-gamedata-authority.json'))
    for path in order:
        if not path.is_file():continue
        target=LIVE/path.relative_to(CANDIDATE);target.parent.mkdir(parents=True,exist_ok=True)
        staged=target.with_suffix(target.suffix+'.fire-temple.tmp')
        shutil.copyfile(path,staged);staged.replace(target)
        if digest(target)!=digest(path):raise ValueError(f'Install checksum mismatch: {target}')
    receipt.update(art_installed=True,backup=str(backup),tests=tests,files=records)
    (ART/'validation.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    (audit/'installed.json').write_text(json.dumps({k:v for k,v in receipt.items() if k!='files'},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('Installed',len(records),'files. Backup:',backup)


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply',action='store_true',required=True)
    parser.parse_args()
    install()
