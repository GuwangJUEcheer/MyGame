"""Pack model-painted Land of Earth art into isolated, reversible runtime assets.

Default builds candidates and resource previews. --apply backs up before installing.
No server logic, player saves, editor workspace, or shared source artwork is changed.
"""
from __future__ import annotations

import argparse
from datetime import datetime
from functools import lru_cache
import hashlib
import io
import json
from pathlib import Path
import re
import shutil
import struct
import zlib

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

import amf3rt as amf
from gen_gear_icons import decode_bitmap, encode_bitmap, read_tags, write_tags
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_iwagakure_art import ART, MAPS, MOBS, MODEL, ROOT

LIVE = ROOT / "www/act_web_nya_208_isolated"
CANDIDATE = ART / "candidate"
OVERLAY = "iwagakure-original-anime-models-and-environments"
BITMAP_TAGS = (6, 20, 21, 35, 36)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def swf_parts(raw):
    if raw[:3] not in (b"CWS", b"FWS"):
        raise ValueError("Unsupported SWF compression")
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    if len(body) + 8 != struct.unpack_from("<I", raw, 4)[0]:
        raise ValueError("Invalid SWF length")
    return read_tags(body)


def pack_swf(raw, header, tags):
    body = write_tags(header, tags)
    return b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)


def symbols(tags):
    result = {}
    for code, payload in tags:
        if code != 76:
            continue
        offset = 2
        for _ in range(struct.unpack_from("<H", payload)[0]):
            character = struct.unpack_from("<H", payload, offset)[0]
            end = payload.index(b"\0", offset + 2)
            result[character] = payload[offset + 2:end].decode("utf-8")
            offset = end + 1
    return result


def bitmap(code, payload):
    if code == 35 and payload[6:14] == b"\x89PNG\r\n\x1a\n":
        character, length = struct.unpack_from("<HI", payload)
        return character, Image.open(io.BytesIO(payload[6:6 + length])).convert("RGBA")
    if code in (35, 36):
        return decode_bitmap(code, payload)
    if code in (6, 21):
        return struct.unpack_from("<H", payload)[0], Image.open(io.BytesIO(payload[2:])).convert("RGBA")
    character, fmt, width, height = struct.unpack_from("<HBHH", payload)
    if fmt != 5:
        raise ValueError(f"Unsupported opaque bitmap format {fmt}")
    pixels = np.frombuffer(zlib.decompress(payload[7:]), np.uint8).reshape(height, width, 4)
    return character, Image.fromarray(pixels[:, :, 1:4], "RGB").convert("RGBA")


def art_from_swf(raw):
    _, tags = swf_parts(raw)
    names = symbols(tags)
    result = {}
    for code, payload in tags:
        if code in BITMAP_TAGS:
            character, image = bitmap(code, payload)
            if character in names:
                result[names[character]] = image
    return result


def u30(number):
    out = bytearray()
    while number >= 128:
        out.append((number & 127) | 128)
        number >>= 7
    return bytes(out + bytes((number,)))


def single_swf(image, name, opaque=False):
    raw = (LIVE / "swf/Back/Back_yinyincun_back_0.swf").read_bytes()
    header, tags = swf_parts(raw)
    old = b"Back_yinyincun_back_0"
    new = name.encode("ascii")
    rebuilt = []
    for code, payload in tags:
        if code in BITMAP_TAGS:
            character = struct.unpack_from("<H", payload)[0]
            if opaque:
                jpeg = io.BytesIO()
                image.convert("RGB").save(jpeg, "JPEG", quality=92, subsampling=0)
                code, payload = 21, struct.pack("<H", character) + jpeg.getvalue()
            else:
                code, payload = 36, encode_bitmap(36, character, image)
        elif code == 82:
            needle = u30(len(old)) + old
            if payload.count(needle) != 1:
                raise ValueError("Expected one ABC class-name string")
            payload = payload.replace(needle, u30(len(new)) + new)
        elif code == 76:
            payload = payload.replace(old + b"\0", new + b"\0")
        rebuilt.append((code, payload))
    packed = pack_swf(raw, header, rebuilt)
    exported = art_from_swf(packed)
    if set(exported) != {name} or exported[name].size != image.size:
        raise ValueError(f"Invalid packed bitmap {name}")
    return packed


