"""The five story arcs: 20 maps behind five hubs, 6 new monsters, 30 bosses and 8 skills with combat effects."""
from pathlib import Path
import sys
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_story_arcs as plan  # noqa: E402

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CAMP = 115_010_000
NEW_MONSTERS = {1_000_086: '佩恩傀儡', 1_000_087: '口寄巨犀', 1_000_088: '妙木山蛙兵', 1_000_089: '音忍刺客', 1_000_090: '乌鸦分身',
                1_000_091: '幻影傀儡'}
NEW_ELITES = range(1_000_092, 1_000_098)
SKILL_EFFECTS = {9_442: ('stun', None, 2.5), 9_443: ('stun', None, 2), 9_444: ('lose_mp', 40, 12), 9_445: ('lose_eq_def', 35, 10),
                 9_446: ('reduce_atk_speed', 40, 10), 9_447: ('stun', None, 3), 9_448: ('poison', 4, 10), 9_449: ('reduce_avd', None, 8)}
BOSS_IDS = range(2_100_108, 2_100_138)
MAP_IDS = [plan.map_id(i) for i in range(20)]
SPECIAL = {*NEW_ELITES, *BOSS_IDS, *range(1_000_070, 1_000_078), *range(1_000_082, 1_000_086)}


class StoryArcTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.maps, cls.parent = plan.build_maps()

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def ordinary(self, map_id):
        return [m for m in self.catalog.get_map(map_id).monsters if m.template_id not in SPECIAL]

    # maps

    def test_the_twenty_maps_have_their_names(self):
        self.assertEqual({self.catalog.get_map(zone.map_id).name for zone in self.maps.values()},
                         {zone.name for zone in self.maps.values()})
        self.assertEqual(len(self.maps), 20)

    def test_every_hub_is_reached_from_the_camp_and_every_other_map_from_its_hub_and_back(self):
        camp_targets = {p.target_map_id for p in self.catalog.get_map(CAMP).portals.values()}
        for hub_index, _, children in plan.HUBS.values():
            hub_id = plan.map_id(hub_index)
            self.assertIn(hub_id, camp_targets)
            hub = self.catalog.get_map(hub_id)
            self.assertTrue(any(p.target_map_id == CAMP for p in hub.portals.values()), hub_id)
            for child in children:
                child_id = plan.map_id(child)
                entrance = next(p for p in hub.portals.values() if p.target_map_id == child_id)
                (back,) = self.catalog.get_map(child_id).portals.values()
                self.assertEqual((back.target_map_id, back.target_portal_name), (hub_id, entrance.name), child_id)
                self.assertIsNotNone(hub.foothold_below(entrance.x, entrance.y), child_id)

    def test_every_map_holds_two_or_three_kinds_of_monster_in_numbers_and_elites(self):
        for map_id in MAP_IDS:
            kinds = {m.template_id for m in self.ordinary(map_id)}
            elites = [m for m in self.catalog.get_map(map_id).monsters if m.template_id in SPECIAL and m.template_id not in BOSS_IDS]
            self.assertTrue(2 <= len(kinds) <= 3 and len(self.ordinary(map_id)) >= 20 and len(elites) >= 2, (map_id, kinds, len(elites)))

    # monsters

    def test_each_new_monster_has_its_name_level_jutsu_and_own_skill(self):
        for template, name in NEW_MONSTERS.items():
            definition = self.definition(template)
            skills = {a.skill_id for a in definition.attacks}
            casts = any(game.FakeFlashSession._attack_element(s) for s in skills)
            self.assertEqual((definition.name, definition.level, casts, plan.OWN_SKILL[template] in skills), (name, 180, True, True), template)

    def test_each_new_monster_has_an_elite(self):
        for elite, (base, name) in zip(NEW_ELITES, NEW_MONSTERS.items()):
            definition = self.definition(elite)
            self.assertTrue(definition.name == '【精英】' + name and game.FakeFlashSession._is_elite_reward_source(None, definition)
                            and definition.max_hp == self.definition(base).max_hp * 4 and elite in game.ZONE_ELITE_IDS, elite)

    # bosses

    def test_there_are_thirty_bosses_with_their_names_and_levels(self):
        self.assertEqual(len(plan.B), 30)
        for row in plan.B:
            definition = self.definition(row[0])
            self.assertEqual((definition.name, definition.level, definition.boss), (row[1], row[5], True), row[0])

    def test_each_boss_stands_in_his_maps_and_comes_back(self):
        for boss_id, indexes in plan.BOSS_MAPS.items():
            self.assertGreaterEqual(len(indexes), 2)
            for index in indexes:
                standing = [m for m in self.catalog.get_map(plan.map_id(index)).monsters if m.template_id == boss_id]
                self.assertEqual((len(standing), standing[0].respawn_seconds > 0), (1, True), (boss_id, index))

    def test_no_two_bosses_of_one_map_stand_on_the_same_spot(self):
        for map_id in MAP_IDS:
            spots = [(m.x, m.y) for m in self.catalog.get_map(map_id).monsters if m.template_id in BOSS_IDS]
            self.assertEqual(len(spots), len(set(spots)), map_id)

    def test_each_boss_casts_his_own_skills(self):
        for row in plan.B:
            casts = {a.skill_id for a in self.definition(row[0]).attacks}
            self.assertTrue({skill for skill, _ in row[10]} <= casts, row[0])

    def test_the_bosses_use_their_skills_in_most_swings(self):
        for template in BOSS_IDS:
            attacks = self.definition(template).attacks
            plain = sum(a.probability for a in attacks if a.skill_id in (8000, 8027, 8028))
            self.assertLess(plain / sum(a.probability for a in attacks), 0.30, template)

    def test_a_stronger_boss_pays_more(self):
        low, high = game.FIELD_BOSS_REWARDS[2_100_111], game.FIELD_BOSS_REWARDS[2_100_132]
        self.assertTrue(all(h > l for h, l in zip(high, low)))

    def test_each_boss_pays_his_gold_bags_and_yuanbao_bags(self):
        for template in (2_100_111, 2_100_113, 2_100_132):
            money_bags, yuanbao_bags, _ = game.FIELD_BOSS_REWARDS[template]
            drops = rewards.kill(rewards.session(1), template, extras=True)
            money = sum(1 for d in drops if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD)
            bags = sum(1 for d in drops if not d.is_money and d.item_id == game.YUANBAO_BAG_ID)
            self.assertEqual((money >= money_bags, bags >= yuanbao_bags), (True, True), template)

    # skills and art

    def test_the_new_skills_carry_their_status_strength_and_duration(self):
        for skill_id, (status, strength, seconds) in SKILL_EFFECTS.items():
            skill = self.catalog.get_skill_definition(skill_id)
            self.assertEqual((skill.effect_type, skill.effect_duration_ms(1)), (status, round(seconds * 1000)), skill_id)
            if strength is not None:
                self.assertEqual(skill.effect_value(1), strength, skill_id)

    def test_the_art_exists(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in (*NEW_MONSTERS, *BOSS_IDS) for s in ('', '_info_portrait')]
        files += [f'swf/Back/Back_battlefield_{m}.swf' for m in MAP_IDS]
        files += [f'swf/Skill/Skill_000_skill_{s:07d}{p}.swf' for s in SKILL_EFFECTS for p in ('', '_hit_0')]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])


if __name__ == '__main__':
    unittest.main()
