"""Render resource-based before/after scenes, design boards and animation previews."""
from functools import lru_cache
import statistics

from build_iwagakure_art import *

FONT = "C:/Windows/Fonts/msyh.ttc"


@lru_cache(maxsize=100)
def resource_art(name, updated):
    category = name.split("_", 1)[0]
    path = CANDIDATE / f"swf/{category}/{name}.swf"
    if updated and path.exists():
        return art_from_swf(path.read_bytes())
    return live_art(name)


def paint_frame(canvas, frame, x, y, updated, flip=False):
    frame = fields(frame)
    value = fields(frame["value"])
    image = resource_art(value["swfName"], updated)[value["className"]]
    origin = fields(frame["origin"])
    if flip:
        image = image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        x -= image.width - origin["x"]
    else:
        x -= origin["x"]
    y -= origin["y"]
    canvas.alpha_composite(image, (round(x), round(y)))


def scene(sections, map_id, updated):
    width, height = 1024, 640
    data = fields(unpack(fields(sections["Map1"])[str(map_id)]))
    info = fields(data["info"])
    life = [fields(entry) for entry in fields(data["life"]).values() if fields(entry)["type"] == "m"]
    focus = next((v for v in life if v["id"] == "2100024"), None)
    cx = focus["x"] if focus else statistics.median(v["x"] for v in life)
    bottom = focus["y"] + 170 if focus else statistics.median(v["y"] for v in life) + 160
    cx = max(info["VRLeft"] + width / 2, min(cx, info["VRRight"] - width / 2))
    bottom = max(info["VRTop"] + height, min(bottom, info["VRBottom"]))
    left, top = cx - width / 2, bottom - height
    canvas = Image.new("RGBA", (width, height), "#59483f")
    backs = fields(data["back"])
    first = fields(backs["0"])
    sx, sy = first["x"] + 480, first["y"] + 560
    for key in sorted(backs, key=int):
        back = fields(backs[key])
        frame = fields(fields(unpack(fields(sections["Back"])[back["bS"]]))["back"])[str(back["no"])]
        f = fields(frame)
        value, origin = fields(f["value"]), fields(f["origin"])
        image = resource_art(value["swfName"], updated)[value["className"]]
        x = width / 2 + back["x"] + (cx - sx) * back["rx"] / 100 - origin["x"]
        y = height + back["y"] + (bottom - sy) * back["ry"] / 100 - origin["y"]
        kind = back["type"] % 8
        xs, ys = [round(x)], [round(y)]
        if kind in (1, 3, 4, 6, 7):
            step = origin["x"] * 2
            xs = list(range(round(x % step) - step, width, step))
        if kind in (2, 3, 5, 6, 7):
            step = origin["y"] * 2
            ys = list(range(round(y % step) - step, height, step))
        for dx in xs:
            for dy in ys:
                canvas.alpha_composite(image, (dx, dy))
    for layer in "01234567":
        layer_data = fields(data[layer])
        for entry in sorted(fields(layer_data["obj"]).values(), key=lambda v: fields(v).get("z", 0)):
            entry = fields(entry)
            tree = fields(unpack(fields(sections["Obj"])[entry["oS"]]))
            node = fields(fields(tree[entry["l0"]])[entry["l1"]])[entry["l2"]]
            frame = fields(node)["0"]
            paint_frame(canvas, frame, entry["x"] - left, entry["y"] - top, updated, entry.get("f") == 1)
        if not fields(layer_data["tile"]):
            continue
        tile_set = fields(unpack(fields(sections["Tile"])[fields(layer_data["info"])["tS"]]))
        for entry in fields(layer_data["tile"]).values():
            entry = fields(entry)
            frame = fields(tile_set[entry["u"]])[str(entry["no"])]
            paint_frame(canvas, frame, entry["x"] - left, entry["y"] - top, updated)
    for mob in life:
        definition = fields(unpack(fields(sections["Mob"])[mob["id"]]))
        visited = {mob["id"]}
        while "stand" not in definition:
            link = str(fields(definition["info"])["link"])
            if link in visited:
                raise ValueError("Circular monster artwork link")
            visited.add(link)
            definition = fields(unpack(fields(sections["Mob"])[link]))
        frame = fields(definition["stand"])["0"]
        paint_frame(canvas, frame, mob["x"] - left, mob["y"] - top, updated)
    draw = ImageDraw.Draw(canvas)
    draw.rectangle((0, 0, width, 45), fill=(20, 24, 27, 225))
    name = next(row[1] for row in MAPS if row[0] == map_id)
    draw.text((15, 7), f"{name} | {'重绘后' if updated else '重绘前'} · 游戏资源静态合成", font=ImageFont.truetype(FONT, 21), fill="white")
    return canvas.convert("RGB")


def main():
    before = fields(amf.Parser((ART / "baseline/GameData.dat").read_bytes()).value())
    after = fields(amf.Parser((CANDIDATE / "dat/GameData.dat").read_bytes()).value())
    frames = ART / "runtime-frames"
    board = Image.new("RGB", (1100, 600), "#e0e6e9")
    draw = ImageDraw.Draw(board)
    font = ImageFont.truetype(FONT, 20)
    for index, (mob_id, _, name, stem, _, height) in enumerate(MOBS):
        image = Image.open(frames / stem / "00.png").convert("RGBA")
        image = image.crop(image.getchannel("A").getbbox())
        image.thumbnail((225, 215))
        x, y = (index % 4) * 275, (index // 4) * 300
        board.paste(image, (x + (275 - image.width) // 2, y + 240 - image.height), image)
        draw.text((x + 35, y + 253), name, font=font, fill="#263740")
        poses = [Image.open(p).convert("RGBA") for p in sorted((frames / stem).glob("*.png"))]
        animation = []
        for pose in poses:
            bg = Image.new("RGB", (300, 300), "#dce3e8")
            bg.paste(pose, ((300 - pose.width) // 2, 270 - pose.height), pose)
            animation.append(bg)
        animation[0].save(ART / f"{stem}-animation.gif", save_all=True, append_images=animation[1:], duration=180, loop=0)
    board.save(ART / "models-final.png")
    comparison = Image.new("RGB", (1280, 1600))
    backgrounds = Image.new("RGB", (1280, 852))
    for index, (map_id, name, stem, _) in enumerate(MAPS):
        for updated in (False, True):
            image = scene(after if updated else before, map_id, updated)
            image.save(ART / f"{stem}-{'after' if updated else 'before'}.png")
            comparison.paste(image.resize((640, 400)), (640 * int(updated), 400 * index))
        image = Image.open(ART / "originals" / (stem + ".png")).convert("RGB").resize((640, 426))
        d = ImageDraw.Draw(image)
        d.rectangle((0, 0, 640, 38), fill="#202c38")
        d.text((12, 3), name, font=font, fill="white")
        backgrounds.paste(image, ((index % 2) * 640, (index // 2) * 426))
    comparison.save(ART / "scene-comparison.png")
    backgrounds.save(ART / "backgrounds-final.png")
    print("Rendered four before/after scenes, seven animations, models and backgrounds boards.")


if __name__ == "__main__":
    main()
