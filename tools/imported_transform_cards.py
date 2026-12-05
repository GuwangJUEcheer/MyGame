"""The 变身卡 brought over from the 嗯哼休闲服单机3.0 package (content_patches/import_enheng_transform_cards.py), and the Bosses that drop them."""

ENHENG_TRANSFORM_CARD_IDS = (
    1_210_522, 1_210_523, 1_210_550, 1_210_551, 1_210_552, 1_210_553, 1_210_555, 1_210_556, 1_210_557, 1_210_558,
    1_210_559, 1_210_560, 1_210_561, 1_210_562, 1_210_563, 1_210_564, 1_210_566, 1_210_567, 1_210_568, 1_210_569,
    1_210_570, 1_210_571, 1_210_572, 1_210_573, 1_210_574, 1_210_703, 1_210_727, 1_210_801, 1_210_807,
    1_210_808, 1_210_810, 1_210_811, 1_210_812, 1_210_813, 1_210_815, 1_210_816, 1_210_818, 1_210_820, 1_210_821,
    1_210_823, 1_210_903, 1_210_906, 1_210_907, 1_210_911, 1_210_912, 1_210_999,
)
RENAMED_CARDS = {1_210_727: "千手柱间(仙人模式)"}      # the source package names it in Thai

# A public world Boss above level 100 drops one card of the set: 10% at level 100 rising by 0.5% a level to 50% at the level cap of 180.
BOSS_LEVEL_ABOVE = 100
BOSS_LEVEL_CAP = 180
CHANCE_AT_FLOOR_PER_10K, CHANCE_AT_CAP_PER_10K = 1_000, 5_000


def drop_per_10k(boss_level: int) -> int:
    if boss_level <= BOSS_LEVEL_ABOVE:
        return 0
    steps = min(boss_level, BOSS_LEVEL_CAP) - BOSS_LEVEL_ABOVE
    span = CHANCE_AT_CAP_PER_10K - CHANCE_AT_FLOOR_PER_10K
    return CHANCE_AT_FLOOR_PER_10K + span * steps // (BOSS_LEVEL_CAP - BOSS_LEVEL_ABOVE)

# The final Boss of a hidden map (a movie dungeon) and the hidden Boss it may raise drop one card of the set: 5% at level 40 rising evenly to 80% at level 170.
HIDDEN_MAP_LEVEL_FLOOR = 40
HIDDEN_MAP_LEVEL_CAP = 170
HIDDEN_MAP_CHANCE_AT_FLOOR_PER_10K, HIDDEN_MAP_CHANCE_AT_CAP_PER_10K = 500, 8_000


def hidden_map_drop_per_10k(boss_level: int) -> int:
    steps = min(max(boss_level, HIDDEN_MAP_LEVEL_FLOOR), HIDDEN_MAP_LEVEL_CAP) - HIDDEN_MAP_LEVEL_FLOOR
    span = HIDDEN_MAP_CHANCE_AT_CAP_PER_10K - HIDDEN_MAP_CHANCE_AT_FLOOR_PER_10K
    return HIDDEN_MAP_CHANCE_AT_FLOOR_PER_10K + span * steps // (HIDDEN_MAP_LEVEL_CAP - HIDDEN_MAP_LEVEL_FLOOR)
