"""土之国: four new maps behind 水之国大门, six new monsters and the 土影 world Boss (all art cloned from existing ones)."""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(r"C:/Users/tani/gameProject/一键端2.2.3")
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "tuzhiguo-land-of-earth"

# new map id -> (source map, name, portal rewrites {portal key: (target map, target portal name)})
MAPS = {
    113010000: (105010000, "土之国大门", {"1": (112010000, "east02"), "2": (113040000, "east00"),
                                          "3": (113020000, "west00"), "4": (113030000, "west00")}),
    113020000: (105020000, "岩隐边境", {"0": (113010000, "west00")}),
    113030000: (105030000, "砂岩峡谷", {"0": (113010000, "west01")}),
    113040000: (105040000, "土影之殿", {"0": (113010000, "east00")}),
}
REQUIRED_LEVEL = 100
# new monster id -> (art/stat source, name, level)
MOBS = {
    1000049: (1000019, "岩甲土蛊", 122),
    1000050: (1000020, "磐岩之蝎", 124),
    1000051: (1000022, "岩犬傀儡", 126),
    1000052: (1000023, "石镜傀儡", 128),
    1000053: (1000025, "熔岩蜘蛛", 130),
    1000054: (1000026, "炎岩雷鸟", 132),
}
BOSS_ID, BOSS_SOURCE, BOSS_NAME, BOSS_LEVEL, BOSS_SCALE = 2100024, 2100023, "【BOSS】土影", 140, 1.8
BASE_LEVEL, BASE_STATS = 118, {"maxHP": 50443, "atk": 4825, "def": 740, "exp": 4200, "eva": 1870, "bsk": 449}
# life entries of the cloned maps -> new templates (elites become ordinary monsters)
LIFE_MAP = {"1000017": "1000049", "1000018": "1000050", "1000019": "1000051", "1000020": "1000052",
            "2000011": "1000053", "2000012": "1000053", "2000013": "1000054", "2000014": "1000054",
            "2000015": "1000054", "2100004": str(BOSS_ID)}