def write_resource(relative, data):
    path = CANDIDATE / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


@lru_cache(maxsize=80)
def live_art(swf_name):
    category = swf_name.split("_", 1)[0]
    return art_from_swf((LIVE / "swf" / category / f"{swf_name}.swf").read_bytes())


def cell_images(stem, rows):
    image = Image.open(ART / "originals" / f"{stem}.png").convert("RGBA")
    if image.size != (1024, rows * 256):
        raise ValueError(f"Unexpected model sheet dimensions: {stem} {image.size}")
    if image.getchannel("A").getextrema()[0] != 0:
        raise ValueError(f"Native transparent sheet required: {stem}")
    cells = []
    for row in range(rows):
        for column in range(4):
            cell = image.crop((column * 256, row * 256, (column + 1) * 256, (row + 1) * 256))
            # Model PNGs sometimes contain invisible coloured RGB and 1..8 alpha fog.
            alpha = cell.getchannel("A").point(lambda value: 0 if value < 16 else min(255, round(value * 255 / 254)))
            cell.putalpha(alpha)
            box = alpha.point(lambda value: 255 if value >= 64 else 0).getbbox()
            if box is None or (box[2] - box[0]) < 20 or (box[3] - box[1]) < 15:
                raise ValueError(f"Empty pose in {stem}: {row}, {column}")
            cells.append(cell)
    return cells


