import unittest

import start_nya_208_isolated as launcher

ENERGY_TALISMAN = 15_027_001


class EnergyTalismanMallTests(unittest.TestCase):
    def test_the_common_tab_sells_the_energy_talisman_for_fifty_thousand_yuanbao(self):
        common = launcher.load_nya208_cash_catalog()[0]
        self.assertEqual([row["now_price"] for row in common if row["item_id"] == ENERGY_TALISMAN], [50_000])


class EightGatesTalismanMallTests(unittest.TestCase):
    def test_the_common_tab_sells_the_eight_gates_talisman_for_ten_thousand_yuanbao(self):
        common = launcher.load_nya208_cash_catalog()[0]
        self.assertEqual([row["now_price"] for row in common if row["item_id"] == 16_000_027], [10_000])


class EightGatesTalismanMallTests(unittest.TestCase):
    def test_the_common_tab_sells_the_eight_gates_talisman_for_fifty_yuanbao(self):
        common = launcher.load_nya208_cash_catalog()[0]
        self.assertEqual([row["now_price"] for row in common if row["item_id"] == 16_000_027], [50])
