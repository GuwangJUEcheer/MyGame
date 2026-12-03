import unittest

import test_monster_rewards as rewards

ENERGY_TALISMAN = 15_027_001
COMMON_TAB, ACTIVITY_TAB = 0, 6


class EnergyTalismanMallTests(unittest.TestCase):
    def test_the_common_tab_lists_the_energy_talisman_and_both_tabs_price_it_at_fifty_thousand_yuanbao(self):
        session = rewards.session(1)
        self.assertEqual((ENERGY_TALISMAN in session._cash_shop_item_ids(COMMON_TAB), session._cash_shop_price(ENERGY_TALISMAN, COMMON_TAB), session._cash_shop_price(ENERGY_TALISMAN, ACTIVITY_TAB)),
                         (True, 50_000, 50_000))


class MallSearchTests(unittest.TestCase):
    def search(self, name):
        session = rewards.session(1)
        sent = []
        session.send_text = sent.append
        session.handle_cash_search(f"1075:6:{name}:0:0:0:20:1764740000000")
        return sent[-1]

    def test_the_search_finds_an_item_of_any_tab_by_name(self):
        self.assertTrue(self.search("能量灵符").startswith(f"1075:1:1:{ENERGY_TALISMAN}&50000"))
        self.assertNotEqual(self.search("八门神符").split(":")[1], "0")
