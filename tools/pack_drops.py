"""Gift-pack drops of monsters and Bosses, driven by the ``packDrops`` table of the editor's monster-drop rules.

An ordinary kill rolls at most one pack: the A pool first, then the B pool. A Boss kill rolls at most one pack too, SS first, then S, then A,
so the three chances are exclusive (their sum is the chance of any pack). A pool that is empty never pays, so an unreviewed SS list is simply off.

Config shape (all chances are per million kills for monsters and per ten thousand for Bosses):

    "packDrops": {
      "pools": {"b_mid": [item ids], ...},
      "normal": [{"minLevel": 40, "maxLevel": 59, "bPerMillion": 1000, "aPerMillion": 100, "bPool": "b_mid", "aPool": "a_mid"}, ...],
      "elite": {"multiplier": 4, "sMinLevel": 120, "sPerMillion": 200, "sPool": "s_mid"},
      "boss": {"late": {"aPer10000": 1500, "sPer10000": 300, "ssPer10000": 10, "aPool": ..., "sPool": ..., "ssPool": ...}, ...},
      "bossClassByTemplate": {"2100003": "late", ...},
      "hidden": {"30001": {"tier": "稀有", "bPerMillion": 8000, "aPerMillion": 3000, "sPerMillion": 300, "bPool": ..., "aPool": ..., "sPool": ...}, ...}
    }

A hidden map's table may also carry "bossEquipment": {"orangePercent": 30, "orangeStars": 5, "purpleStars": [9, 10]}: each Boss kill there drops one piece of equipment of the Boss's own level,
orange at that star level with that chance, otherwise purple at one of the purple star levels.

A hidden map (copy id) drops by its own table: one pack per kill, S first, then A, then B, so a map's quality shows in how often the better packs come.
"""
from __future__ import annotations

import random
from typing import Any, Mapping

MILLION = 1_000_000
TEN_THOUSAND = 10_000


class PackDropRules:
    def __init__(self, config: Mapping[str, Any] | None) -> None:
        self.config: Mapping[str, Any] = config if isinstance(config, Mapping) else {}

    def _pool(self, name: Any) -> tuple[int, ...]:
        pools = self.config.get("pools")
        items = pools.get(str(name)) if isinstance(pools, Mapping) else None
        return tuple(int(item_id) for item_id in items) if isinstance(items, list) else ()

    def _band(self, level: int) -> Mapping[str, Any] | None:
        for band in self.config.get("normal") or ():
            if isinstance(band, Mapping) and band.get("minLevel", 0) <= level <= band.get("maxLevel", 0):
                return band
        return None

    @staticmethod
    def _hit(rng: random.Random, chance: float, scale: int) -> bool:
        return chance > 0 and rng.randrange(scale) < min(scale, round(chance))

    def monster_pack(self, level: int, rng: random.Random, *, elite: bool = False, rate_multiplier: float = 1.0) -> int | None:
        """The pack one ordinary or elite kill drops, if any."""
        band = self._band(level)
        if band is None:
            return None
        elite_config = self.config.get("elite") if isinstance(self.config.get("elite"), Mapping) else {}
        scale = float(elite_config.get("multiplier", 1)) if elite else 1.0
        if elite and level >= int(elite_config.get("sMinLevel", 10**9)):
            pool = self._pool(elite_config.get("sPool"))
            if pool and self._hit(rng, elite_config.get("sPerMillion", 0) * rate_multiplier, MILLION):
                return rng.choice(pool)
        for chance_key, pool_key in (("aPerMillion", "aPool"), ("bPerMillion", "bPool")):
            pool = self._pool(band.get(pool_key))
            if pool and self._hit(rng, band.get(chance_key, 0) * scale * rate_multiplier, MILLION):
                return rng.choice(pool)
        return None

    def boss_class(self, template_id: int) -> str | None:
        classes = self.config.get("bossClassByTemplate")
        return classes.get(str(template_id)) if isinstance(classes, Mapping) else None

    def boss_pack(self, template_id: int, rng: random.Random) -> int | None:
        """The one extra pack a Boss kill drops, if any: SS, then S, then A, as one exclusive draw."""
        boss_class = self.boss_class(template_id)
        table = (self.config.get("boss") or {}).get(boss_class) if boss_class else None
        if not isinstance(table, Mapping):
            return None
        roll = rng.randrange(TEN_THOUSAND)
        threshold = 0
        for chance_key, pool_key in (("ssPer10000", "ssPool"), ("sPer10000", "sPool"), ("aPer10000", "aPool")):
            pool = self._pool(table.get(pool_key))
            if not pool:
                continue
            threshold += max(0, int(table.get(chance_key, 0)))
            if roll < threshold:
                return rng.choice(pool)
        return None

    def boss_pet_equipment(self, template_id: int, rng: random.Random) -> tuple[int, int] | None:
        """(aptitude, star level) of the pet equipment a Boss of the open world drops with every kill, or None when its class has no such rule."""
        boss_class = self.boss_class(template_id)
        table = (self.config.get("boss") or {}).get(boss_class) if boss_class else None
        rule = table.get("petEquipment") if isinstance(table, Mapping) else None
        if not isinstance(rule, Mapping):
            return None
        if rng.randrange(100) < int(rule.get("orangePercent", 0)):
            return 5, int(rule.get("orangeStars", 5))
        return 4, int(rng.choice(rule.get("purpleStars") or [5]))

    def hidden_pack(self, copy_id: int, rng: random.Random, *, rate_multiplier: float = 1.0) -> int | None:
        """The pack one kill inside a hidden map drops, if any (S, then A, then B as one exclusive draw)."""
        hidden = self.config.get("hidden")
        table = hidden.get(str(copy_id)) if isinstance(hidden, Mapping) else None
        if not isinstance(table, Mapping):
            return None
        roll = rng.randrange(MILLION)
        threshold = 0.0
        for chance_key, pool_key in (("sPerMillion", "sPool"), ("aPerMillion", "aPool"), ("bPerMillion", "bPool")):
            pool = self._pool(table.get(pool_key))
            if not pool:
                continue
            threshold += max(0, table.get(chance_key, 0)) * rate_multiplier
            if roll < threshold:
                return rng.choice(pool)
        return None

    def is_hidden_map(self, copy_id: int | None) -> bool:
        hidden = self.config.get("hidden")
        return copy_id is not None and isinstance(hidden, Mapping) and str(copy_id) in hidden

    def hidden_boss_equipment(self, copy_id: int | None, rng: random.Random) -> tuple[int, int] | None:
        """(aptitude, star level) of the equipment a Boss of this hidden map drops, or None when the map has no such rule. Aptitude 5 is orange, 4 purple."""
        hidden = self.config.get("hidden")
        table = hidden.get(str(copy_id)) if isinstance(hidden, Mapping) else None
        rule = table.get("bossEquipment") if isinstance(table, Mapping) else None
        if not isinstance(rule, Mapping):
            return None
        if rng.randrange(100) < int(rule.get("orangePercent", 0)):
            return 5, int(rule.get("orangeStars", 5))
        return 4, int(rng.choice(rule.get("purpleStars") or [9]))
