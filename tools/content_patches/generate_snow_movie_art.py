"""Paints the art of the 雪姬忍法帖 dungeon (BytePlus ModelArk, Seedream 5.5): four maps, three kinds of snow ninja, three bosses and the final boss.

The story it follows (the first Naruto movie, 2004): a film crew with the actress Yukie, who is really the princess of the Land of Snow, is attacked on the coast by
armoured snow ninja of her uncle Doto; his armoured train hunts them through a tunnel; Doto takes the princess to his fortress, where the heroes are jailed and
break out; the henchmen Nadare Roga, Fubuki Kakuyoku and Mizore Fuyukuma fall one after another; Doto reaches the Rainbow Ice Wall, where the heat machine that
would turn the land from snow to spring stands, and the last fight is there.

python generate_snow_movie_art.py [name ...]     no names = everything; existing pictures are kept (delete one to paint it again).
The key is read from ARK_API_KEY. Pictures go to output/imagegen/snow-movie/originals/<name>.png (git-ignored); style references are in refs/.
"""
import base64
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/snow-movie'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'dola-seedream-5-5-261028'
THREADS = 4
MAP_SIZE, FIGURE_SIZE = '2304x1728', '2048x2048'

MAP_STYLE = ('Side-scrolling online-game background in a clean cartoon painting style, wide view, a flat walkable ground strip across the lower fifth of the picture '
             'where characters can stand, the scenery behind it, nothing standing on the ground strip, no characters, no text, no watermark. ')
FIGURE_STYLE = ('A single cute chibi online-game character sprite, big head and small body like the first reference (the same chibi proportions and clean cartoon shading), '
                'full body from head to feet, standing, side-on three-quarter view facing left, centred, filling most of the picture, on a plain pure BLACK background, '
                'no shadow on the ground, no text, no watermark. ')
MAPS = {
    'map1_coast': 'A frozen coast in the Land of Snow at dusk: grey-blue sea with floating ice, snow-covered rocky cliffs, pale lilac sky, a film set left on the beach '
                  '(a tripod camera, a reflector board, a wrecked wooden boat half buried in snow), footprints in the snow.',
    'map2_tunnel': 'A railway tunnel cut through a snowy mountain: a rough stone tunnel mouth with icicles, steel railway tracks along the ground strip, hanging lanterns, '
                   'in the far distance the snowy daylight at the tunnel exit, and a heavy black armoured train wagon with rows of small crank-operated kunai launchers parked on the left.',
    'map3_fortress': 'The inside of an ice-and-steel fortress: riveted steel walls and blue-white ice, barred prison cells along the back wall, glowing blue lamps, '
                     'a huge open hangar door at the right showing a dark airship docked in the night sky.',
    'map4_ice_wall': 'A vast crystal cave called the Rainbow Ice Wall: a gigantic vertical wall of ice that glows in rainbow colours, pale blue crystals growing from the ground and ceiling, '
                     'a big brass-and-steel heat-generator machine with pipes and a glowing orange core standing at the back, fog on the floor.',
}
MOBS = {
    'mob_armour_ninja': 'A snow ninja soldier in white and pale-blue segmented chakra armour plates, a fur-trimmed hood, a metal face mask, holding a short spear.',
    'mob_launcher_ninja': 'A snow ninja gunner in dark grey armour with a fur collar, carrying on his back a heavy crank-operated multi-barrel kunai launcher, a goggle mask.',
    'mob_ice_blade': 'A fast snow ninja in a slim white-and-teal ninja suit with a scarf, holding two short curved blades made of ice, a flat cap with a headband, a sly grin.',
    'mob_snow_wolf': 'A snow wolf, a ninja hound: a large fluffy white-and-grey wolf with a steel collar and a tiny headband, bared teeth, four legs, side-on facing left.',
    'mob_seal_priest': 'A snow ninjutsu caster in a long white robe with blue patterns, a tall pointed straw hat with a paper charm over his eyes, wide sleeves, a prayer-bead necklace.',
    'mob_heat_machine': 'A small clanking steam-powered guard machine of brass and steel with a glowing orange core in its chest, short stubby legs and two pincer arms, steam coming from its back.',
}
BOSSES = {
    'boss_nadare_roga': 'A lean fierce man, one of the three snow-country henchmen, in grey-blue segmented chakra armour with a steel forehead protector, a thick wolf-fur collar and a wolf-head '
                        'shoulder guard, short dark hair, steel claw gauntlets on both hands, a cold grin.',
    'boss_fubuki': 'A fierce young kunoichi, one of the three snow-country henchmen, in grey-blue segmented chakra armour with crane-wing shaped blade-like shoulder plates, '
                   'a steel forehead protector with two small pink cat-ear shaped ornaments, short pink-brown hair, a pair of slim steel fighting fans in her hands, a sly smile.',
    'boss_mizore': 'A huge burly man, one of the three snow-country henchmen, in thick grey-blue chakra armour with a heavy bear-pelt cloak over the shoulders, a steel forehead protector, '
                   'a scarred stern face with small angry eyes, carrying a big iron war hammer. Draw him larger than the others.',
    'boss_doto': 'A tall commanding villain in heavy dark-silver and deep-blue chakra armour with a long cape and a high collar, long dark hair, a cold, proud face, '
                 'a crystal necklace in one hand, a faint blue chakra aura around him; the usurper uncle and final boss. Draw him larger than the others.',
}
FIGURES = {**MOBS, **BOSSES}


def data(name: str) -> str:
    return 'data:image/png;base64,' + base64.b64encode((ART / 'refs' / name).read_bytes()).decode()


def request(api_key: str, images: list[str], prompt: str, size: str) -> bytes:
    body = {'model': MODEL, 'image': images, 'prompt': prompt, 'size': size, 'response_format': 'b64_json', 'watermark': False}
    call = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                  headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    for attempt in range(3):
        try:
            with urllib.request.urlopen(call, timeout=300) as response:
                return base64.b64decode(json.load(response)['data'][0]['b64_json'])
        except OSError:
            if attempt == 2:
                raise


def paint(api_key: str, name: str) -> None:
    target = ART / f'originals/{name}.png'
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    if name in MAPS:
        picture = request(api_key, [], MAP_STYLE + MAPS[name], MAP_SIZE)
    else:
        references = [data('ref-player.png'), data('ref-Mob_2100090.png')]
        picture = request(api_key, references, FIGURE_STYLE + FIGURES[name]
                          + ' The second reference only shows the game\'s rendering style; do not copy its character.', FIGURE_SIZE)
    target.write_bytes(picture)
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    known = {**MAPS, **FIGURES}
    unknown = [name for name in names if name not in known]
    if unknown:
        raise SystemExit(f'Unknown picture(s): {unknown}; known: {list(known)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(THREADS) as pool:
        list(pool.map(lambda name: paint(api_key, name), names or list(known)))


if __name__ == '__main__':
    main(sys.argv[1:])
