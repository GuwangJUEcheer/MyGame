"""Install verified map resources; preserve a checksum-guarded rollback."""
import argparse
import difflib
import json
from pathlib import Path
import shutil

from build_worldmap_travel import ROOT, LIVE, ART, AUDIT, CANDIDATE, digest


def install():
    receipt = json.loads((ART / 'build-receipt.json').read_text(encoding='utf-8'))
    tests = json.loads((AUDIT / 'tests.json').read_text(encoding='utf-8'))
    if not tests.get('passed') or tests.get('candidate') != receipt['candidate']:
        raise ValueError('Passing tests for this exact candidate are required')
    server = ROOT / 'tools/fake_flash_server.py'
    if digest(server.read_bytes()) != receipt['server_sha256'] or tests.get('server_sha256') != receipt['server_sha256']:
        raise ValueError('Server changed since build/test')
    backup = Path((AUDIT / 'backup-path.txt').read_text(encoding='utf-8'))
    records = json.loads((backup / 'files.json').read_text(encoding='utf-8'))
    for record in records:
        if digest((backup / record['path']).read_bytes()) != record['before_sha256']:
            raise ValueError('Backup checksum mismatch')
    for relative, expected in receipt['source'].items():
        if digest((LIVE / relative).read_bytes()) != expected:
            raise ValueError(f'Live resource changed; rebuild first: {relative}')
    for relative, expected in receipt['candidate'].items():
        if digest((CANDIDATE / relative).read_bytes()) != expected:
            raise ValueError('Candidate checksum mismatch')
    protected = json.loads((AUDIT / 'protected-sha256.json').read_text(encoding='utf-8'))
    for relative, expected in protected.items():
        if digest((ROOT / relative).read_bytes()) != expected:
            raise ValueError(f'Unrelated file changed: {relative}')
    for record in records:
        path = ROOT / record['path']
        candidate = CANDIDATE / path.relative_to(LIVE) if path.is_relative_to(LIVE) else server
        record['after_sha256'] = digest(candidate.read_bytes())
    (backup / 'files.json').write_text(json.dumps(records, indent=2), encoding='utf-8')
    rollback = r'''param([switch]$Force)
$ErrorActionPreference='Stop'
$gameRoot=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$records=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'files.json') -Raw | ConvertFrom-Json
foreach($record in $records) {
 $target=[IO.Path]::GetFullPath((Join-Path $gameRoot $record.path))
 if(-not $target.StartsWith($gameRoot+[IO.Path]::DirectorySeparatorChar)){throw 'Invalid rollback path'}
 if((Get-FileHash -LiteralPath (Join-Path $PSScriptRoot $record.path) -Algorithm SHA256).Hash.ToLower() -ne $record.before_sha256){throw 'Backup checksum mismatch'}
 if(-not $Force -and (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower() -ne $record.after_sha256){throw "Newer changes exist: $target"}
}
foreach($record in $records) {
 Copy-Item -LiteralPath (Join-Path $PSScriptRoot $record.path) -Destination (Join-Path $gameRoot $record.path) -Force
}
Write-Output 'World map restored. Restart the local server and reopen the client.'
'''
    (backup / 'restore.ps1').write_text(rollback, encoding='utf-8-sig')
    original = (backup / 'tools/fake_flash_server.py').read_text(encoding='utf-8')
    diff = ''.join(difflib.unified_diff(original.splitlines(True), server.read_text(encoding='utf-8').splitlines(True),
                                      fromfile='before/fake_flash_server.py', tofile='after/fake_flash_server.py'))
    (AUDIT / 'server.diff').write_text(diff, encoding='utf-8')
    # The front resource must exist before GameData publishes its new buttons.
    for relative in sorted(receipt['candidate'], key=lambda p: p.startswith('dat/') or p.endswith('.json')):
        target = LIVE / relative
        staged = target.with_suffix(target.suffix + '.worldmap.tmp')
        shutil.copyfile(CANDIDATE / relative, staged)
        staged.replace(target)
        if digest(target.read_bytes()) != receipt['candidate'][relative]:
            raise ValueError('Installed resource checksum mismatch')
    result = dict(installed=True, backup=str(backup), tests=tests, resources=receipt['candidate'])
    (AUDIT / 'installed.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('Installed two native destinations. Backup:', backup)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true', required=True)
    parser.parse_args()
    install()
