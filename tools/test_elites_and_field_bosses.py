"""Elite monsters and field bosses (守财鼠, 黑绝, 十尾幼体) of the 四战 zone maps."""
from pathlib import Path
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
ZONE_MAPS = (115_080_000, 115_090_000, 115_100_000, *range(115_110_000, 115_220_000, 10_000))
ELITES = {
    1_000_070: '【精英】白绝', 1_000_071: '【精英】神树根兽', 1_000_072: '【精英】秽土转生忍者', 1_000_073: '【精英】漩涡面具兵',
    1_000_074: '【精英】求道玉', 1_000_075: '【精英】秽土转生剑士', 1_000_076: '【精英】秽土转生忍术师', 1_000_077: '【精英】秽土转生巨兵',
}
RAT, BLACK_ZETSU, CUB = game.TREASURE_RAT_ID, game.BLACK_ZETSU_ID, game.TEN_TAILS_CUB_ID
BOSS_MAPS = {
    RAT: (115_080_000, 115_150_000, 115_200_000, 115_170_000, 115_130_000),
    BLACK_ZETSU: (115_090_000, 115_140_000, 115_110_000, 115_210_000),
    CUB: (115_120_000, 115_190_000, 115_160_000, 115_180_000),
}


class EliteAndFieldBossTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def templates_in(self, map_id):
        return [m.template_id for m in self.catalog.get_map(map_id).monsters]

    # elites

    def test_each_elite_has_its_name_and_is_an_elite_reward_source(self):
        for template, name in ELITES.items():
            definition = self.definition(template)
            self.assertEqual((definition.name, game.FakeFlashSession._is_elite_reward_source(None, definition)), (name, True), template)

    def test_an_elite_is_much_stronger_than_the_plain_monster(self):
        plain, elite = self.definition(1_000_067), self.definition(1_000_075)
        # the 172-level elites are kept as they are (docs/数值方案2); the plain monsters follow the new curve, so only the order is asserted
        self.assertTrue(elite.max_hp > plain.max_hp and elite.attack > plain.attack and elite.defence > plain.defence)

    def test_every_zone_map_holds_elites_among_its_monsters(self):
        for map_id in ZONE_MAPS:
            templates = self.templates_in(map_id)
            self.assertGreaterEqual(sum(1 for t in templates if t in ELITES), 3, map_id)

    # the field bosses

    def test_the_bosses_have_their_names_levels_and_jutsu(self):
        found = [(self.definition(t).name, self.definition(t).level, self.definition(t).boss) for t in BOSS_MAPS]
        self.assertEqual(found, [('【BOSS】守财鼠', 172, True), ('【BOSS】黑绝', 175, True), ('【BOSS】十尾幼体', 180, True)])
        for template in BOSS_MAPS:
            casts = any(game.FakeFlashSession._attack_element(a.skill_id) for a in self.definition(template).attacks)
            self.assertTrue(casts, template)

    def test_each_boss_stands_in_his_maps_and_comes_back(self):
        for template, maps in BOSS_MAPS.items():
            for map_id in maps:
                standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
                self.assertEqual((len(standing), standing[0].respawn_seconds > 0), (1, True), (template, map_id))

    def test_the_rat_is_fast_and_evasive_but_weak_to_hit_back(self):
        rat, black = self.definition(RAT), self.definition(BLACK_ZETSU)
        self.assertTrue(rat.speed > black.speed and rat.evasion > black.evasion and rat.attack < black.attack)

    def test_the_bosses_cast_jutsu_in_most_swings(self):
        for template in BOSS_MAPS:
            attacks = self.definition(template).attacks
            plain = sum(a.probability for a in attacks if a.skill_id == 8000)
            self.assertLess(plain / sum(a.probability for a in attacks), 0.25, template)

    def test_the_art_exists(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in BOSS_MAPS for s in ('', '_info_portrait')]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    # the rewards

    def drops(self, template):
        return rewards.kill(rewards.session(1), template, extras=True)

    def test_the_rat_pays_forty_bags_of_gold(self):
        money = [d for d in self.drops(RAT) if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD]
        self.assertEqual(len(money), 40)

    def test_an_elite_adds_only_a_five_percent_money_bag_to_what_a_plain_monster_drops(self):
        rows = game.FakeFlashSession._zone_elite_reward_rows()
        self.assertEqual([(row['kind'], row['prob10000']) for row in rows], [('money', 500)])

    def test_the_other_bosses_pay_their_yuanbao_bags(self):
        found = {t: sum(1 for d in self.drops(t) if not d.is_money and d.item_id == game.YUANBAO_BAG_ID) for t in (RAT, BLACK_ZETSU, CUB)}
        self.assertEqual(found, {RAT: 0, BLACK_ZETSU: 3, CUB: 5})


if __name__ == '__main__':
    unittest.main()
