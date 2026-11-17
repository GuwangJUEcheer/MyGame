"""Pack image-model Fire Temple artwork into native Flash resources."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import struct
import subprocess
import zlib

from PIL import Image, ImageDraw

import amf3rt as amf
from patch_tsuchikage_model import fields, obj, put, unpack
from build_iwagakure_art import (art_from_swf, bitmap, encode_bitmap, single_swf,
                                 swf_parts, symbols, write_tags, BITMAP_TAGS)
import build_fire_temple_gameplay as story
from prepare_fire_temple import ROOT, ART, MODEL, MAPS, MOBS

LIVE = story.LIVE
CANDIDATE = ART / 'candidate'
MARKER = 'fire-temple-model-painted-native-assets-v1'
JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
SDK = ROOT.parent / 'jishui2.2.3/tools/_flex_sdk'


def save(relative, data):
    path = CANDIDATE / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def cells(stem, rows=4):
    image = Image.open(ART / 'originals' / f'{stem}.png').convert('RGBA')
    if image.size != (1024, rows * 256):
        raise ValueError(f'Unexpected sheet dimensions for {stem}: {image.size}')
    if image.getchannel('A').getextrema()[0] != 0:
        raise ValueError(f'True model alpha is missing: {stem}')
    result = []
    for row in range(rows):
        for col in range(4):
            cell = image.crop((col*256,row*256,(col+1)*256,(row+1)*256))
            alpha = cell.getchannel('A').point(lambda n: 0 if n < 16 else n)
            cell.putalpha(alpha)
            bounds = alpha.point(lambda n: 255 if n >= 64 else 0).getbbox()
            if bounds is None or bounds[2]-bounds[0]<15 or bounds[3]-bounds[1]<15:
                raise ValueError(f'Empty pose: {stem} {row},{col}')
            result.append(cell)
    return result


def bundle(name, images):
    folder = ART / 'build' / name
    folder.mkdir(parents=True, exist_ok=True)
    declarations = []
    for index, image in enumerate(images):
        image.save(folder / f'f{index}.png')
        cls = f'{name}_f{index}'
        (folder/f'{cls}.as').write_text(
            'package { import flash.display.BitmapData; '
            f'[Embed(source="f{index}.png")] public class {cls} extends BitmapData {{ '
            f'public function {cls}(w:int=0,h:int=0) {{ super(w,h); }} }} }}',encoding='utf-8')
        declarations.append(f'public static var f{index}:Class = {cls};')
    source=folder/f'{name}.as'
    source.write_text('package { import flash.display.Sprite; public class '+name+' extends Sprite {\n'
                      f'public function {name}() {{}}\n'+'\n'.join(declarations)+'\n}}',encoding='utf-8')
    output=folder/f'{name}.swf'
    subprocess.run([str(JAVA),'-Dflexlib='+str(SDK/'frameworks'),'-jar',str(SDK/'lib/mxmlc.jar'),
                    '-load-config=','-static-link-runtime-shared-libraries=true','-target-player=11.1',
                    '-external-library-path='+str(SDK/'frameworks/libs/player/27.0/playerglobal.swc'),
                    '-output='+str(output),str(source)],check=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    raw=output.read_bytes()
    expected={f'{name}_f{i}' for i in range(len(images))}
    if not expected.issubset(set(symbols(swf_parts(raw)[1]).values())):
        raise ValueError(f'Incomplete embedded frame exports: {name}')
    category=name.split('_')[0]
    save(f'swf/{category}/{name}.swf',raw)


def frame(name, index, image, origin, delay):
    bounds=image.getchannel('A').point(lambda n: 255 if n>=64 else 0).getbbox()
    x,y=origin
    return obj(value=obj(swfName=name,className=f'{name}_f{index}'),origin=obj(x=x,y=y),delay=delay,
               lt=obj(x=bounds[0]-x,y=bounds[1]-y),rb=obj(x=bounds[2]-x,y=bounds[3]-y),
               head=obj(x=0,y=round((bounds[1]-y)*.8)))


def paint_actor(section, key, name, stem, height, boss=False, npc=False):
    sheet=cells(stem,6 if boss else 4)
    boxes=[im.getchannel('A').point(lambda n:255 if n>=64 else 0).getbbox() for im in sheet[:4]]
    scale=height/max(b[3]-b[1] for b in boxes)
    side=round(256*scale)
    images=[im.resize((side,side),Image.Resampling.LANCZOS) for im in sheet]
    origin=(round(128*scale),round(230*scale))
    bundle(name,images)
    actor=unpack(fields(section)[key])
    if npc:
        clips={'stand':(tuple(range(16)),160)}
    else:
        clips={'stand':((0,1,2,3),250),'move':((4,5,6,7),100),'attack1':((8,9,10,11),150)}
        clips.update({'attack2':((12,13,14,15),150),'hit1':((16,17),150),
                      'jump':((18,19),150),'die1':((20,21,22,23),150)} if boss else
                     {'hit1':((12,),200),'die1':((13,14,15),150),'jump':((4,5),150)})
    for action,(indexes,delay) in clips.items():
        put(actor,action,obj(**{str(i):frame(name,k,images[k],origin,delay) for i,k in enumerate(indexes)}))
    portrait=images[0].crop(images[0].getchannel('A').getbbox())
    portrait.thumbnail((60,60),Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',(62,62))
    canvas.alpha_composite(portrait,((62-portrait.width)//2,61-portrait.height))
    p_name=name+'_info_portrait'
    save(f'swf/{name.split("_")[0]}/{p_name}.swf',single_swf(canvas,p_name))
    put(fields(actor)['info'],'portrait',obj(value=obj(swfName=p_name,className=p_name),origin=obj(x=31,y=31)))
    put(section,key,story.pack(actor))
    preview=ART/'runtime-frames'/stem
    preview.mkdir(parents=True,exist_ok=True)
    for i,image in enumerate(images):
        image.save(preview/f'{i:02d}.png')
    return images


def paint_tiles(section):
    source_name='Tile_iwagakure'
    target_name='Tile_hinotempl'
    raw=(LIVE/f'swf/Tile/{source_name}.swf').read_bytes()
    header,tags=swf_parts(raw)
    texture=Image.open(ART/'originals/temple-material.png').convert('RGB')
    rebuilt=[]
    for code,payload in tags:
        if code in BITMAP_TAGS:
            character,old=bitmap(code,payload)
            tex=texture.resize(old.size,Image.Resampling.LANCZOS).convert('RGBA')
            tex.putalpha(old.getchannel('A'))
            code,payload=36,encode_bitmap(36,character,tex)
        rebuilt.append((code,payload))
    body=write_tags(header,rebuilt).replace(source_name.encode(),target_name.encode())
    save(f'swf/Tile/{target_name}.swf',b'CWS'+raw[3:4]+struct.pack('<I',len(body)+8)+zlib.compress(body,9))
    tiles=unpack(fields(section)['iwagakure'])
    for group in fields(tiles).values():
        for entry in fields(group).values():
            value=fields(fields(entry)['value'])
            put(entry,'value',obj(swfName=target_name,className=value['className'].replace(source_name,target_name)))
    put(section,'hinotempl',story.pack(tiles))


def paint_maps(root):
    props=obj()
    for i,cell in enumerate(cells('temple-props')):
        im=cell.crop(cell.getchannel('A').getbbox())
        im.thumbnail((145,160),Image.Resampling.LANCZOS)
        name=f'Obj_hinotempl_{i:02d}'
        save(f'swf/Obj/{name}.swf',single_swf(im,name))
        put(props,str(i),obj(**{'0':obj(value=obj(swfName=name,className=name),origin=obj(x=im.width//2,y=im.height),delay=1000)}))
    put(root['Obj'],'hinotempl',story.pack(obj(decor=obj(stone=props))))
    for mid,_,_,stem,_ in MAPS:
        im=Image.open(ART/'originals'/f'{stem}.png').convert('RGBA').resize((2048,1366),Image.Resampling.LANCZOS)
        name=f'Back_hinotempl_{mid}'
        save(f'swf/Back/{name}.swf',single_swf(im,name,opaque=True))
        back=obj(z=0,value=obj(swfName=name,className=name),origin=obj(x=1024,y=683))
        put(root['Back'],stem,story.pack(obj(back=obj(**{'0':back}))))
        m=unpack(fields(root['Map1'])[str(mid)])
        put(m,'back',obj(**{'0':obj(a=255,cx=0,rx=-15,type=0,cy=0,ry=-10,bS=stem,no=0,y=-360,front=0,x=0,f=0)}))
        for layer in '01234567':
            data=fields(m)[layer]
            if fields(fields(data)['info']).get('tS')=='iwagakure':
                put(fields(data)['info'],'tS','hinotempl')
            for entry in fields(fields(data)['obj']).values():
                if fields(entry).get('oS')=='iwagakure':
                    put(entry,'oS','hinotempl')
        put(root['Map1'],str(mid),story.pack(m))


def contact_sheet():
    sheet=Image.new('RGB',(960,840),'#d6d8d6')
    draw=ImageDraw.Draw(sheet)
    stems=[r[3] for r in MOBS]+['asuma','ino']
    for i,stem in enumerate(stems):
        im=Image.open(ART/'runtime-frames'/stem/'00.png').convert('RGBA')
        im.thumbnail((150,185),Image.Resampling.LANCZOS)
        x=(i%4)*240+(240-im.width)//2;y=(i//4)*215+15
        sheet.paste(im,(x,y),im)
        draw.text(((i%4)*240+12,(i//4)*215+195),stem,fill='black')
    for i,(_,_,_,stem,_) in enumerate(MAPS):
        im=Image.open(ART/'originals'/f'{stem}.png').convert('RGB').resize((460,185))
        x=i%2*480;y=440+i//2*200
        sheet.paste(im,(x,y));draw.text((x+4,y+168),stem,fill='white')
    sheet.save(ART/'contact-sheet.jpg',quality=93)


def build():
    manifest=json.loads((LIVE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    raw=(LIVE/'dat/GameData.dat').read_bytes()
    data,manifest=story.patch(raw,manifest)
    node=amf.Parser(data).value();root=fields(node)
    for mid,_,_,stem,_,_,height in MOBS:
        paint_actor(root['Mob'],str(mid),f'Mob_{mid}',stem,height,boss=mid>=2000000)
        print('Packed',mid,flush=True)
    for nid,stem in ((77,'asuma'),(79,'ino')):
        paint_actor(root['Npc'],str(nid).zfill(8),f'Npc_{nid:08d}',stem,125,npc=True)
    paint_tiles(root['Tile']);paint_maps(root)
    data=amf.write(node)
    manifest['runtimeGameDataSha256']=hashlib.sha256(data).hexdigest()
    manifest.setdefault('projectOverlays',[]).append(MARKER)
    save('dat/GameData.dat',data)
    save('nya211-gamedata-authority.json',(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n').encode('utf-8'))
    contact_sheet()
    (ART/'build-receipt.json').write_text(json.dumps(dict(model=MODEL,base_url='https://api.openai.com/v1',
        source_sha256=hashlib.sha256(raw).hexdigest(),candidate_sha256=hashlib.sha256(data).hexdigest(),
        generated_images=14,art_installed=False),indent=2)+'\n',encoding='utf-8')
    print('Built complete candidate:',manifest['runtimeGameDataSha256'])


if __name__=='__main__':
    build()
