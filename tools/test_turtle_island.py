"""The Turtle Island arc: five maps behind a hub, four monsters with elites, five bosses and four skills."""
from pathlib import Path
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CAMP, HUB = 115_010_000, 115_220_000
MAPS = {HUB: '龟岛海岸', 115_230_000: '龟岛瀑布', 115_240_000: '海上战场', 115_250_000: '修行洞窟', 115_260_000: '渔村海港'}
CHILDREN = [map_id for map_id in MAPS if map_id != HUB]
MONSTERS = {1_000_078: '云隐忍者', 1_000_079: '鲛弹之鲨', 1_000_080: '海岛巨蟹', 1_000_081: '修行武僧'}
ELITES = {1_000_082: '【精英】云隐忍者', 1_000_083: '【精英】鲛弹之鲨', 1_000_084: '【精英】海岛巨蟹', 1_000_085: '【精英】修行武僧'}
BOSSES = {
    2_100_103: ('【BOSS】迈特凯', 188, (HUB, 115_240_000, 115_250_000)),
    2_100_104: ('【BOSS】鬼鲛·鲛肌', 186, (115_240_000, HUB, 115_260_000)),
    2_100_105: ('【BOSS】奇拉比', 187, (115_230_000, 115_250_000)),
    2_100_106: ('【BOSS】八尾·牛鬼', 190, (115_250_000, 115_230_000)),
    2_100_107: ('【BOSS】大和', 183, (HUB, 115_260_000)),
}
SKILLS = {9_413: 'attack', 9_414: 'attack', 9_415: 'add_atk', 9_416: 'attack'}
ARC_SPECIAL = {*ELITES, *BOSSES}


class TurtleIslandTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def ordinary(self, map_id):
        return [m for m in self.catalog.get_map(map_id).monsters if m.template_id not in ARC_SPECIAL]

    # the maps

    def test_the_maps_have_their_names(self):
        self.assertEqual({m: self.catalog.get_map(m).name for m in MAPS}, MAPS)

    def test_the_camp_leads_to_the_hub_and_the_hub_to_every_other_map_and_each_leads_back(self):
        camp_targets = [p.target_map_id for p in self.catalog.get_map(CAMP).portals.values()]
        hub = self.catalog.get_map(HUB)
        self.assertIn(HUB, camp_targets)
        self.assertEqual(sorted(p.target_map_id for p in hub.portals.values() if p.target_map_id in MAPS), sorted(CHILDREN))
        for map_id in CHILDREN:
            entrance = next(p for p in hub.portals.values() if p.target_map_id == map_id)
            (back,) = self.catalog.get_map(map_id).portals.values()
            self.assertEqual((back.target_map_id, back.target_portal_name), (HUB, entrance.name), map_id)
            self.assertIsNotNone(hub.foothold_below(entrance.x, entrance.y), map_id)

    def test_the_hub_leads_back_to_the_camp(self):
        back = [p for p in self.catalog.get_map(HUB).portals.values() if p.target_map_id == CAMP]
        self.assertEqual(len(back), 1)

    # the monsters

    def test_each_monster_has_its_name_and_level_and_casts_jutsu(self):
        for template, name in MONSTERS.items():
            definition = self.definition(template)
            casts = any(game.FakeFlashSession._attack_element(a.skill_id) for a in definition.attacks)
            self.assertEqual((definition.name, definition.level, casts), (name, 175, True), template)

    def test_every_map_has_two_or_three_kinds_of_monster_in_numbers(self):
        for map_id in MAPS:
            kinds = {m.template_id for m in self.ordinary(map_id)}
            self.assertTrue(kinds <= set(MONSTERS) and 2 <= len(kinds) <= 3 and len(self.ordinary(map_id)) >= 20, (map_id, kinds))

    def test_each_elite_is_an_elite_reward_source_and_much_stronger(self):
        for (elite, name), base in zip(ELITES.items(), MONSTERS):
            definition, plain = self.definition(elite), self.definition(base)
            self.assertTrue(definition.name == name and game.FakeFlashSession._is_elite_reward_source(None, definition)
                            and definition.max_hp == plain.max_hp * 4, elite)

    def test_every_map_holds_elites(self):
        for map_id in MAPS:
            self.assertGreaterEqual(sum(1 for m in self.catalog.get_map(map_id).monsters if m.template_id in ELITES), 2, map_id)

    # the bosses

    def test_each_boss_has_his_name_and_level_and_is_a_boss(self):
        found = {t: (self.definition(t).name, self.definition(t).level, self.definition(t).boss) for t in BOSSES}
        self.assertEqual(found, {t: (name, level, True) for t, (name, level, _) in BOSSES.items()})

    def test_each_boss_stands_in_his_maps_and_comes_back(self):
        for template, (_, _, maps) in BOSSES.items():
            for map_id in maps:
                standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
                self.assertEqual((len(standing), standing[0].respawn_seconds > 0), (1, True), (template, map_id))

    def test_no_two_bosses_of_one_map_stand_on_the_same_spot(self):
        for map_id in MAPS:
            spots = [(m.x, m.y) for m in self.catalog.get_map(map_id).monsters if m.template_id in BOSSES]
            self.assertEqual(len(spots), len(set(spots)), map_id)

    def test_the_bosses_cast_jutsu_in_most_swings(self):
        for template in BOSSES:
            attacks = self.definition(template).attacks
            plain = sum(a.probability for a in attacks if a.skill_id in (8000, 8027, 8028))
            self.assertLess(plain / sum(a.probability for a in attacks), 0.30, template)

    def test_guy_casts_the_gates_and_both_beasts_and_kisame_the_shark_bomb(self):
        guy = {a.skill_id for a in self.definition(2_100_103).attacks}
        kisame = {a.skill_id for a in self.definition(2_100_104).attacks}
        self.assertTrue({9_413, 9_414, 9_415} <= guy and 9_416 in kisame)

    # the skills

    def test_the_new_skills_have_their_effect_types_and_art(self):
        types = {s: self.catalog.get_skill_definition(s).effect_type for s in SKILLS}
        files = [f'swf/Skill/Skill_000_skill_{s:07d}.swf' for s in SKILLS]
        files += [f'swf/Skill/Skill_000_skill_{s:07d}_{"effect" if s == 9_415 else "hit_0"}.swf' for s in SKILLS]
        self.assertEqual((types, [f for f in files if not (WWW / f).exists()]), (SKILLS, []))

    def test_the_eight_gates_double_guys_attack_for_thirty_seconds(self):
        self.assertEqual(game.KAGE_SHIELD_SKILLS[9_415], ('copy_add_atk', 100.0, 30.0))

    # art and rewards

    def test_the_art_and_backgrounds_exist(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in (*MONSTERS, 2_100_103, 2_100_104, 2_100_105, 2_100_107) for s in ('', '_info_portrait')]
        files += [f'swf/Back/Back_battlefield_{m}.swf' for m in MAPS]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_each_boss_pays_gold_bags_and_yuanbao_bags(self):
        for template in BOSSES:
            money_bags, yuanbao_bags, _ = game.FIELD_BOSS_REWARDS[template]
            drops = rewards.kill(rewards.session(1), template, extras=True)
            money = sum(1 for d in drops if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD)
            bags = sum(1 for d in drops if not d.is_money and d.item_id == game.YUANBAO_BAG_ID)
            self.assertEqual((money >= money_bags, bags >= yuanbao_bags), (True, True), template)

    def test_the_new_elites_pay_the_zone_elite_reward(self):
        self.assertTrue(set(ELITES) <= set(game.ZONE_ELITE_IDS))


if __name__ == '__main__':
    unittest.main()
