"""满配装备: a piece of equipment at its best, given as a gift (the gift's "fullGear" key).

  orange                       aptitude 5
  extra attributes             six, each at the top of its range
  innate attribute (天生)      full (the item's base value)
  stars                        11 (强化 to 10, then 精炼 to 11)
  gems                         every socket (six on an orange piece) holds the best level-10 gem the piece's type accepts
"""
from __future__ import annotations

ORANGE = 5
EXTRA_ATTRIBUTES = 6
STARS = 11
GEM_SLOTS = 6
GEM_LEVEL = 10
# 红 黄 蓝 绿 白 黑 宝石 at level 10 (影): the ids run 13000009, 13010009 ...
GEM_IDS = tuple(13_000_009 + 10_000 * colour for colour in range(6))


def best_gem(accepted_attribute_types: set[int], gems: list[list[int]]) -> list[int] | None:
    """The strongest of the gems [stone id, level, attribute type, skill id, value] that the piece accepts."""
    accepted = [gem for gem in gems if gem[2] in accepted_attribute_types]
    return max(accepted, key=lambda gem: gem[4], default=None)


def gem_rows(gem: list[int] | None) -> list[list[int]]:
    """One row per socket, each its own copy."""
    return [list(gem) for _ in range(GEM_SLOTS)] if gem else []
