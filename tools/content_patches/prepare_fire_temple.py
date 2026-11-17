"""Prepare model briefs and gameplay identities for the Fire Temple region."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'output/imagegen/fire-temple'
MODEL = 'gpt-image-2.6-sunburst'
MAPS = [
    (114010000,113010000,'火之寺参道','temple-approach','A distant Buddhist monastery gate among dense Fire Country cedar forests, weathered mossy stone lanterns, vermilion timber, grey tiled roofs and distant stone guardian statues. Early morning, tranquil but tense.'),
    (114020000,113020000,'寺外密林','temple-forest','Deep Fire Country cedar forest, enormous trees, distant fallen prayer banners and a small ruined monk outpost, signs of a recent Akatsuki raid, cool green shade with restrained golden sunbeams.'),
    (114030000,113030000,'追击峡道','pursuit-ravine','A forest ravine near the Fire Temple, pale weathered stone walls, dark cedar roots, distant abandoned bounty-hunter camp and damaged Buddhist stone markers. Late afternoon golden light, suspenseful reconnaissance setting.'),
    (114040000,113040000,'火之寺','fire-temple','The Fire Temple from Naruto, a large Buddhist monastery of vermilion wood, grey ceramic tiled roofs and tall guardian statues, distant damaged ceremonial gate and cracked temple walls after the Akatsuki attack. Solemn heroic monastery courtyard scenery, warm late afternoon, small drifting leaves. No people.'),
]
# ID, source animation, name, stem, level, description, runtime height.
MOBS = [
    (1000055,1000019,'赏金斥候','bounty-scout',100,'A masked rogue shinobi bounty scout, dark brown short cloak, forehead protector scratched out, grey wraps, small kunai, scroll bag, agile human silhouette.',130),
    (1000056,1000022,'地怨虞·风面具','wind-mask',100,'A Kakuzu Earth Grudge Fear wind-mask creature from Naruto: compact hunched black living threads forming four limbs and a long neck, white theatrical mask with a blue wind marking, restrained pale blue wind chakra. Clearly a thread creature, not a human in a robe.',138),
    (1000057,1000023,'地怨虞·雷面具','lightning-mask',100,'A Kakuzu Earth Grudge Fear lightning-mask creature: black bundled threads, squat powerful limbs, white angular mask with yellow lightning markings, short restrained yellow arcs during its strike. Distinct from the wind creature.',138),
    (1000058,1000025,'地怨虞·火面具','fire-mask',100,'A Kakuzu Earth Grudge Fear fire-mask creature: black tangled thread body, low broad limbs, white mask with red flame markings, a small flame jet only during attack. Distinct readable mask and thread silhouette.',138),
    (2100025,5200019,'【BOSS】角都','kakuzu',90,'Kakuzu from Naruto, tall muscular rogue shinobi with green eyes, grey hood and face covering, black Akatsuki cloak with red clouds, visible stitched forearms and controlled black threads. Attack1 thrusts black threads; attack2 releases a restrained elemental chakra burst. Recognizable anime costume.',170),
    (2100026,5200019,'【BOSS】飞段','hidan',90,'Hidan from Naruto, slicked back silver hair, purple eyes, open black Akatsuki cloak with red clouds, Jashin pendant, triple-bladed red scythe with a cord. Attack1 scythe strike; attack2 briefly reveals black-and-white ritual markings and a subtle red ritual-circle effect contained in his cell. No gore or blood spray.',170),
]

NPC_ART = (
    ('asuma', 'Asuma Sarutobi: adult male Konoha jonin, short black hair, beard, forehead protector, green flak jacket, dark uniform and sash of the Twelve Guardian Ninja. Calm protective expression, hands relaxed.'),
    ('ino', 'Ino Yamanaka: young adult female Konoha kunoichi, long blonde ponytail and side fringe, purple sleeveless ninja outfit, wrist and leg wraps. Calm attentive expression, modest practical costume.'),
    ('shikamaru', 'Shikamaru Nara: young adult male Konoha chunin, dark hair tied in a high spiky ponytail, small silver earring, forehead protector, green flak jacket over a dark mesh shirt. Bored half-lidded but sharp expression, hands in pockets.'),
    ('yamato', 'Captain Yamato: adult male Konoha ANBU-trained jonin, short dark brown hair, round dark eyes, metal forehead guard with side plates, grey-white ANBU armour with a green Konoha flak jacket. Calm, dependable posture.'),
    ('kakashi', 'Kakashi Hatake: adult male Konoha jonin, spiky silver hair, forehead protector tilted over the left eye, dark face mask covering nose and mouth, green flak jacket over a dark blue uniform. Relaxed lazy posture, one visible calm eye.'),
)


def main():
    (ART/'prompts').mkdir(parents=True,exist_ok=True)
    (ART/'originals').mkdir(exist_ok=True)
    jobs=[]
    def add(stem,prompt,size,transparent=False):
        (ART/'prompts'/f'{stem}.txt').write_text(prompt+'\n',encoding='utf-8')
        jobs.append(dict(prompt=prompt,model=MODEL,size=size,quality='high',output_format='png',background='transparent' if transparent else 'opaque',out=stem+'.png'))
    for mid,source,name,stem,level,design,height in MOBS:
        boss=mid>=2000000
        rows=6 if boss else 4
        sequence=('Row1 idle breathing; Row2 walk cycle; Row3 attack1 anticipation, wind-up, strike, recovery. '
                  + ('Row4 attack2 anticipation, release, hold, recovery. Row5 two hit-reaction frames then two jump frames. Row6 four progressive defeat frames ending lying defeated.' if boss else
                     'Row4 cell1 hit reaction, cells2-4 three progressive defeat frames ending defeated.'))
        add(stem,f'''Use case: stylized-concept
Asset type: production transparent 2D side-scrolling Naruto game sprite sheet.
Primary request: newly draw {name}. {design}
Style: clean original anime cel animation adapted to small chibi game sprites, crisp dark outlines, two-tone shading, clear silhouette and expressive face. Match the existing Naruto RPG Land of Earth sprites. No pixel art, no 3D.
Composition: EXACTLY 4 columns x {rows} rows, each cell 256x256, one full-body pose per cell. All poses face LEFT; consistent identity, costume, body size and anchor, feet at cell y=230. Keep entire silhouette and weapon within x=22..234,y=18..234 of each cell. No clipping or overlap. {sequence}
Constraints: actual alpha transparency, all empty pixels zero alpha, no fog, no floor, no cast shadow, no grid, no frame labels, no text, no watermark. Real pose changes in sequence. No duplicated characters per cell, no companion characters.''' ,'1024x1536' if boss else '1024x1024',True)
    for stem, design in NPC_ART:
        add(stem, f'''Use case: stylized-concept
Asset type: production transparent NPC sprite sheet for a side-scrolling Naruto RPG.
Primary request: {design}
Style: crisp original anime chibi game sprite, dark outlines and two-tone cel shading matching the other Fire Temple assets.
Composition: EXACTLY 4 columns x 4 rows, 256x256 cells. Same full-body character in every cell, facing LEFT, feet at y230, all artwork inside x22..234,y18..234. Sixteen subtle idle breathing/blinking poses with consistent costume, proportions and anchor. No combat, no extra characters.
Constraints: genuine zero-alpha transparent background, no floor, no shadows, no text, no grid, no watermark.''', '1024x1024', True)
    for mid,source,name,stem,scene in MAPS:
        add(stem,f'''Use case: stylized-concept
Asset type: panoramic scenery for a 2D side-scrolling Naruto ninja RPG.
Primary request: {scene}
Style: hand-painted original Naruto anime background, clean architectural ink detail, soft gouache surfaces, coherent Fire Country forest greens, weathered warm stone and muted red monastery timber.
Composition: distant scenery fills entire frame edge-to-edge. Side-on game camera, architecture small and far behind gameplay. Top20% airy; middle forest and monastery; lower40% quiet distant forest/stone walls. Platforms and playable floors are separate game overlays: NO foreground floor, path, horizontal ledges, stairs or floating platforms painted into the background.
Constraints: full opaque landscape, no people, no monsters, no UI, no labels, no writing, no watermark, no enormous foreground object.''' ,'1536x1024')
    add('temple-props','''Use case: stylized-concept
Asset type: transparent 2D side-scrolling anime temple props atlas, 4x4 equal256px cells, one fully isolated prop per cell, each bottom anchored y232.
Naruto Fire Temple original-anime style: grey weathered stone, cedar wood, restrained vermilion accents, clean cel shading and dark outlines.
Row1: mossy small boulder pile; broken Buddhist stone pillar; low cracked stone slab; ferns and tiny fallen leaves.
Row2: stone lantern; narrow prayer-banner pole without writing; weathered carved stone marker; ceramic storage jar with scrolls.
Row3: small guardian-lion statue; split wooden post; low cedar stump; broken temple roof fragment.
Row4: tied ninja scroll bundle; training post; low temple wall fragment; round carved ritual stone seal.
Each prop within its cell with20px clear padding. Genuine zero-alpha empty background, no grid or labels, no text, no scenery, no people, no ground shadows, no watermark.''','1024x1024',True)
    add('temple-material','''Use case: stylized-concept
Asset type: seamless game platform surface texture.
Primary request: weathered grey-brown monastery stone masonry, small rectangular blocks, warm worn edges, thin restrained dark seams, subtle moss, hand-painted Naruto anime background texture.
Orthographic front-facing flat wall surface filling the entire image. About10 blocks across. Seamless all edges, low-to-medium contrast. No perspective, no horizon, no objects, no characters, no writing, no UI, no watermark. Full opaque image.''','1024x1024')
    (ART/'jobs.jsonl').write_text('\n'.join(json.dumps(j,ensure_ascii=False) for j in jobs)+'\n',encoding='utf-8')
    print('Prepared',len(jobs),'image-model jobs:',ART)


if __name__=='__main__': main()
