"""First batch of 失落之塔: the base 35-frame sheet of the 楼兰 puppet soldier (the rest of the tower's mobs are made from it by code)."""
from __future__ import annotations

import sys
from pathlib import Path

from seedream import generate

ROOT = Path(__file__).resolve().parents[1]
STYLE_REFERENCE = ROOT / "references" / "mob_1000110_sheet.png"

GRID = ("One single image: a sprite sheet with exactly 7 columns and 5 rows of equal cells, 35 cells, no grid lines, no text, no numbers, no watermark. "
        "Every cell holds the SAME character in a different animation frame: identical face, outfit, colours, proportions and weapon in every cell, always facing right, "
        "whole body fully inside the cell with room around it, feet at the same height near the bottom of each cell. Flat pure bright green background everywhere, no shadows, no ground, no props. ")
STYLE = ("Art style: match the reference image: painted 2D side-scrolling MMO game character, clean dark outline, soft cel shading, small chibi proportions about three heads tall, "
         "NOT 3D, NOT photorealistic, NOT a movie poster. ")
ROWS = ("Row 1 (7 frames): idle standing, gentle breathing and slight sway. "
        "Row 2 (7 frames): a complete walking cycle moving right. "
        "Row 3 (7 frames): a sword slash attack: wind-up, swing, strike, follow-through, recover. "
        "Row 4 (7 frames): getting hit: flinch backwards, recoil, recover to standing. "
        "Row 5 (7 frames): dying: staggering, falling, collapsing apart into wooden pieces on the ground, last frame is the settled wreck. ")

PUPPET_SOLDIER = ("Character: a 楼兰 (Rōran) puppet soldier from a Naruto movie: a ninja puppet made of dark carved wood with visible ball joints and thin strings, a pale wooden mask-like face with "
                  "painted eyes, desert-kingdom robes with bronze armour plates and a sand-coloured sash, holding a curved scimitar in the right hand. ")


def main() -> None:
    path = generate("lanran_puppet_soldier", GRID + STYLE + PUPPET_SOLDIER + ROWS, (2048, 1456), [STYLE_REFERENCE])
    print(path)


if __name__ == "__main__":
    main()


# --- the spider puppet (a different body: it walks on eight legs) and the Boss ---------------------------------------------------------------------

TOWER_REFERENCE = ROOT / "references" / "lost_tower_puppet_ref.png"
GRID_6 = GRID.replace("7 columns and 5 rows of equal cells, 35 cells", "6 columns and 6 rows of equal cells, 36 cells")
SPIDER = ("Character: a 楼兰 (Rōran) spider puppet from a Naruto movie: a big wooden-and-bronze mechanical spider with eight jointed legs, a round carved wooden body with a pale mask-like face "
          "on the front, glowing amber eyes, bronze armour plates on its back and thin strings trailing from its back. It is a four-legs-and-more crawler, never standing like a human. ")
SPIDER_ROWS = ("Row 1 (7 frames): idle, legs flexing a little, body bobbing. Row 2 (7 frames): a full crawling cycle moving right, legs alternating. "
               "Row 3 (7 frames): attack: rears up, lunges forward with the front legs and fangs, strikes, recovers. Row 4 (7 frames): hit reaction: recoils, legs buckle, recovers. "
               "Row 5 (7 frames): dying: legs fold, body drops and comes apart into wooden pieces, last frame is the settled wreck. ")
BOSS = ("Character: 安禄山 (Mukade), the villain of the Naruto movie 'The Lost Tower': a tall, broad, imposing armoured ninja commander in dark bronze-and-black Rōran armour with a segmented "
        "centipede-like tail of armour plates, long dark hair, a cold face, one arm replaced by a glowing cyan dragon-vein energy cannon. Taller and heavier than the puppet soldiers, "
        "about four heads tall, same painted game art style. ")
BOSS_ROWS = ("Row 1 (6 frames): idle, menacing breathing, tail plates swaying. Row 2 (6 frames): a heavy walking cycle moving right. "
             "Row 3 (6 frames): attack1: a heavy two-handed puppet-style smash: raise, slam, impact, recover. "
             "Row 4 (6 frames): attack2: aiming the cyan energy cannon arm and firing a blast, recoil, lower the arm. "
             "Row 5 (6 frames): hit reaction: flinch back, stagger, recover. Row 6 (6 frames): dying: stagger, fall to the knees, collapse, last frame is the fallen body. ")


def spider_sheet() -> Path:
    return generate("lanran_spider_puppet", GRID + STYLE + SPIDER + SPIDER_ROWS, (2048, 1456), [STYLE_REFERENCE, TOWER_REFERENCE])


def boss_sheet() -> Path:
    return generate("anrokuzan_boss", GRID_6 + STYLE + BOSS + BOSS_ROWS, (2048, 2048), [STYLE_REFERENCE, TOWER_REFERENCE])
