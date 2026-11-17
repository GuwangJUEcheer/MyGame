"""Bundle left-facing Sasuke trial animations, preserving shared player artwork."""
from __future__ import annotations

import json
from pathlib import Path
import subprocess
import zlib

from PIL import Image

import build_sasuke_trial as trial
from build_iwagakure_art import symbols, swf_parts

ROOT, LIVE = trial.ROOT, trial.LIVE
AUDIT = ROOT / 'output/sasuke-facing-audit'
CANDIDATE = AUDIT / 'candidate'
JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
SDK = ROOT.parent / 'jishui2.2.3/tools/_flex_sdk'
BUNDLE = 'Mob_5200200'


def build():
    baseline = Path((AUDIT / 'backup-path.txt').read_text(encoding='utf-8'))
    data_path = baseline / 'www/act_web_nya_208_isolated/dat/GameData.dat'
    if data_path.read_bytes() != (LIVE / 'dat/GameData.dat').read_bytes():
        raise ValueError('Live GameData changed since backup')
    data = trial.amf.Parser(data_path.read_bytes()).value()
    root = trial.fields(data)
    frames_dir = AUDIT / 'frames'
    frames_dir.mkdir(exist_ok=True)
    source_dir = AUDIT / 'bundle-source'
    source_dir.mkdir(exist_ok=True)
    declarations, pending = [], []
    bitmaps = {}
    frame_index = 0
    for mob_id, face, *_ in trial.PHASES:
        monster = trial.unpack(trial.fields(root['Mob'])[str(mob_id)])
        character = trial.fields(trial.unpack(trial.fields(root['M_Char'])[str(face)]))
        art = trial.art_from_swf((LIVE / f'swf/Char/Char_{face}.swf').read_bytes())
        for action, source in trial.ACTIONS.items():
            animation = trial.obj()
            for index, (_, node) in enumerate(sorted(trial.fields(character[source]).items(), key=lambda row: int(row[0]))):
                node = trial.fields(node)
                body = trial.fields(node['body'])
                original = art[trial.fields(body['value'])['className']]
                image = original.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                bitmap_key = (image.size, trial.digest(image.tobytes()))
                class_name = bitmaps.get(bitmap_key)
                if class_name is None:
                    filename = f'f{frame_index}.png'
                    image.save(frames_dir / filename)
                    class_name = f'{BUNDLE}_f{frame_index}'
                    bitmaps[bitmap_key] = class_name
                    declarations.append(f'public static var f{frame_index}:Class = {class_name};')
                    (source_dir / f'{class_name}.as').write_text(
                        'package { import flash.display.BitmapData; '
                        f'[Embed(source="../frames/{filename}")] public class {class_name} extends BitmapData {{ '
                        f'public function {class_name}(w:int=0,h:int=0) {{ super(w,h); }} }} }}', encoding='utf-8')
                origin = trial.fields(body['origin'])
                ox, oy = image.width - origin['x'], origin['y']
                left, top, right, bottom = image.getchannel('A').getbbox()
                frame = trial.obj(
                    value=trial.obj(swfName=BUNDLE, className=class_name),
                    origin=trial.obj(x=ox, y=oy), delay=node['delay'],
                    lt=trial.obj(x=left-ox, y=top-oy), rb=trial.obj(x=right-ox, y=bottom-oy),
                    head=trial.obj(x=round((left+right)/2-ox), y=round(top+(bottom-top)/4-oy)),
                )
                trial.put(animation, str(index), frame)
                pending.append((mob_id, action, index, image, frame))
                frame_index += 1
            trial.put(monster, action, animation)
        trial.put(root['Mob'], str(mob_id), zlib.compress(trial.amf.write(monster)))
    source = source_dir / f'{BUNDLE}.as'
    source.write_text('package { import flash.display.Sprite; public class ' + BUNDLE + ' extends Sprite {\npublic function ' + BUNDLE + '() {}\n' + '\n'.join(declarations) + '\n}}', encoding='utf-8')
    output = CANDIDATE / f'swf/Mob/{BUNDLE}.swf'
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([str(JAVA), '-Dflexlib=' + str(SDK / 'frameworks'), '-jar', str(SDK / 'lib/mxmlc.jar'),
                    '-load-config=', '-static-link-runtime-shared-libraries=true', '-target-player=11.1',
                    '-external-library-path=' + str(SDK / 'frameworks/libs/player/27.0/playerglobal.swc'),
                    '-output=' + str(output), str(source)], check=True)
    exports = set(symbols(swf_parts(output.read_bytes())[1]).values())
    for _, _, _, _, frame in pending:
        name = trial.fields(trial.fields(frame)['value'])['className']
        if name not in exports:
            raise ValueError('Missing bitmap export: ' + name)
    packed = trial.amf.write(data)
    (CANDIDATE / 'dat').mkdir(exist_ok=True)
    (CANDIDATE / 'dat/GameData.dat').write_bytes(packed)
    manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    manifest['runtimeGameDataSha256'] = trial.digest(packed)
    marker = 'sasuke-left-facing-preloaded-phase-animation-bundle'
    if marker not in manifest['projectOverlays']:
        manifest['projectOverlays'].append(marker)
    (CANDIDATE / 'nya211-gamedata-authority.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    print(f'Built {len(pending)} frames in {output.stat().st_size} bytes; GameData {trial.digest(packed)}')


if __name__ == '__main__':
    build()
