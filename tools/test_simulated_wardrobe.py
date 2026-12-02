"""Generated people made of the game's own data: outfits that exist as art, skills of their level, a hunting map of their level, a character that is only what the budget says."""
import random
import unittest
from pathlib import Path

import fake_flash_server as game
import simulated_player_wardrobe as wardrobe
from simulated_player_generator import generate_person

SWF = Path(game.GAME_DATA_PATH).parent.parent / "swf"


class WardrobeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.wardrobe = wardrobe.Wardrobe.from_game_data(game.GAME_DATA_CATALOG, SWF)
        cls.people = [generate_person(seed) for seed in range(300)]

    def outfit(self, person):
        return self.wardrobe.outfit(random.Random(person.seed), person)

    def test_every_worn_item_is_of_the_persons_job_and_level_and_has_its_art(self):
        wrong = []
        for person in self.people:
            for slot, item_id in self.outfit(person):
                info = game.GAME_DATA_CATALOG._decode_section(game.GAME_DATA_CATALOG.raw_item_sections["ZhuangBei"][f"{item_id:08d}"])["info"]
                art = (SWF / "ZhuangBei" / f"ZhuangBei_{item_id:08d}_info.swf").is_file()
                if info["reqJob"] != person.job or info["reqLevel"] > person.level or not art or slot not in wardrobe.LOOK_SLOT_OF_CATEGORY.values():
                    wrong.append((person.seed, slot, item_id))
        self.assertEqual(wrong, [])

    def test_a_person_always_wears_a_weapon_and_clothes_when_the_game_has_some_for_its_job_and_level(self):
        dressed = [person for person in self.people if {-1, -3} <= {slot for slot, _ in self.outfit(person)}]
        self.assertGreater(len(dressed), len(self.people) * 0.9)

    def test_the_same_person_gets_the_same_outfit_skills_and_map(self):
        person = self.people[7]
        first = (self.outfit(person), self.wardrobe.skills_for(random.Random(1), person), self.wardrobe.hunting_map_for(random.Random(1), person))
        second = (self.outfit(person), self.wardrobe.skills_for(random.Random(1), person), self.wardrobe.hunting_map_for(random.Random(1), person))
        self.assertEqual(first, second)

    def test_skills_are_plain_attacks_the_level_has_reached(self):
        for person in self.people:
            for skill_id in self.wardrobe.skills_for(random.Random(person.seed), person):
                definition = game.GAME_DATA_CATALOG.get_skill_definition(skill_id)
                self.assertTrue(definition.required_level <= person.level and definition.effect_type == "attack", (person.level, skill_id))

    def test_the_hunting_map_is_open_to_the_level_and_has_monsters(self):
        for person in self.people[:100]:
            map_id = self.wardrobe.hunting_map_for(random.Random(person.seed), person)
            definition = game.GAME_DATA_CATALOG.get_map(map_id)
            self.assertTrue(map_id == 0 or (definition.required_level <= person.level and definition.monsters), (person.level, map_id))


    def test_the_character_is_exactly_the_budget_with_no_bag_pets_or_equipment(self):
        person = self.people[3]
        state = wardrobe.build_state(game, person, 700_000_001, 101_030_000, 700, 400, (1001,))
        character = state.character
        points = (character.ap_atk, character.ap_def, character.ap_dex, character.ap_phy)
        self.assertEqual(
            (sum(points), character.level, character.max_hp, character.name, dict(state.inventory), dict(state.pets), list(state.skills)),
            (sum(person.attribute_points.values()), person.level, person.max_hp, person.name, {}, {}, [1001]),
        )

    def test_a_memory_character_never_writes_a_file(self):
        state = wardrobe.build_state(game, self.people[0], 700_000_002, 101_030_000, 700, 400, ())
        store = game.SinglePlayerStore.in_memory(state)
        store.save()
        store.save_now()
        self.assertFalse(store.path.exists())


if __name__ == "__main__":
    unittest.main()
