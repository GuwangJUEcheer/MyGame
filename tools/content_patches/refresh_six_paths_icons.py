"""Replace the provisional 六道 equipment icons with the painted ones, once the three sheets exist.

Run `prepare_six_paths_gear_art.py`, generate the sheets into output/imagegen/six-paths-gear/originals (the jobs file is
written next to them), then run this with --apply. Only the 27 icon swfs are rewritten; GameData is not touched.
"""
import argparse

import add_six_paths_gear as gear
import build_iwagakure_art as art


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    icons = gear.sheet_icons()
    if not icons:
        raise SystemExit('The painted sheets are missing: ' + ', '.join(f'{name}.png' for name in gear.briefs.SHEETS))
    for old_id, stem in gear.ICON_OF.items():
        swf_name = f'ZhuangBei_{gear.item_key(old_id + gear.ID_STEP)}_info'
        if apply:
            (gear.LIVE / f'swf/ZhuangBei/{swf_name}.swf').write_bytes(art.single_swf(gear.game_icon(icons[stem]), f'{swf_name}_icon'))
    print('painted icons written' if apply else 'painted sheets found; use --apply to write')


if __name__ == '__main__':
    main()
