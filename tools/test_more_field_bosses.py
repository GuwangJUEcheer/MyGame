"""Five more field bosses of the 四战 zone maps: 初代火影, 二代火影, 长门, 大蛇丸 and the 神树根须巨像."""
from pathlib import Path
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
BOSSES = {
    2_100_098: ('【BOSS】秽土转生·初代火影', 178, (115_140_000, 115_150_000, 115_180_000)),
    2_100_099: ('【BOSS】秽土转生·二代火影', 176, (115_150_000, 115_160_000, 115_170_000)),
    2_100_100: ('【BOSS】秽土转生·长门', 182, (115_190_000, 115_210_000, 115_100_000)),
    2_100_101: ('【BOSS】秽土转生·大蛇丸', 176, (115_110_000, 115_130_000, 115_200_000)),
    2_100_102: ('【BOSS】神树根须巨像', 185, (115_090_000, 115_120_000, 115_080_000)),
}


class MoreFieldBossTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def test_each_boss_has_his_name_and_level_and_is_a_boss(self):
        found = {t: (self.definition(t).name, self.definition(t).level, self.definition(t).boss) for t in BOSSES}
        self.assertEqual(found, {t: (name, level, True) for t, (name, level, _) in BOSSES.items()})

    def test_each_boss_stands_in_his_maps_and_comes_back(self):
        for template, (_, _, maps) in BOSSES.items():
            for map_id in maps:
                standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
                self.assertEqual((len(standing), standing[0].respawn_seconds > 0), (1, True), (template, map_id))

    def test_no_two_bosses_of_one_map_stand_on_the_same_spot(self):
        for map_id in {m for _, _, maps in BOSSES.values() for m in maps}:
            spots = [(m.x, m.y) for m in self.catalog.get_map(map_id).monsters if self.definition(m.template_id).level >= 170
                     and self.definition(m.template_id).boss is True and self.definition(m.template_id).max_hp >= 60_000_000]
            self.assertEqual(len(spots), len(set(spots)), map_id)

    def test_they_cast_jutsu_in_most_swings(self):
        for template in BOSSES:
            attacks = self.definition(template).attacks
            plain = sum(a.probability for a in attacks if a.skill_id == 8000)
            self.assertLess(plain / sum(a.probability for a in attacks), 0.25, template)

    def test_the_art_exists(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in BOSSES for s in ('', '_info_portrait')]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_each_pays_gold_bags_yuanbao_bags_and_many_prizes(self):
        for template in BOSSES:
            money_bags, yuanbao_bags, kinds = game.FIELD_BOSS_REWARDS[template]
            drops = rewards.kill(rewards.session(1), template, extras=True)
            money = sum(1 for d in drops if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD)
            bags = sum(1 for d in drops if not d.is_money and d.item_id == game.YUANBAO_BAG_ID)
            self.assertEqual((money >= money_bags, bags >= yuanbao_bags, len({d.item_id for d in drops if not d.is_money}) >= kinds // 2),
                             (True, True, True), template)


if __name__ == '__main__':
    unittest.main()
