"""Image handling for the animation samples (no model calls): put a game sprite on a flat key colour for the model, and take the model's picture back to a transparent game frame."""
from __future__ import annotations

import numpy as np
from PIL import Image, ImageFilter

KEY = (255, 0, 255)      # magenta: neither Naruto's orange/white/olive characters nor their outlines use it
SCALE = 8                # a game frame is drawn 8x larger for the model, so the model sees detail and the final frame is a clean 1/8 reduction


def on_key(frame: Image.Image) -> Image.Image:
    """A game frame (RGBA) enlarged SCALE times on the key colour, as the reference picture the model receives."""
    big = frame.convert("RGBA").resize((frame.width * SCALE, frame.height * SCALE), Image.LANCZOS)
    canvas = Image.new("RGBA", big.size, KEY + (255,))
    canvas.alpha_composite(big)
    return canvas.convert("RGB")


def background_of(rgb: np.ndarray) -> np.ndarray:
    """The colour the model actually painted as background: the median of the picture's border. It is usually the key colour, sometimes a hot pink near it."""
    border = np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]])
    return np.median(border, axis=0)


def key_out(picture: Image.Image, tolerance: tuple[int, int] = (60, 140)) -> Image.Image:
    """The background colour to transparent, with it taken back out of the semi-transparent rim (matte un-mixing)."""
    rgb = np.asarray(picture.convert("RGB")).astype(np.float32)
    background = background_of(rgb)
    distance = np.linalg.norm(rgb - background, axis=2)
    alpha = np.clip((distance - tolerance[0]) / (tolerance[1] - tolerance[0]), 0, 1)
    safe = np.maximum(alpha, 0.05)[..., None]
    clean = np.clip((rgb - (1 - alpha[..., None]) * background) / safe, 0, 255)
    clean = remove_magenta_cast(clean)
    return Image.fromarray(np.dstack([clean.astype(np.uint8), (alpha * 255).astype(np.uint8)]), "RGBA")


def remove_magenta_cast(rgb: np.ndarray, strength: float = 0.9) -> np.ndarray:
    """The key colour tints what the model draws next to it (pale skin turns lilac). Where red and blue both exceed green, raise green toward them.
    Olive leaves (blue below green), orange fire and black outlines are untouched by this."""
    result = rgb.copy()
    excess = np.clip(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0, None)
    result[..., 1] = np.clip(rgb[..., 1] + excess * strength, 0, 255)
    return result


def keep_main_figure(image: Image.Image, floor: int = 24, reach: int = 3) -> Image.Image:
    """Drop stray specks: keep the largest opaque area and whatever lies within `reach` pixels of it (flood fill on the small game frame)."""
    solid = np.asarray(image.getchannel("A")) > floor
    seen = np.zeros(solid.shape, bool)
    best: list[tuple[int, int]] = []
    for y, x in zip(*np.nonzero(solid)):
        if seen[y, x]:
            continue
        stack, area = [(y, x)], []
        seen[y, x] = True
        while stack:
            cy, cx = stack.pop()
            area.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < solid.shape[0] and 0 <= nx < solid.shape[1] and solid[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    stack.append((ny, nx))
        if len(area) > len(best):
            best = area
    mask = np.zeros(solid.shape, np.uint8)
    for y, x in best:
        mask[y, x] = 255
    near = np.asarray(Image.fromarray(mask).filter(ImageFilter.MaxFilter(2 * reach + 1))) > 0
    result = np.asarray(image).copy()
    result[..., 3] = np.where(near, result[..., 3], 0)
    return Image.fromarray(result, "RGBA")


def mass_centre_x(frame: Image.Image) -> float:
    """Where the opaque pixels sit horizontally on average: the figure's balance point, steadier than the bounding box (claws and tails stretch that)."""
    columns = np.nonzero(np.asarray(frame.getchannel("A")) > 40)[1]
    return float(columns.mean())


def to_game_frame(picture: Image.Image, canvas: tuple[int, int], feet_y: int, centre_x: float) -> Image.Image:
    """The model's SCALEd picture back to the game canvas, shifted so the lowest opaque row sits on feet_y (the original frames' ground line)
    and the figure's balance point sits on centre_x (the original frames' average)."""
    small = keep_main_figure(key_out(picture.resize((canvas[0] * SCALE, canvas[1] * SCALE), Image.LANCZOS)).resize(canvas, Image.LANCZOS))
    box = small.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
    if box is None:
        raise ValueError("the picture is empty after keying")
    shifted = Image.new("RGBA", canvas, (0, 0, 0, 0))
    shifted.alpha_composite(small, (round(centre_x - mass_centre_x(small)), feet_y - (box[3] - 1)))
    return shifted


def body_rect(frame: Image.Image, origin: tuple[int, int], inset: int = 3) -> tuple[int, int, int, int]:
    """lt/rb as the original frames define them: the opaque bounding box in origin coordinates, pulled in by a few pixels (measured on the originals: 2-3 px each side)."""
    left, top, right, bottom = frame.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
    return left - origin[0] + inset, top - origin[1] + inset, right - origin[0] - inset, bottom - origin[1] - inset
