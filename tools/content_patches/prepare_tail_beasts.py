"""Persist briefs for the three missing tail-beast animation sheets."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'output/imagegen/tail-beasts'
MODEL = 'gpt-image-2.6-sunburst'
DESIGNS = {
    'kokuo': ('五尾·穆王', 'Kokuo, the Five-Tails from Naruto: a pure white powerful quadruped with the body and four hooves of a horse, dolphin-like rounded muzzle, two long backward horns and smaller crown horns, five long white flowing tails, gentle pale blue shading. Exactly five tails. Not a human, not a fox, no saddle.'),
    'saiken': ('六尾·犀犬', 'Saiken, the Six-Tails from Naruto: a pearly white plump upright slug beast, rounded head, two long eyestalks and small antennae, short rounded arms, broad lower slug body, six long thick tapered slug tails, subtle lavender-grey undershading and tiny cyan slime highlights. Exactly six tails, no fur, no armor, no horse legs.'),
    'chomei': ('七尾·重明', 'Chomei, the Seven-Tails from Naruto: a giant armored horned rhinoceros beetle, dark blue upper carapace and long pointed head horn, bright leaf-green abdomen and underside, six long orange translucent insect wings plus one seventh long green tail. Six articulated insect legs. Hovering naturally, recognizable Naruto design, not a bird or dragon.'),
}


def main():
    (ART / 'prompts').mkdir(parents=True, exist_ok=True)
    (ART / 'originals').mkdir(exist_ok=True)
    jobs = []
    for stem, (name, design) in DESIGNS.items():
        prompt = f'''Use case: stylized-concept
Asset type: production transparent sprite sheet for a 2D side-scrolling Naruto pet, {name}.
Primary request: freshly draw a complete animated creature sheet, original Naruto anime cel shading, clean dark outlines and readable silhouette for small game sprites.
Subject: {design}
Composition: EXACTLY 4 columns by 4 rows, sixteen equally spaced 256x256 cells on a 1024x1024 transparent PNG. One complete same creature in EVERY cell, always facing LEFT, consistent size, anatomy and palette. Entire creature including tails/wings fully inside its own cell, generous transparent margins, no clipping or overlapping neighbouring cells. Body bottom anchor at y=224 in every cell; same anchor and scale for all poses. Creature roughly 190px wide including tails.
Row 1: four distinct consecutive idle/breathing frames. Row 2: four distinct consecutive walking frames (wing-flap hovering cycle for Chomei). Row 3: four attack frames: anticipation, wind-up, forceful forward head/body strike, recovery; small characteristic chakra energy confined to cell. Row 4: four distinct jumping or rising/falling frames (a higher flight cycle for Chomei).
Constraints: native transparent alpha background, no scene, no ground plane, no cast shadow, no text, no captions, no grid, no borders, no UI, no watermark. Do not repeat the exact same static pose across rows. Animation should show real limb/body changes, not only moving glow effects. Keep original iconic anatomy.'''
        (ART / 'prompts' / f'{stem}.txt').write_text(prompt + '\n', encoding='utf-8')
        jobs.append(dict(prompt=prompt, model=MODEL, size='1024x1024', quality='high',
                         output_format='png', background='transparent', out=f'{stem}.png'))
    (ART / 'jobs.jsonl').write_text('\n'.join(json.dumps(j, ensure_ascii=False) for j in jobs) + '\n', encoding='utf-8')
    print('Prepared 3 animation-sheet briefs; no API calls.')


if __name__ == '__main__':
    main()