def prepare_mob(section, mob_id, source_id, name, stem, design, height):
    current = unpack(fields(section)[str(mob_id)])
    source = unpack(fields(section)[str(source_id)])
    boss = mob_id == 2100024
    cells = cell_images(stem, 6 if boss else 4)
    stand_boxes = [cell.getchannel("A").point(lambda v: 255 if v >= 100 else 0).getbbox() for cell in cells[:4]]
    body_height = max(box[3] - box[1] for box in stand_boxes)
    scale = height / body_height
    side = round(256 * scale)
    runtime = [cell.resize((side, side), Image.Resampling.LANCZOS) for cell in cells]
    origin = obj(x=round(128 * scale), y=round(230 * scale))
    clips = dict(stand=(0, 1, 2, 3), move=(4, 5, 6, 7), attack1=(8, 9, 10, 11))
    clips.update(dict(attack2=(12, 13, 14, 15), hit1=(16, 17), jump=(18, 19), die1=(20, 21, 22, 23))
                 if boss else dict(hit1=(12,), die1=(13, 14, 15)))
    source_name, new_name = f"Mob_{source_id}", f"Mob_{mob_id}"
    replacements = {}
    for action, frames in fields(current).items():
        if action == "info":
            continue
        if action not in clips:
            raise ValueError(f"Missing generated action: {name} {action}")
        ordered = sorted(fields(frames).items(), key=lambda row: int(row[0]))
        sequence = clips[action]
        animation = obj()
        for position, (index, old) in enumerate(ordered):
            old = fields(old)
            # Preserve the original action duration and skill timing, fill every exported frame.
            if action in ("stand", "move"):
                chosen = sequence[position * len(sequence) // len(ordered)]
            else:
                chosen = sequence[round(position * (len(sequence) - 1) / max(1, len(ordered) - 1))]
            image = runtime[chosen]
            source_frame = fields(fields(fields(source)[action])[index])
            class_name = fields(source_frame["value"])["className"].replace(source_name, new_name)
            replacements[class_name.replace(new_name, source_name)] = image
            box = image.getchannel("A").point(lambda v: 255 if v >= 64 else 0).getbbox()
            ox, oy = fields(origin)["x"], fields(origin)["y"]
            put(animation, index, obj(
                value=obj(swfName=new_name, className=class_name), origin=origin, delay=old.get("delay") or 100,
                lt=obj(x=box[0] - ox, y=box[1] - oy), rb=obj(x=box[2] - ox, y=box[3] - oy),
                head=obj(x=0, y=-round(height * .8)),
            ))
        put(current, action, animation)
    raw = (LIVE / f"swf/Mob/{source_name}.swf").read_bytes()
    header, tags = swf_parts(raw)
    exports = symbols(tags)
    missing = set(exports.values()) - set(replacements)
    for extra in missing:
        alias = re.fullmatch(re.escape(source_name) + r"_(stand|move|attack1|attack2|hit1|die1|jump)_(\d+)(?:_\d+)?", extra)
        if not alias or alias[1] not in clips:
            raise ValueError(f"Unpainted model frame: {extra}")
        sequence = clips[alias[1]]
        replacements[extra] = runtime[sequence[min(int(alias[2]), len(sequence) - 1)]]
    rebuilt = []
    for code, payload in tags:
        if code in BITMAP_TAGS:
            character = struct.unpack_from("<H", payload)[0]
            code, payload = 36, encode_bitmap(36, character, replacements[exports[character]])
        rebuilt.append((code, payload))
    body = write_tags(header, rebuilt).replace(source_name.encode(), new_name.encode())
    packed = b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    if set(art_from_swf(packed)) != {n.replace(source_name, new_name) for n in replacements}:
        raise ValueError(f"Unresolved runtime model classes: {name}")
    write_resource(f"swf/Mob/{new_name}.swf", packed)
    portrait = runtime[0].crop(runtime[0].getchannel("A").getbbox())
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    portrait_name = f"{new_name}_info_portrait"
    write_resource(f"swf/Mob/{portrait_name}.swf", single_swf(canvas, portrait_name))
    put(fields(current)["info"], "portrait", obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    put(section, str(mob_id), zlib.compress(amf.write(current)))
    frame_dir = ART / "runtime-frames" / stem
    frame_dir.mkdir(parents=True, exist_ok=True)
    for index, image in enumerate(runtime):
        image.save(frame_dir / f"{index:02d}.png")
    return runtime, clips


def prepare_tiles(section):
    tiles = unpack(fields(section)["yinyincun"])
    raw = (LIVE / "swf/Tile/Tile_yinyincun.swf").read_bytes()
    texture = Image.open(ART / "originals/sandstone-material.png").convert("RGB").resize((384, 384))
    texture = ImageEnhance.Contrast(texture).enhance(1.1)
    header, tags = swf_parts(raw)
    rebuilt = []
    for code, payload in tags:
        if code in BITMAP_TAGS:
            character, old = bitmap(code, payload)
            width, height = old.size
            tiled = Image.new("RGB", (max(768, width), max(768, height)))
            for y in range(0, tiled.height, 384):
                for x in range(0, tiled.width, 384):
                    tiled.paste(texture, (x, y))
            x, y = character * 31 % 190, character * 17 % 190
            image = tiled.crop((x, y, x + width, y + height)).convert("RGBA")
            alpha = old.getchannel("A")
            edge = np.asarray(alpha).astype(float) / 255
            inner = np.asarray(alpha.filter(ImageFilter.MinFilter(3))).astype(float) / 255
            rgb = np.array(image).astype(float)
            rgb[:, :, :3] *= (0.6 + .4 * np.minimum(1, inner / np.maximum(.001, edge)))[:, :, None]
            image = Image.fromarray(np.uint8(rgb), "RGBA")
            image.putalpha(alpha)
            code, payload = 36, encode_bitmap(36, character, image)
        rebuilt.append((code, payload))
    body = write_tags(header, rebuilt).replace(b"Tile_yinyincun", b"Tile_iwagakure")
    packed = b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    for group in fields(tiles).values():
        for frame in fields(group).values():
            value = fields(fields(frame)["value"])
            put(frame, "value", obj(swfName="Tile_iwagakure", className=value["className"].replace("yinyincun", "iwagakure")))
    put(section, "iwagakure", zlib.compress(amf.write(tiles)))
    write_resource("swf/Tile/Tile_iwagakure.swf", packed)


def prepare_props(section):
    cells = cell_images("stone-props", 4)
    art = obj()
    for index, cell in enumerate(cells):
        image = cell.crop(cell.getchannel("A").getbbox())
        image.thumbnail((145, 160), Image.Resampling.LANCZOS)
        name = f"Obj_iwagakure_{index:02d}"
        write_resource(f"swf/Obj/{name}.swf", single_swf(image, name))
        put(art, str(index), obj(**{"0": obj(value=obj(swfName=name, className=name),
            origin=obj(x=image.width // 2, y=image.height), delay=1000)}))
    put(section, "iwagakure", zlib.compress(amf.write(obj(decor=obj(stone=art)))))


def prepare_maps(sections, before):
    maps, backs = sections["Map1"], sections["Back"]
    old_decor = fields(unpack(fields(sections["Obj"])["acc"]))["yinyincun"]
    for map_id, name, stem, _ in MAPS:
        image = Image.open(ART / "originals" / f"{stem}.png").convert("RGBA").resize((2048, 1366), Image.Resampling.LANCZOS)
        swf_name = f"Back_iwagakure_{map_id}"
        write_resource(f"swf/Back/{swf_name}.swf", single_swf(image, swf_name, opaque=True))
        back = obj(z=0, value=obj(swfName=swf_name, className=swf_name), origin=obj(x=1024, y=683))
        put(backs, stem, zlib.compress(amf.write(obj(back=obj(**{"0": back})))))
        game_map = unpack(fields(before["Map1"])[str(map_id)])
        put(game_map, "back", obj(**{"0": obj(a=255, cx=0, rx=-15, type=0, cy=0, ry=-10,
            bS=stem, no=0, y=-360, front=0, x=0, f=0)}))
        for layer in "01234567":
            data = fields(game_map)[layer]
            if "tS" in fields(fields(data)["info"]):
                put(fields(data)["info"], "tS", "iwagakure")
            for entry in fields(fields(data)["obj"]).values():
                old = fields(entry)
                if old.get("oS") != "acc" or old.get("l0") != "yinyincun":
                    continue  # Keep functional ladder/rope art and positioning.
                old_frames = fields(fields(old_decor)[old["l1"]])[old["l2"]]
                first = fields(fields(old_frames)["0"])
                value = fields(first["value"])
                old_image = live_art(value["swfName"])[value["className"]]
                box = old_image.getchannel("A").getbbox()
                original_origin = fields(first["origin"])
                put(entry, "x", old["x"] - original_origin["x"] + (box[0] + box[2]) // 2)
                put(entry, "y", old["y"] - original_origin["y"] + box[3])
                index = int(old["l2"]) % 4 if old["l1"] == "nature" else 4 + int(old["l2"]) % 12
                for key, value in dict(oS="iwagakure", l0="decor", l1="stone", l2=str(index)).items():
                    put(entry, key, value)
        put(maps, str(map_id), zlib.compress(amf.write(game_map)))


def prepare_boss_portrait(sections, model):
    background = Image.open(ART / "originals/tsuchikage-hall.png").convert("RGBA")
    background = background.resize((174, 116), Image.Resampling.LANCZOS)
    portrait = model.crop(model.getchannel("A").getbbox())
    portrait.thumbnail((145, 110), Image.Resampling.LANCZOS)
    background.alpha_composite(portrait, ((174 - portrait.width) // 2, 115 - portrait.height))
    write_resource("swf/Effect/Effect_Wang_11.swf", single_swf(background, "Effect_Wang_11"))
    background.save(ART / "tsuchikage-list.png")


def build():
    baseline = ART / "baseline"
    baseline.mkdir(parents=True, exist_ok=True)
    for name in ("dat/GameData.dat", "nya211-gamedata-authority.json"):
        path = baseline / Path(name).name
        if not path.exists():
            shutil.copy2(LIVE / name, path)
        if path.read_bytes() != (LIVE / name).read_bytes():
            raise ValueError(f"Live configuration changed since preparation: {name}")
    raw = (baseline / "GameData.dat").read_bytes()
    before = fields(amf.Parser(raw).value())
    root = amf.Parser(raw).value()
    sections = fields(root)
    models = {}
    for values in MOBS:
        runtime, clips = prepare_mob(sections["Mob"], *values)
        models[values[3]] = runtime
        print("Packed model", values[0], flush=True)
    prepare_tiles(sections["Tile"])
    prepare_props(sections["Obj"])
    prepare_maps(sections, before)
    prepare_boss_portrait(sections, models["onoki"][0])
    data = amf.write(root)
    write_resource("dat/GameData.dat", data)
    manifest = json.loads((baseline / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    manifest["runtimeGameDataSha256"] = digest(data)
    if OVERLAY not in manifest["projectOverlays"]:
        manifest["projectOverlays"].append(OVERLAY)
    write_resource("nya211-gamedata-authority.json", (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode("utf-8"))
    return before, sections


def verify(before, after):
    changes = {"Mob": {str(m[0]) for m in MOBS}, "Map1": {str(m[0]) for m in MAPS},
               "Back": {m[2] for m in MAPS}, "Tile": {"iwagakure"}, "Obj": {"iwagakure"}}
    for section, value in before.items():
        if section not in changes:
            if amf.write(value) != amf.write(after[section]):
                raise ValueError(f"Unrelated section changed: {section}")
            continue
        for key, original in fields(value).items():
            if key not in changes[section] and amf.write(original) != amf.write(fields(after[section])[key]):
                raise ValueError(f"Unrelated entry changed: {section}/{key}")
    for mob, *_ in MOBS:
        old = fields(unpack(fields(before["Mob"])[str(mob)]))
        new = fields(unpack(fields(after["Mob"])[str(mob)]))
        for key, value in fields(old["info"]).items():
            if key != "portrait" and amf.write(value) != amf.write(fields(new["info"])[key]):
                raise ValueError(f"Gameplay data changed: {mob}/{key}")
        packed_art = art_from_swf((CANDIDATE / f"swf/Mob/Mob_{mob}.swf").read_bytes())
        for action, frames in new.items():
            if action == "info":
                continue
            for frame in fields(frames).values():
                value = fields(fields(frame)["value"])
                if value["swfName"] != f"Mob_{mob}" or value["className"] not in packed_art:
                    raise ValueError(f"Unresolved frame: {value}")
    for map_id, *_ in MAPS:
        old = fields(unpack(fields(before["Map1"])[str(map_id)]))
        new = fields(unpack(fields(after["Map1"])[str(map_id)]))
        for key in ("info", "foothold", "ladderRope", "portal", "life", "seat", "reactor", "item", "miniMap"):
            if amf.write(old[key]) != amf.write(new[key]):
                raise ValueError(f"Map mechanics changed: {map_id}/{key}")
        for layer in "01234567":
            for key in ("tile",):
                if amf.write(fields(old[layer])[key]) != amf.write(fields(new[layer])[key]):
                    raise ValueError(f"Platform placement changed: {map_id}/{layer}")
    old_tiles = fields(unpack(fields(before["Tile"])["yinyincun"]))
    new_tiles = fields(unpack(fields(after["Tile"])["iwagakure"]))
    packed = art_from_swf((CANDIDATE / "swf/Tile/Tile_iwagakure.swf").read_bytes())
    original = live_art("Tile_yinyincun")
    for group, entries in old_tiles.items():
        for index, frame in fields(entries).items():
            new = fields(fields(new_tiles[group])[index])
            for key in fields(frame).keys() - {"value"}:
                if amf.write(fields(frame)[key]) != amf.write(new[key]):
                    raise ValueError(f"Tile collision/origin changed: {group}/{index}")
            old_name = fields(fields(frame)["value"])["className"]
            if original[old_name].getchannel("A").tobytes() != packed[old_name.replace("yinyincun", "iwagakure")].getchannel("A").tobytes():
                raise ValueError("Platform silhouette changed")
    return dict(unrelated_configuration_preserved=True, seven_mob_stats_and_skills_preserved=True,
                four_map_mechanics_preserved=True, platform_geometry_and_alpha_preserved=True,
                new_native_transparent_sheets=7, generated_assets=13)


def install(report):
    files = sorted(path for path in CANDIDATE.rglob("*") if path.is_file())
    backup = ROOT / "backups" / datetime.now().strftime("iwagakure-ai-art-%Y%m%d-%H%M%S")
    records = []
    for path in files:
        relative = path.relative_to(CANDIDATE)
        target = LIVE / relative
        records.append(dict(path=relative.as_posix(), existed=target.exists(),
            before_sha256=digest(target.read_bytes()) if target.exists() else None,
            after_sha256=digest(path.read_bytes())))
    backup.mkdir(parents=True, exist_ok=False)
    for record in records:
        if record["existed"]:
            path = backup / record["path"]
            path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(LIVE / record["path"], path)
    (backup / "files.json").write_text(json.dumps(records, indent=2), encoding="utf-8")
    # Install art before the configuration starts referencing it.
    ordered = sorted(records, key=lambda r: r["path"] in ("dat/GameData.dat", "nya211-gamedata-authority.json"))
    for record in ordered:
        target = LIVE / record["path"]
        target.parent.mkdir(parents=True, exist_ok=True)
        staged = target.with_suffix(".iwagakure.tmp")
        shutil.copyfile(CANDIDATE / record["path"], staged)
        staged.replace(target)
        if digest(target.read_bytes()) != record["after_sha256"]:
            raise ValueError(f"Install hash mismatch: {target}")
    report.update(applied=True, backup=str(backup), files=records)
    rollback = '''param([switch]$Force)
$ErrorActionPreference = 'Stop'
$runtimeRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../www/act_web_nya_208_isolated'))
$records = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'files.json') -Raw | ConvertFrom-Json
foreach ($record in $records) {
    $target = [IO.Path]::GetFullPath((Join-Path $runtimeRoot $record.path))
    if (-not $target.StartsWith($runtimeRoot + [IO.Path]::DirectorySeparatorChar)) { throw 'Invalid rollback path' }
    if ((Test-Path -LiteralPath $target) -and -not $Force -and (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower() -ne $record.after_sha256) { throw "Newer changes exist: $target" }
    if ($record.existed -and (Get-FileHash -LiteralPath (Join-Path $PSScriptRoot $record.path) -Algorithm SHA256).Hash.ToLower() -ne $record.before_sha256) { throw 'Backup checksum mismatch' }
}
foreach ($record in $records) {
    $target = Join-Path $runtimeRoot $record.path
    if ($record.existed) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $record.path) -Destination $target -Force }
    elseif (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
}
Write-Output 'Iwagakure art restored. Restart server and reopen the game client.'
'''
    (backup / "restore.ps1").write_text(rollback, encoding="utf-8-sig")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    before, after = build()
    report = dict(model=MODEL, base_url="https://api.openai.com/v1", applied=False,
                  checks=verify(before, after), candidate_sha256=digest((CANDIDATE / "dat/GameData.dat").read_bytes()))
    if args.apply:
        install(report)
    (ART / "validation.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({k:v for k,v in report.items() if k != "files"}, ensure_ascii=True), flush=True)


if __name__ == "__main__":
    main()
