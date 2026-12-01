"""Joins every picture of a folder into one looping animated GIF, in file-name order.

python images_to_gif.py <folder> [output.gif] [--ms 250] [--last-ms 1200] [--width 768]
  --ms        how long each picture is shown
  --last-ms   how long the last picture is shown before the loop restarts
  --width     the GIF's width in pixels (the height keeps the pictures' proportions)
Without an output name the GIF is <folder>/<folder name>.gif.
"""
import argparse
from pathlib import Path

from PIL import Image

PICTURE_SUFFIXES = ('.png', '.jpg', '.jpeg', '.webp')


def folder_pictures(folder: Path) -> list[Path]:
    return sorted(path for path in folder.iterdir() if path.suffix.lower() in PICTURE_SUFFIXES)


def build_gif(pictures: list[Path], target: Path, frame_ms: int = 250, last_ms: int = 1200, width: int = 768) -> Path:
    if not pictures:
        raise ValueError('no pictures to join')
    frames = []
    for path in pictures:
        picture = Image.open(path).convert('RGB')
        frames.append(picture.resize((width, round(picture.height * width / picture.width)), Image.Resampling.LANCZOS))
    durations = [frame_ms] * (len(frames) - 1) + [last_ms]
    frames[0].save(target, save_all=True, append_images=frames[1:], duration=durations, loop=0)
    return target


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('folder', type=Path)
    parser.add_argument('output', type=Path, nargs='?')
    parser.add_argument('--ms', type=int, default=250)
    parser.add_argument('--last-ms', type=int, default=1200)
    parser.add_argument('--width', type=int, default=768)
    arguments = parser.parse_args()
    output = arguments.output or arguments.folder / f'{arguments.folder.resolve().name}.gif'
    pictures = folder_pictures(arguments.folder)
    print(build_gif(pictures, output, arguments.ms, arguments.last_ms, arguments.width), f'({len(pictures)} pictures)')


if __name__ == '__main__':
    main()
