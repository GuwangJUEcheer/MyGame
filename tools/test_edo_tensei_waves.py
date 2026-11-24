"""秽土转生 copy: a hundred ordinary monsters in every wave, a boss on every fifth wave (one each), and all four on the last."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
WAVES_PER_LEVEL = {level: CATALOG.copy_wave_plan(game.EDO_TENSEI_COPY_ID, level) for level in (55, 80, 100, 160)}


def bosses_in(wave):
    return [template for template in wave if CATALOG.get_monster_definition(template).boss]


class EdoTenseiWaveTests(unittest.TestCase):
    def test_every_fifth_wave_has_one_boss_and_the_last_has_four(self):
        for level, waves in WAVES_PER_LEVEL.items():
            self.assertEqual(len(waves), 20, level)
            self.assertEqual([len(bosses_in(wave)) for wave in waves],
                             [1 if number in (5, 10, 15) else 4 if number == 20 else 0 for number in range(1, 21)], level)

    def test_later_boss_waves_bring_stronger_bosses(self):
        for level, waves in WAVES_PER_LEVEL.items():
            levels = [max(CATALOG.get_monster_definition(t).level for t in bosses_in(waves[index])) for index in (4, 9, 14, 19)]
            self.assertEqual(levels, sorted(levels), level)

    def test_every_wave_has_a_hundred_ordinary_monsters_and_the_bosses_come_on_top(self):
        for level, waves in WAVES_PER_LEVEL.items():
            for number, wave in enumerate(waves, start=1):
                ordinary = [template for template in wave if not CATALOG.get_monster_definition(template).boss]
                self.assertEqual(len(ordinary), game.EDO_TENSEI_WAVE_MONSTERS, (level, number))

    def test_the_other_wave_copy_is_unchanged(self):
        waves = CATALOG.copy_wave_plan(3, 55)
        self.assertEqual([len(bosses_in(wave)) for wave in waves].count(0), len(waves) - 1)


if __name__ == '__main__':
    unittest.main()
