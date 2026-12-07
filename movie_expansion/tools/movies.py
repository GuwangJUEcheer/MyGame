"""The seven movie dungeons as data: what to paint, what to build. Everything the art generator and the GameData patch need is read from here.

Movie 5 (失落之塔) has its monsters already in the game (tools/content_patches/add_lost_tower.py); its maps, copy and hidden-Boss rule are built from this table like the others.
Ids: copy 30001 is 雪姬忍法帖 (untouched), the movies are 30002-30008 in the order below; maps 117010000-123040000; monsters 1_000_130..., Bosses 2_100_232...
"""
from __future__ import annotations

from dataclasses import dataclass, field


@dataclass(frozen=True)
class SheetSpec:
    key: str                 # file stem of the generated sheet
    kind: str                # mob (7x5: stand, move, attack1, hit1, die1) or boss (6x6: stand, move, attack1, attack2, hit1, die1)
    character: str           # what to paint
    action_notes: str = ""   # how the movement of this body differs from a standing humanoid
    height: int = 118        # the standing figure's height in the game, px


@dataclass(frozen=True)
class FigureSpec:
    name: str
    sheet: str               # SheetSpec key
    level: int
    kind: str = "mob"        # mob, elite or boss
    scale: float = 1.0
    tint: tuple[int, int, int] | None = None
    tint_strength: float = 0.0
    speed: int = 90
    jutsu: tuple[int, ...] = ()
    hp_factor: float = 1.0
    attack_factor: float = 1.0
    defence_factor: float = 1.0
    boss_rating: str = ""
    hidden: bool = False     # the hidden Boss of the movie
    final: bool = False      # the Boss that ends the run
    middle: bool = False     # a Boss on the way


@dataclass(frozen=True)
class MapSpec:
    name: str
    plan: tuple[int, int, int]                 # snow_map_sections kinds
    mobs: tuple[str, ...]                      # figure names, equal shares
    bosses: tuple[tuple[str, int], ...]        # (figure name, section 0-2 it stands in)
    sky: tuple[tuple[int, int, int], tuple[int, int, int]]      # the sky gradient: top colour, bottom colour
    far: str
    mid: str
    near: str


@dataclass(frozen=True)
class MovieSpec:
    key: str                 # movie_expansion/<key>
    index: int               # 1-7
    name: str
    levels: tuple[int, int]
    trigger_maps: tuple[int, ...]              # ordinary maps whose monsters may open the entrance
    chance_per_10k: int
    theme: str               # one line used in the entrance announcement
    tile_style: str          # what the ledges are made of
    sheets: tuple[SheetSpec, ...]
    figures: tuple[FigureSpec, ...]
    maps: tuple[MapSpec, ...]
    hidden_chance_per_10k: int = 3000          # after the last Boss falls, this chance that the hidden Boss rises


# --- the common words of every prompt --------------------------------------------------------------------------------------------------------------------
ROWS_MOB = {
    "humanoid": ("Row 1 (7 frames): idle standing, gentle breathing and slight sway. Row 2 (7 frames): a complete walking cycle moving right. "
                 "Row 3 (7 frames): a melee attack with its weapon or fists: wind-up, swing, strike, follow-through, recover. "
                 "Row 4 (7 frames): getting hit: flinch backwards, recoil, recover to standing. "
                 "Row 5 (7 frames): dying: staggering, falling, collapsing, last frame is the settled body on the ground. "),
    "quadruped": ("Row 1 (7 frames): idle, standing on four legs, breathing, tail or head moving a little. Row 2 (7 frames): a full running cycle on four legs moving right. "
                  "Row 3 (7 frames): attack: crouch, lunge forward biting or clawing, strike, recover. Row 4 (7 frames): getting hit: recoil, stumble, recover. "
                  "Row 5 (7 frames): dying: stagger, collapse onto its side, last frame is the settled body. "),
    "flyer": ("Row 1 (7 frames): hovering in place, wings or body moving gently up and down. Row 2 (7 frames): a full flying cycle moving right. "
              "Row 3 (7 frames): attack: pull back, dive forward striking, strike, recover. Row 4 (7 frames): getting hit: knocked back, tumbling, recover to hovering. "
              "Row 5 (7 frames): dying: spiralling down, crashing, last frame is the wreck on the ground. "),
    "golem": ("Row 1 (7 frames): idle, heavy breathing, a slight sway. Row 2 (7 frames): a slow heavy walking cycle moving right. "
              "Row 3 (7 frames): attack: raise a fist, slam down, impact, recover. Row 4 (7 frames): getting hit: stagger back, recover. "
              "Row 5 (7 frames): dying: cracking, crumbling apart, last frame is the settled pile of pieces. "),
}
GRID_MOB = ("One single image: a sprite sheet with exactly 7 columns and 5 rows of equal cells, 35 cells, no grid lines, no text, no numbers, no watermark. "
            "Every cell holds the SAME character in a different animation frame: identical face, outfit, colours, proportions and weapon in every cell, always facing right, "
            "whole body fully inside the cell with room around it, feet (or the lowest part of the body) at the same height near the bottom of each cell. "
            "Flat pure bright green background everywhere, no shadows, no ground, no props, no glow reaching the cell edge. ")