# the new portal in 水之国大门 that leads into 土之国
OLD_HUB, OLD_HUB_PORTAL = 112010000, ("4", "east02", 113010000, "west02")


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return

    def parse(blob):
        return amf.Parser(zlib.decompress(blob)).value()

    def pack(obj):
        return zlib.compress(amf.write(obj))

    def clone(obj):
        return amf.Parser(amf.write(obj)).value()

    def get(node, key):
        return dict(node.dynamic)[key]

    def set_field(node, key, value):
        node.dynamic[:] = [(k, value if k == key else v) for k, v in node.dynamic]

    root = amf.Parser(DAT.read_bytes()).value()
    sections = dict(root.dynamic)
    mob_section, strings = sections["Mob"], dict(sections["String"].dynamic)
    map_section = sections["Map1"]
    mob_blobs, map_blobs = dict(mob_section.dynamic), dict(map_section.dynamic)
    for new_id in (*MOBS, BOSS_ID):
        assert str(new_id) not in mob_blobs, new_id
    for new_id in MAPS:
        assert str(new_id) not in map_blobs, new_id

    def add_name(kind, key, field, name):
        names = parse(strings[kind])
        entry = clone(get(names, next(iter(dict(names.dynamic)))))
        entry.dynamic[:] = [(field, name)]
        names.dynamic.append((str(key), entry))
        strings_section = sections["String"]
        strings_section.dynamic[:] = [(k, pack(names) if k == kind else v) for k, v in strings_section.dynamic]
        strings[kind] = pack(names)

    # monsters
    for new_id, (source_id, name, level) in MOBS.items():
        mob = parse(mob_blobs[str(source_id)])
        info = get(mob, "info")
        factor = 1.07 ** (level - BASE_LEVEL)
        for field, base in BASE_STATS.items():
            set_field(info, field, round(base * factor))
        set_field(info, "level", level)
        mob_section.dynamic.append((str(new_id), pack(mob)))
        add_name("Mob", new_id, "name", name)
    boss = parse(mob_blobs[str(BOSS_SOURCE)])
    boss_info = get(boss, "info")
    for field in ("maxHP", "atk", "def", "exp", "eva", "bsk"):
        if field in dict(boss_info.dynamic):
            set_field(boss_info, field, round(dict(boss_info.dynamic)[field] * BOSS_SCALE))
    set_field(boss_info, "level", BOSS_LEVEL)
    mob_section.dynamic.append((str(BOSS_ID), pack(boss)))
    add_name("Mob", BOSS_ID, "name", BOSS_NAME)

    # maps
    boss_spot = None
    for new_id, (source_id, name, portals) in MAPS.items():
        game_map = parse(map_blobs[str(source_id)])
        info = get(game_map, "info")
        set_field(info, "reqLevel", REQUIRED_LEVEL)
        portal_table = get(game_map, "portal")
        for key, (target_map, target_name) in portals.items():
            entry = get(portal_table, key)
            set_field(entry, "tm", target_map)
            set_field(entry, "tn", target_name)
        life = get(game_map, "life")
        kept = []
        for _, entry in life.dynamic:
            fields = dict(entry.dynamic)
            if fields.get("type") != "m":
                continue
            new_mob = LIFE_MAP.get(str(fields["id"]), str(fields["id"]))
            set_field(entry, "id", new_mob)
            if new_mob == str(BOSS_ID):
                boss_spot = (fields["x"], fields["y"])
            kept.append(entry)
        life.dynamic[:] = [(str(index), entry) for index, entry in enumerate(kept, 1)]
        map_section.dynamic.append((str(new_id), pack(game_map)))
        add_name("Map", new_id, "mapName", name)
        print(new_id, name, "monsters", len(kept), "portals", {k: (v[0], v[1]) for k, v in portals.items()})
    assert boss_spot is not None

    # the way in: one more portal in 水之国大门 (placed beside the last one)
    hub = parse(map_blobs[str(OLD_HUB)])
    portal_table = get(hub, "portal")
    key, portal_name, target_map, target_name = OLD_HUB_PORTAL
    entry = clone(get(portal_table, "2"))
    set_field(entry, "pn", portal_name)
    set_field(entry, "tm", target_map)
    set_field(entry, "tn", target_name)
    set_field(entry, "x", 2330)
    set_field(entry, "y", 238)
    portal_table.dynamic.append((key, entry))
    map_section.dynamic[:] = [(k, pack(hub) if k == str(OLD_HUB) else v) for k, v in map_section.dynamic]

    # the 土影 world-Boss entry
    etc = dict(sections["Etc"].dynamic)
    boss_wang = parse(etc["BossWang"])
    entries = get(boss_wang, "boss")
    template = clone(get(entries, "10"))
    set_field(template, "mobid", BOSS_ID)
    set_field(template, "mapid", 113040000)
    set_field(template, "x", boss_spot[0])
    set_field(template, "y", boss_spot[1])
    set_field(template, "mobDesc", "土影，岩隐村的守护者，以尘遁·原界剥离闻名，他的忍术能把一切化为尘埃。")
    set_field(template, "dropDesc", "一定概率获得130至140级高级装备、各类精魄、稀有通灵兽、商城道具，以及轮回精魄和卡片")
    entries.dynamic.append(("11", template))
    sections["Etc"].dynamic[:] = [
        (k, pack(boss_wang) if k == "BossWang" else v) for k, v in sections["Etc"].dynamic
    ]
    print("boss", BOSS_NAME, "at", boss_spot)

    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    print("sha256", digest)
    if not apply:
        print("validated; use --apply to write")
        return
    DAT.write_bytes(data)
    manifest["runtimeGameDataSha256"] = digest
    manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched")


main()
