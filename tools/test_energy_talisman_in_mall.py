import unittest

import test_monster_rewards as rewards

ENERGY_TALISMAN = 15_027_001
COMMON_TAB, ACTIVITY_TAB = 0, 6


class EnergyTalismanMallTests(unittest.TestCase):
    def test_the_common_tab_lists_the_energy_talisman_and_both_tabs_price_it_at_fifty_thousand_yuanbao(self):
        session = rewards.session(1)
        self.assertEqual((ENERGY_TALISMAN in session._cash_shop_item_ids(COMMON_TAB), session._cash_shop_price(ENERGY_TALISMAN, COMMON_TAB), session._cash_shop_price(ENERGY_TALISMAN, ACTIVITY_TAB)),
                         (True, 50_000, 50_000))
