"""Level-150 超影 equipment (named 六道 before): 27 items one tier above the level-140 神 set, dropped by monsters of level 145+."""
from pathlib import Path
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
OLD_IDS = (*range(1_010_091, 1_010_095), 1_020_090, *range(1_030_091, 1_030_095), *range(1_040_091, 1_040_095),
           *range(1_050_091, 1_050_095), *range(1_060_091, 1_060_095), 1_070_090, 1_080_090, 1_090_090, 1_100_090,
           1_110_090, 1_120_090)
NEW_IDS = tuple(old + 10 for old in OLD_IDS)


class SixPathsGearTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def equipment(self, item_id):
        return self.catalog.get_equipment_definition(item_id)

    def stats(self, item_id):
        record = self.catalog._decode_section(self.catalog.raw_equipment[f'0{item_id}'])
        return dict(pair.split(':') for pair in record['info']['addAttr'].split(';'))

    def test_there_are_twenty_seven_items_at_level_150(self):
        self.assertEqual(len(NEW_IDS), 27)
        self.assertEqual({self.equipment(i).required_level for i in NEW_IDS}, {150})

    def test_each_keeps_the_slot_and_class_of_its_140_counterpart(self):
        for old, new in zip(OLD_IDS, NEW_IDS):
            before, after = self.equipment(old), self.equipment(new)
            self.assertEqual((after.position, after.required_job, after.type_name), (before.position, before.required_job, before.type_name), new)

    def test_each_is_named_for_the_super_shadow_tier(self):
        for old, new in zip(OLD_IDS, NEW_IDS):
            before = self.catalog.get_item_definition(old).name
            self.assertEqual(self.catalog.get_item_definition(new).name, before.replace('(神)', '(超影)'), new)

    def test_the_stage_is_one_above_and_the_price_is_higher(self):
        for old, new in zip(OLD_IDS, NEW_IDS):
            self.assertEqual((self.equipment(new).stage, self.equipment(old).stage), (10, 9), new)
            self.assertGreater(self.catalog.get_item_definition(new).price, self.catalog.get_item_definition(old).price, new)

    def test_every_stat_is_one_and_a_half_times_the_140_item_and_ignore_def_is_20(self):
        for old, new in zip(OLD_IDS, NEW_IDS):
            before, after = self.stats(old), self.stats(new)
            self.assertEqual(set(before), set(after), new)
            for name, value in before.items():
                expected = 20 if name == 'ignore_def' else round(int(value) * 1.5)
                self.assertEqual(int(after[name]), expected, (new, name))

    def test_the_icons_exist(self):
        self.assertEqual([i for i in NEW_IDS if not (WWW / f'swf/ZhuangBei/ZhuangBei_0{i}_info.swf').exists()], [])

    def test_high_level_monsters_now_drop_the_new_tier(self):
        pool = set(self.catalog.drop_candidates_by_kind(172, True)['equipment'])
        self.assertEqual(pool, set(NEW_IDS))

    def test_monsters_below_145_still_drop_the_old_tier(self):
        pool = set(self.catalog.drop_candidates_by_kind(140, True)['equipment'])
        self.assertTrue(pool and not pool & set(NEW_IDS))


if __name__ == '__main__':
    unittest.main()