GRID_BOSS = GRID_MOB.replace("7 columns and 5 rows of equal cells, 35 cells", "6 columns and 6 rows of equal cells, 36 cells")
STYLE = ("Art style: match the reference image: painted 2D side-scrolling MMO game character, clean dark outline, soft cel shading, small chibi proportions about three to four heads tall, "
         "NOT 3D, NOT photorealistic, NOT a movie poster. ")
BOSS_ROWS = ("Row 1 (6 frames): idle, menacing breathing. Row 2 (6 frames): a heavy walking cycle moving right. Row 3 (6 frames): attack1: {a1}. Row 4 (6 frames): attack2: {a2}. "
             "Row 5 (6 frames): hit reaction: flinch back, stagger, recover. Row 6 (6 frames): dying: stagger, fall, collapse, last frame is the fallen body. ")


def boss_notes(first: str, second: str) -> str:
    return BOSS_ROWS.format(a1=first, a2=second)


# Real, existing jutsu: 9523 土流壁 9525 地割 9526 岩雨 | 9515 雷兽追牙 9516 蛇雷 9517 雷龙 9518 落雷 | 9506 烈火爪 9503 灭却火炎 | 9511 风之镰 9512 大突破 9514 螺旋刃 | 9507 水碰波 9510 爆水冲波
# 9519 四柱牢之术 9522 木之锁 | 9529-9532 冰遁 (the snow Bosses')
MOVIES = (
    MovieSpec(
        "01_gelel", 1, "幻之地底遗迹", (110, 130), (112_010_000, 112_020_000, 112_030_000, 112_040_000), 300, "地底深处的格雷尔遗迹裂开了入口", "ancient carved sandstone and glowing blue crystal veins",
        (SheetSpec("gelel_soldier", "mob", "Character: a Gelel armoured soldier from the Naruto movie 'Guardians of the Crescent Moon Kingdom'-style underground ruins: a masked soldier in heavy dark steel armour with glowing blue crystal plates, holding a crystal spear.", "", 118),
         SheetSpec("gelel_golem", "mob", "Character: a Gelel energy golem: a hulking stone-and-crystal construct with a glowing blue crystal core in its chest, rocky arms, ancient carved runes.", "golem", 100),
         SheetSpec("gelel_hade", "boss", "Character: Hade (海德), the villain of an underground-ruins Naruto movie: a tall powerful ninja warlord in dark armour with glowing blue crystal pauldrons and a long cape, bare muscular arms, a stern face, a crystal-bladed greatsword.", "", 175)),
        (FigureSpec("格雷尔装甲兵", "gelel_soldier", 112, speed=95),
         FigureSpec("格雷尔重装盾兵", "gelel_soldier", 118, scale=1.3, tint=(120, 140, 170), tint_strength=0.35, speed=70, hp_factor=1.5, defence_factor=1.5, attack_factor=0.9, jutsu=(9523,)),
         FigureSpec("格雷尔能量傀儡", "gelel_golem", 122, speed=75, hp_factor=1.6, defence_factor=1.3, jutsu=(9516,)),
         FigureSpec("遗迹守卫", "gelel_golem", 126, scale=1.15, tint=(200, 170, 90), tint_strength=0.4, speed=80, attack_factor=1.2, jutsu=(9525,)),
         FigureSpec("【精英】兰克", "gelel_soldier", 124, "elite", 1.35, (80, 120, 230), 0.4, 110, (9511,), 3.0, 1.5, 1.5),
         FigureSpec("【精英】卡米拉", "gelel_soldier", 126, "elite", 1.3, (210, 80, 190), 0.4, 115, (9506, 9516), 3.0, 1.5, 1.4),
         FigureSpec("【精英】风外", "gelel_golem", 128, "elite", 1.5, (90, 210, 150), 0.4, 85, (9526,), 3.5, 1.6, 1.7),
         FigureSpec("【BOSS】海德", "gelel_hade", 130, "boss", speed=110, jutsu=(9525, 9516, 9517), boss_rating="影级", final=True),
         FigureSpec("【BOSS】海德·格雷尔强化形态", "gelel_hade", 134, "boss", 1.6, (90, 170, 255), 0.35, 100, (9526, 9517, 9518), boss_rating="影级高阶", hidden=True)),
        (MapSpec("格雷尔峡谷", (1, 2, 3), ("格雷尔装甲兵", "格雷尔重装盾兵", "格雷尔能量傀儡"), (), ((20, 30, 70), (120, 150, 200)),
                 "A far canyon wall of layered sandstone cliffs with a glowing blue crystal vein, hazy", "Rocky canyon ledges with ancient carved stone pillars and glowing blue crystals", "Dusty rubble, small crystal shards and dry grass tufts"),
         MapSpec("古代遗迹通道", (2, 4, 5), ("格雷尔装甲兵", "遗迹守卫", "格雷尔能量傀儡"), (("【精英】兰克", 1),), ((15, 20, 45), (60, 80, 130)),
                 "Far hazy corridors of an ancient ruin with tall carved pillars", "Carved sandstone walls with glowing blue rune lines, hanging stone lamps", "Broken stone slabs and rubble along the floor"),
         MapSpec("格雷尔矿脉祭坛", (6, 4, 5), ("格雷尔重装盾兵", "遗迹守卫", "格雷尔能量傀儡"), (("【精英】卡米拉", 1), ("【精英】风外", 2)), ((10, 15, 40), (40, 70, 120)),
                 "A far cavern of dark rock with huge glowing blue crystal clusters, hazy", "Mine tunnels with wooden supports, rails, and bright blue crystal veins", "Mine cart rails, crystal clusters and loose ore along the floor"),
         MapSpec("隐藏格雷尔核心", (3, 6, 5), ("格雷尔能量傀儡", "遗迹守卫"), (("【BOSS】海德", 2),), ((5, 10, 35), (30, 60, 110)),
                 "A vast cavern with a giant glowing blue crystal core floating in the distance, hazy", "A circular ruin altar chamber with giant carved pillars and blue energy conduits", "Glowing crystal debris and carved stone floor plates"))),
    MovieSpec(
        "02_moryo", 2, "魍魉篇", (130, 150), (113_010_000, 113_020_000, 113_030_000, 113_040_000), 300, "鬼之国的石像军团封印松动，入口打开了", "dark weathered stone with violet seal glyphs",
        (SheetSpec("moryo_statue", "mob", "Character: a stone statue soldier of the demon army: a grey carved-stone armoured warrior with a horned helmet and a stone halberd, cracks glowing faint violet, stiff heavy build.", "golem", 118),
         SheetSpec("moryo_wraith", "mob", "Character: a ghost guardian: a floating spectral hooded wraith with a tattered dark-violet robe, no legs (the robe fades into smoke), glowing pale eyes, long thin hands.", "flyer", 100),
         SheetSpec("moryo_boss", "boss", "Character: Moryo (魍魉), the demon lord of a Naruto movie: a huge horned demon with grey-violet skin, a mask-like face with glowing eyes, long dark hair, many thin black tentacles growing from his back, a ragged black robe.", "", 190)),
        (FigureSpec("石像士兵", "moryo_statue", 130, speed=70),
         FigureSpec("石像重甲兵", "moryo_statue", 136, scale=1.3, tint=(90, 90, 120), tint_strength=0.4, speed=60, hp_factor=1.6, defence_factor=1.6, attack_factor=0.9, jutsu=(9523,)),
         FigureSpec("幽灵守卫", "moryo_wraith", 140, speed=105, attack_factor=1.2, jutsu=(9519,)),
         FigureSpec("魔化忍者", "moryo_wraith", 144, scale=1.15, tint=(190, 60, 80), tint_strength=0.4, speed=115, attack_factor=1.3, jutsu=(9522,)),
         FigureSpec("【精英】黄泉部下", "moryo_wraith", 142, "elite", 1.4, (200, 190, 80), 0.4, 115, (9519, 9522), 3.0, 1.5, 1.4),
         FigureSpec("【精英】石像军团统领", "moryo_statue", 146, "elite", 1.55, (210, 170, 70), 0.35, 75, (9526, 9525), 3.5, 1.6, 1.8),
         FigureSpec("【BOSS】魍魉", "moryo_boss", 150, "boss", speed=110, jutsu=(9519, 9522, 9526), boss_rating="影级高阶", final=True),
         FigureSpec("【BOSS】魍魉·完全体", "moryo_boss", 154, "boss", 1.5, (255, 90, 90), 0.3, 105, (9522, 9526, 9517), boss_rating="影级巅峰", hidden=True)),
        (MapSpec("鬼之国荒野", (1, 2, 3), ("石像士兵", "幽灵守卫", "石像重甲兵"), (), ((40, 25, 60), (150, 100, 120)),
                 "A far barren wasteland with jagged black mountains under a dim violet sky, hazy", "Dead trees and a ruined stone shrine gate with violet-lit torches", "Dry cracked ground, bone fragments and small stone cairns"),
         MapSpec("石像军团战场", (2, 4, 5), ("石像士兵", "石像重甲兵", "魔化忍者"), (("【精英】黄泉部下", 1),), ((30, 20, 50), (110, 80, 110)),
                 "A far field of hundreds of stone statue soldiers standing in rows, hazy", "Rows of cracked stone statues, broken weapons and torn banners", "Fallen statue parts and rubble along the ground"),
         MapSpec("封印神殿", (6, 4, 5), ("幽灵守卫", "魔化忍者", "石像重甲兵"), (("【精英】石像军团统领", 1),), ((20, 15, 45), (80, 60, 110)),
                 "A far giant temple hall with huge stone columns, hazy violet", "A dark stone temple interior with glowing violet seal circles on the walls, hanging chains", "Stone steps, chains and glowing seal fragments on the floor"),
         MapSpec("魍魉封印深处", (3, 6, 5), ("幽灵守卫", "魔化忍者"), (("【BOSS】魍魉", 2),), ((10, 8, 30), (60, 40, 90)),
                 "A vast black void with a giant glowing violet sealing circle in the distance, hazy", "A ruined sealing chamber with enormous chained stone pillars and violet light", "Black tendril roots and cracked glowing seal stones along the floor"))),
    MovieSpec(
        "03_bonds", 3, "羁绊", (150, 170), (115_080_000, 115_090_000, 115_100_000, 115_110_000), 300, "空中要塞的舷梯放了下来，入口打开了", "riveted steel plating with dark-violet energy seams",
        (SheetSpec("bonds_soldier", "mob", "Character: a Sky Country ninja soldier: a ninja in light steel-grey armour with a rebreather mask and a back-mounted thruster pack, holding a short energy blade.", "", 118),
         SheetSpec("bonds_flyer", "mob", "Character: a flying sky ninja riding a small winged glider board: a lean ninja crouched on a glowing glider with two small wings and a thruster.", "flyer", 110),
         SheetSpec("bonds_shinno", "boss", "Character: Shinno (神农), the villain of a Naruto movie: a tall elegant man in a long dark coat with a high collar, white-grey long hair, a calm cold face, dark chakra swirling around one hand.", "", 180),
         SheetSpec("bonds_zero", "boss", "Character: the Zero-Tails (零尾), a gigantic monstrous beast of black dark chakra: a hulking black body with glowing red eyes, a wide fanged mouth, a long mane, and many writhing black tentacles; it moves on thick arms and legs.", "", 230)),
        (FigureSpec("空忍士兵", "bonds_soldier", 150, speed=100),
         FigureSpec("空忍重装兵", "bonds_soldier", 156, scale=1.3, tint=(110, 120, 150), tint_strength=0.35, speed=70, hp_factor=1.5, defence_factor=1.5, attack_factor=0.9, jutsu=(9523,)),
         FigureSpec("飞行空忍", "bonds_flyer", 160, speed=130, attack_factor=1.2, jutsu=(9511,)),
         FigureSpec("暗黑查克拉生物", "bonds_flyer", 164, scale=1.2, tint=(110, 40, 160), tint_strength=0.55, speed=120, attack_factor=1.4, jutsu=(9514,)),
         FigureSpec("【精英】空忍队长", "bonds_soldier", 160, "elite", 1.4, (230, 190, 70), 0.35, 115, (9511, 9514), 3.0, 1.5, 1.5),
         FigureSpec("【精英】暗黑查克拉强化忍者", "bonds_soldier", 166, "elite", 1.4, (150, 50, 200), 0.5, 120, (9516, 9517), 3.5, 1.7, 1.5),
         FigureSpec("【BOSS】神农", "bonds_shinno", 170, "boss", speed=115, jutsu=(9511, 9514, 9517), boss_rating="影级高阶", final=True),
         FigureSpec("【BOSS】零尾", "bonds_zero", 175, "boss", speed=95, jutsu=(9526, 9518, 9517), boss_rating="影级巅峰", hidden=True)),
        (MapSpec("空忍前线", (1, 2, 3), ("空忍士兵", "飞行空忍", "空忍重装兵"), (), ((70, 110, 180), (200, 215, 235)),
                 "Far floating cloud islands with tiny steel airships in a bright sky, hazy", "A steel sky-fortress dock with cannons, banners and signal lamps over clouds", "Cloud wisps, steel railings and rope coils along the deck"),
         MapSpec("空中要塞", (2, 4, 5), ("空忍士兵", "空忍重装兵", "飞行空忍"), (("【精英】空忍队长", 1),), ((50, 80, 140), (170, 190, 220)),
                 "A far giant flying fortress silhouette among clouds, hazy", "Riveted steel corridors with big windows to the sky and hanging lamps", "Steel plates, pipes and steam vents along the floor"),
         MapSpec("暗黑查克拉实验室", (6, 4, 5), ("暗黑查克拉生物", "飞行空忍", "空忍重装兵"), (("【精英】暗黑查克拉强化忍者", 1),), ((25, 15, 45), (80, 50, 110)),
                 "A far dark laboratory hall with huge glass tubes of purple chakra, hazy", "A laboratory with glowing purple chakra tanks, cables and operating tables", "Cables, broken glass tubes and purple puddles along the floor"),
         MapSpec("隐藏零尾巢穴", (3, 6, 5), ("暗黑查克拉生物", "飞行空忍"), (("【BOSS】神农", 2),), ((15, 5, 30), (70, 20, 80)),
                 "A vast cavern filled with swirling black and red dark chakra mist, hazy", "A giant circular chamber with black tentacle roots and red glowing cracks in the walls", "Black roots, red embers and cracked steel floor plates"))),
    MovieSpec(
        "04_will_of_fire", 4, "火之意志的继承者", (160, 180), (115_120_000, 115_130_000, 115_140_000, 115_150_000), 300, "须弥山的禁术研究基地打开了暗门", "stained concrete and rusted metal with red forbidden-seal lines",
        (SheetSpec("wof_guard", "mob", "Character: a forbidden-jutsu guard: a masked ninja in a dark-red hooded cloak with red seal tattoos glowing on the mask and hands, holding twin kunai.", "", 118),
         SheetSpec("wof_wolf", "mob", "Character: a synthetic chimera wolf: a lean grey wolf with sewn seams and metal staples across its body, one extra mismatched eye, a spiked spine.", "quadruped", 80),
         SheetSpec("wof_bird", "mob", "Character: a synthetic chimera bird: a large raven-like bird with mismatched metal-and-feather wings, stitched seams and a glowing red eye.", "flyer", 90),
         SheetSpec("wof_hiruko", "boss", "Character: Hiruko (卑留呼), the villain of a Naruto movie: a tall man in a black high-collared coat with a hood, grey skin, glowing red sealing marks, a cold cruel face, hands forming seals.", "", 180),
         SheetSpec("wof_chimera", "boss", "Character: a giant chimera synthetic beast: a monstrous body fused from a lion, a bear and a snake, a lion head with a bear's massive arms, a snake as a tail, stitched seams and glowing red sealing marks all over.", "", 220)),
        (FigureSpec("禁术守卫", "wof_guard", 160, speed=100),
         FigureSpec("合成狼", "wof_wolf", 164, speed=130, attack_factor=1.2, jutsu=(9516,)),
         FigureSpec("合成鸟", "wof_bird", 168, speed=125, attack_factor=1.2, jutsu=(9511,)),
         FigureSpec("合成实验体", "wof_wolf", 172, scale=1.4, tint=(180, 60, 60), tint_strength=0.45, speed=100, hp_factor=1.6, attack_factor=1.3, jutsu=(9525,)),
         FigureSpec("【精英】壹", "wof_guard", 168, "elite", 1.35, (230, 80, 80), 0.4, 115, (9503,), 3.0, 1.5, 1.4),
         FigureSpec("【精英】贰", "wof_guard", 172, "elite", 1.4, (80, 150, 230), 0.4, 115, (9507, 9510), 3.0, 1.5, 1.5),
         FigureSpec("【精英】叁", "wof_guard", 176, "elite", 1.45, (90, 210, 120), 0.4, 110, (9512, 9514), 3.5, 1.6, 1.6),
         FigureSpec("【BOSS】卑留呼", "wof_hiruko", 180, "boss", speed=115, jutsu=(9503, 9510, 9512), boss_rating="影级高阶", final=True),
         FigureSpec("【BOSS】巨型奇美拉合成兽", "wof_chimera", 185, "boss", speed=90, jutsu=(9526, 9525, 9506), boss_rating="影级巅峰", hidden=True)),
        (MapSpec("须弥山外围", (1, 2, 3), ("禁术守卫", "合成狼", "合成鸟"), (), ((60, 70, 110), (190, 150, 140)),
                 "Far misty mountains with a huge mountain-top temple complex, hazy", "Rocky mountain paths with stone lanterns, a concrete bunker entrance and barbed fences", "Gravel, rusted barrels and dry grass tufts"),
         MapSpec("禁术研究基地", (2, 4, 5), ("禁术守卫", "合成实验体", "合成鸟"), (("【精英】壹", 1),), ((35, 30, 45), (110, 70, 80)),
                 "A far hazy industrial hall with huge pipes and cages", "A research base: concrete walls, steel cages with chimera specimens, hanging red lamps", "Pipes, cables, cages and stained floor plates"),
         MapSpec("鬼芽罗仪式场", (6, 4, 5), ("合成狼", "合成实验体", "禁术守卫"), (("【精英】贰", 1), ("【精英】叁", 2)), ((30, 15, 35), (110, 40, 60)),
                 "A far dark cave with a giant red glowing ritual circle on the floor, hazy", "A ritual cave with stone altars, chains and red seal lines on the walls", "Bones, candles and glowing red seal fragments"),
         MapSpec("隐藏合成兽巢穴", (3, 6, 5), ("合成实验体", "合成鸟"), (("【BOSS】卑留呼", 2),), ((20, 8, 25), (90, 30, 50)),
                 "A vast cavern with huge stitched flesh-and-metal growths, hazy red", "A monster's lair with giant cages, bone piles and glowing red veins in the walls", "Bones, stitched flesh fragments and red embers"))),
    MovieSpec(
        "05_lost_tower", 5, "失落之塔", (140, 160), (111_010_000, 111_020_000, 111_030_000, 111_040_000), 300, "楼兰的沙海里露出了古塔的入口", "sun-baked sandstone blocks with bronze trim and cyan dragon-vein light",
        (SheetSpec("lanran_puppet_soldier", "mob", "", "", 118), SheetSpec("lanran_spider_puppet", "mob", "", "crawler", 70), SheetSpec("anrokuzan_boss", "boss", "", "", 175)),
        (FigureSpec("楼兰傀儡士兵", "lanran_puppet_soldier", 142, speed=95),
         FigureSpec("重装机关傀儡", "lanran_puppet_soldier", 148, scale=1.3, tint=(110, 130, 170), tint_strength=0.35, speed=70, hp_factor=1.5, defence_factor=1.5, attack_factor=0.9, jutsu=(9523,)),
         FigureSpec("傀儡蜘蛛", "lanran_spider_puppet", 146, speed=125, hp_factor=0.9, attack_factor=1.1),
         FigureSpec("龙脉守卫", "lanran_puppet_soldier", 152, scale=1.1, tint=(70, 220, 230), tint_strength=0.45, speed=100, attack_factor=1.2, jutsu=(9516,)),
         FigureSpec("【精英】高阶蜘蛛傀儡", "lanran_spider_puppet", 150, "elite", 1.5, (230, 190, 70), 0.35, 130, (9515,), 3.0, 1.5, 1.5),
         FigureSpec("【精英】龙脉重装傀儡", "lanran_puppet_soldier", 156, "elite", 1.55, (60, 210, 225), 0.4, 75, (9526, 9517), 3.5, 1.6, 1.8),
         FigureSpec("【BOSS】百足·安禄山", "anrokuzan_boss", 160, "boss", speed=110, jutsu=(9525, 9517, 9518), boss_rating="影级高阶", final=True),
         FigureSpec("【BOSS】安禄山·龙脉巨型傀儡", "anrokuzan_boss", 165, "boss", 1.7, (80, 230, 190), 0.3, 100, (9526, 9518, 9517), boss_rating="影级巅峰", hidden=True)),
        (MapSpec("楼兰古城", (1, 2, 3), ("楼兰傀儡士兵", "傀儡蜘蛛", "重装机关傀儡"), (), ((235, 170, 110), (250, 225, 175)),
                 "A far desert city skyline of sandstone towers and domes with dunes, hazy warm", "Sandstone city walls, arched gateways, hanging cloth awnings and palm trees", "Sand drifts, broken pottery and dry shrubs"),
         MapSpec("楼兰高塔", (2, 4, 5), ("楼兰傀儡士兵", "龙脉守卫", "傀儡蜘蛛"), (("【精英】高阶蜘蛛傀儡", 1),), ((190, 130, 90), (230, 190, 140)),
                 "A far giant ancient tower rising above a desert, hazy", "The inside of an ancient sandstone tower with carved pillars, bronze braziers and spiral stairs", "Sandstone blocks, bronze fittings and puppet parts on the floor"),
         MapSpec("龙脉动力室", (6, 4, 5), ("龙脉守卫", "重装机关傀儡", "傀儡蜘蛛"), (("【精英】龙脉重装傀儡", 1),), ((15, 40, 55), (60, 130, 140)),
                 "A far underground chamber with huge cyan glowing energy conduits, hazy", "A machinery hall with bronze gears, cyan dragon-vein energy pipes and puppet assembly racks", "Gears, pipes and cyan energy puddles on the floor"),
         MapSpec("隐藏龙脉核心", (3, 6, 5), ("龙脉守卫", "傀儡蜘蛛"), (("【BOSS】百足·安禄山", 2),), ((8, 30, 45), (40, 110, 120)),
                 "A vast cavern with a gigantic glowing cyan dragon-vein crystal core, hazy", "A circular core chamber of bronze machinery wrapped around a cyan energy core", "Bronze debris and glowing cyan crystal shards"))),
    MovieSpec(
        "06_blood_prison", 6, "血狱", (170, 190), (115_160_000, 115_170_000, 115_180_000, 115_190_000), 300, "鬼灯城的牢门打开了，入口出现", "dark iron bars and bone-white stone with blood-red glow",
        (SheetSpec("prison_guard", "mob", "Character: a Hozuki Castle guard: a masked ninja in black-and-red prison guard uniform with a high collar and a heavy iron club, a metal grille mask.", "", 118),
         SheetSpec("prison_demon", "mob", "Character: a monster from the Box of Ultimate Bliss: a hunched pale-skinned demon with long thin limbs, a gaping toothy mouth and glowing red eyes, ragged chains hanging from its arms.", "quadruped", 100),
         SheetSpec("prison_muui", "boss", "Character: Mui (无为), a Naruto-movie prison warden villain: a huge hulking man in a blood-stained prison warden coat with an iron mask covering his mouth, bare scarred arms, huge iron knuckle gloves.", "", 190),
         SheetSpec("prison_satori", "boss", "Character: Satori (悟), the final villain of a Naruto movie: a tall man in a long dark-red coat with a high collar, short messy hair, glowing red eyes, a wicked grin, dark chakra wings of red-black light on his back.", "", 190)),
        (FigureSpec("鬼灯城守卫", "prison_guard", 170, speed=100),
         FigureSpec("暴动囚犯", "prison_guard", 174, scale=1.05, tint=(230, 140, 60), tint_strength=0.45, speed=115, attack_factor=1.2, jutsu=(9506,)),
         FigureSpec("魔化囚犯", "prison_demon", 178, speed=125, attack_factor=1.3, jutsu=(9515,)),
         FigureSpec("极乐之箱魔物", "prison_demon", 182, scale=1.3, tint=(190, 50, 60), tint_strength=0.4, speed=110, hp_factor=1.6, attack_factor=1.4, jutsu=(9517,)),
         FigureSpec("【精英】监狱精英守卫", "prison_guard", 178, "elite", 1.4, (210, 190, 90), 0.4, 110, (9512, 9526), 3.0, 1.5, 1.6),
         FigureSpec("【精英】强化魔化忍者", "prison_demon", 184, "elite", 1.5, (120, 60, 200), 0.45, 125, (9518, 9517), 3.5, 1.7, 1.5),
         FigureSpec("【BOSS】无为", "prison_muui", 182, "boss", speed=95, jutsu=(9525, 9526, 9523), boss_rating="影级高阶", middle=True),
         FigureSpec("【BOSS】悟", "prison_satori", 188, "boss", speed=120, jutsu=(9517, 9518, 9515), boss_rating="影级巅峰", final=True),
         FigureSpec("【BOSS】悟·强化形态", "prison_satori", 192, "boss", 1.5, (255, 60, 60), 0.4, 115, (9518, 9517, 9506), boss_rating="准超影", hidden=True)),
        (MapSpec("鬼灯城外围", (1, 2, 3), ("鬼灯城守卫", "暴动囚犯", "魔化囚犯"), (), ((40, 30, 50), (150, 90, 90)),
                 "Far hazy castle walls and watchtowers of a dark fortress on a cliff under a blood-orange sky", "Fortress outer walls with iron gates, watchtowers and searchlights", "Rubble, barbed wire and iron barrels"),
         MapSpec("监狱牢房", (2, 4, 5), ("鬼灯城守卫", "暴动囚犯", "魔化囚犯"), (("【BOSS】无为", 1), ("【精英】监狱精英守卫", 2)), ((30, 20, 35), (100, 60, 70)),
                 "Far rows of iron-barred prison cells receding into darkness, hazy", "A prison block: iron cell bars, stone walls, hanging lamps and chains", "Broken cell doors, chains and scattered bones"),
         MapSpec("极乐之箱祭坛", (6, 4, 5), ("极乐之箱魔物", "魔化囚犯", "鬼灯城守卫"), (("【精英】强化魔化忍者", 1),), ((25, 10, 30), (110, 30, 60)),
                 "A far dark hall with a gigantic glowing red box-shaped altar, hazy", "An altar chamber with huge chains, bone-white pillars and red glowing seal lines", "Bones, chains and red glowing cracks in the floor"),
         MapSpec("隐藏极乐空间", (3, 6, 5), ("极乐之箱魔物", "魔化囚犯"), (("【BOSS】悟", 2),), ((15, 5, 25), (90, 20, 50)),
                 "A vast red-black void with floating shards of bone and light, hazy", "A surreal chamber of floating stone slabs, red light pillars and dark chains", "Red-black light shards and floating debris"))),
    MovieSpec(
        "07_road_to_ninja", 7, "忍者之路", (190, 200), (115_200_000, 115_210_000, 115_340_000, 115_380_000), 300, "镜面的另一侧，异世界的木叶入口出现了", "mirror-polished dark stone with orange swirling light",
        (SheetSpec("rtn_ninja", "mob", "Character: a mirror-world Konoha ninja: a ninja in a dark-grey mirrored version of a leaf-village uniform with a swirled orange mask, holding a kunai.", "", 118),
         SheetSpec("rtn_tiger", "mob", "Character: the White Tiger (白虎) of the nine-faced beast: a big white tiger with black stripes, glowing orange eyes and orange swirl markings, powerful claws.", "quadruped", 90),
         SheetSpec("rtn_bird", "mob", "Character: the Vermilion Bird (朱雀) of the nine-faced beast: a large crimson firebird with long flame-like tail feathers, glowing orange eyes and orange swirl markings.", "flyer", 100),
         SheetSpec("rtn_menma", "boss", "Character: a mysterious young masked ninja villain: a young man in a long dark-grey coat with a high collar, wearing a swirled orange-and-black full-face mask with a single eye hole, dark messy hair, a glowing orange spiral energy sphere in his open hand, calm menacing stance.", "", 180),
         SheetSpec("rtn_blackfox", "boss", "Character: the black nine-tailed fox: a gigantic black fox with nine long tails, glowing red eyes, jagged black-and-orange fur markings and a wide fanged snarl.", "", 230)),
        (FigureSpec("镜像忍者", "rtn_ninja", 190, speed=105),
         FigureSpec("白虎", "rtn_tiger", 192, speed=135, attack_factor=1.2, jutsu=(9515,)),
         FigureSpec("朱雀", "rtn_bird", 194, speed=130, attack_factor=1.25, jutsu=(9503,)),
         FigureSpec("【精英】玄武", "rtn_tiger", 196, "elite", 1.6, (60, 80, 110), 0.55, 85, (9523, 9526), 3.5, 1.6, 2.0),
         FigureSpec("【精英】镜像忍者队长", "rtn_ninja", 197, "elite", 1.45, (240, 140, 50), 0.45, 120, (9514, 9512), 3.0, 1.5, 1.5),
         FigureSpec("【BOSS】面麻", "rtn_menma", 198, "boss", speed=125, jutsu=(9514, 9516, 9518), boss_rating="准超影", final=True),
         FigureSpec("【BOSS】黑色九尾", "rtn_blackfox", 200, "boss", speed=110, jutsu=(9526, 9517, 9518), boss_rating="超影", hidden=True)),
        (MapSpec("镜像木叶", (1, 2, 3), ("镜像忍者", "白虎", "朱雀"), (), ((60, 30, 20), (230, 150, 70)),
                 "A far mirrored leaf village skyline with the Hokage rock under an orange swirling sky, hazy", "Leaf-village houses and rooftops reflected and cracked like mirror glass, with orange lanterns", "Mirror shards, leaves and broken roof tiles"),
         MapSpec("异世界森林", (2, 4, 5), ("镜像忍者", "白虎", "朱雀"), (("【精英】镜像忍者队长", 1),), ((50, 30, 25), (200, 120, 60)),
                 "A far dark forest of twisted trees under orange spiral clouds, hazy", "A mirrored forest with giant trees and floating orange light motes", "Roots, glowing orange mushrooms and mirror shards"),
         MapSpec("面麻战场", (6, 4, 5), ("白虎", "朱雀", "镜像忍者"), (("【精英】玄武", 1),), ((40, 20, 30), (170, 90, 60)),
                 "A far cracked battlefield with floating islands and orange swirls in the sky, hazy", "A ruined battlefield of cracked stone platforms with orange energy leaking from fissures", "Craters, cracked stone and orange embers"),
         MapSpec("隐藏九面兽空间", (3, 6, 5), ("白虎", "朱雀"), (("【BOSS】面麻", 2),), ((25, 10, 20), (130, 60, 50)),
                 "A vast mirror-void with nine giant glowing animal faces in the distance, hazy", "A circular mirror chamber with huge floating stone masks and orange swirling light", "Mirror shards and orange light motes"))),
)
BY_KEY = {movie.key: movie for movie in MOVIES}
