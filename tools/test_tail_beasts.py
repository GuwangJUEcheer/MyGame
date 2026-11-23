"""Exercise fusion/prizes with actual GameData, wire handlers and disposable saves."""
import copy
import hashlib
from pathlib import Path
import random
import socket
import sys
import tempfile
import time
import unittest

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import build_tail_beasts as patch


class TailBeastGameplayTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original_catalog = game.GAME_DATA_CATALOG
        cls.catalog = game.GameDataCatalog(patch.CANDIDATE / 'dat/GameData.dat')
        game.GAME_DATA_CATALOG = cls.catalog

    @classmethod
    def tearDownClass(cls):
        game.GAME_DATA_CATALOG = cls.original_catalog

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='tail-beast-regression-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.path = Path(self.temp.name) / 'save.json'
        self.store = game.SinglePlayerStore(self.path)
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.messages = []
        self.session.send_text = self.messages.append
        self.store.state.inventory.clear()
        self.store.state.pets.clear()
        self.store.state.money = 100_000_000
        self.session.character.level = 150
        self.session.random = random.Random(123)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.connection.close()
        self.temp.cleanup()

    def ready_pet(self):
        pet = game.PetState(unique_id=90001, dream=70, savvy=20, level=50, blessing=87,
                            position=game.op(game.PetPosition.BAG))
        self.store.state.pets = {pet.unique_id: pet}
        return pet

    def material(self, item_id, count=6000):
        return self.session._add_inventory_item(item_id, count)[0]

    def fuse(self, pet, selection):
        self.session.handle_pet_action(f'{game.op(game.ClientOpcode.PET_ACTION)}:22:{pet.unique_id}:{selection}')

    def test_all_nine_buttons_fuse_charge_exact_cost_and_survive_reload(self):
        self.assertEqual({int(value) for value in game.PetSoulFusionSelection}, set(range(9)))
        for selection in game.PetSoulFusionSelection:
            with self.subTest(selection=selection):
                self.store.state.inventory.clear()
                self.store.state.money = 100_000_000
                pet = self.ready_pet()
                target = int(selection.target_pet_id())
                cost = self.catalog.get_pet_evolution_config(target)
                self.material(cost['needItemId'], 6001)
                self.fuse(pet, int(selection))
                self.assertEqual(pet.item_id, target)
                self.assertEqual(pet.name, self.catalog.get_pet_name(target))
                self.assertEqual(self.store.state.money, 70_000_000)
                self.assertEqual(self.session._inventory_item_quantity(cost['needItemId']), 1)
                self.assertEqual((pet.dream, pet.level, pet.savvy, pet.blessing), (70, 50, 20, 0))
                self.assertEqual(set(pet.skills), set(self.catalog.get_pet_default_skills(target)))
                self.assertTrue(all(getattr(pet, 'potential_real_' + attribute) >= 6198 for attribute in ('atk', 'def', 'dex', 'str')))
                loaded = game.SinglePlayerStore(self.path).state.pets[pet.unique_id]
                self.assertEqual((loaded.item_id, loaded.name, loaded.dream, loaded.skills), (pet.item_id, pet.name, pet.dream, pet.skills))
                payload = f'{game.op(game.ServerOpcode.PET_ACTION)}:15:'
                self.assertTrue(any(message.startswith(payload) for message in self.messages))

    def test_existing_permanent_training_above_template_cap_is_preserved(self):
        pet = self.ready_pet()
        for attr in ('atk', 'def', 'dex', 'str'):
            setattr(pet, 'potential_real_' + attr, 9000)
            setattr(pet, 'potential_total_' + attr, 10000)
        self.material(16000214)
        self.fuse(pet, 6)
        self.assertEqual(pet.item_id, 409)
        self.assertTrue(all(getattr(pet, 'potential_real_' + attr) >= 9000 and getattr(pet, 'potential_total_' + attr) >= 10000 for attr in ('atk', 'def', 'dex', 'str')))

    def test_missing_souls_gold_aptitude_or_dream_do_not_charge_or_transform(self):
        for reason in ('souls', 'gold', 'aptitude', 'dream'):
            with self.subTest(reason=reason):
                self.store.state.inventory.clear()
                self.store.state.money = 29_999_999 if reason == 'gold' else 100_000_000
                pet = self.ready_pet()
                if reason == 'aptitude':
                    pet.aptitude = 3
                if reason == 'dream':
                    pet.dream = 0
                self.material(16000212, 5999 if reason == 'souls' else 6000)
                before = copy.deepcopy((pet, self.store.state.money, self.store.state.inventory))
                self.fuse(pet, 4)
                self.assertEqual((pet, self.store.state.money, self.store.state.inventory), before)

    def test_all_fused_beasts_reject_a_second_fusion(self):
        for selection in game.PetSoulFusionSelection:
            pet = self.ready_pet()
            pet.item_id = int(selection.target_pet_id())
            self.store.state.inventory.clear()
            self.material(16000210)
            before = copy.deepcopy((pet, self.store.state.money, self.store.state.inventory))
            self.fuse(pet, 0)
            self.assertEqual((pet, self.store.state.money, self.store.state.inventory), before)

    def test_invalid_selection_is_non_destructive(self):
        pet = self.ready_pet()
        self.material(16000210)
        before = copy.deepcopy((pet, self.store.state.money, self.store.state.inventory))
        for index in (-1, 9, 999):
            self.fuse(pet, index)
        self.assertEqual((pet, self.store.state.money, self.store.state.inventory), before)

    def test_every_new_beast_can_use_dream_orbs_and_train_savvy(self):
        for _, target, *_ in patch.BEASTS:
            with self.subTest(target=target):
                self.store.state.inventory.clear()
                pet = self.ready_pet()
                pet.item_id = target
                orb = self.material(15040001, 1)
                self.assertTrue(self.session._use_parameterized_item(orb.slot, self.catalog.get_item_definition(15040001), {'petUid': pet.unique_id}))
                self.assertEqual(pet.dream, 71)
                self.assertEqual(self.session._inventory_item_quantity(15040001), 0)
                self.material(16000014, 600)
                previous = pet.savvy
                # Real probability path, enough attempts for the existing 6% rule.
                for attempt in range(100):
                    if pet.savvy > previous:
                        break
                    self.session._increase_pet_savvy(pet)
                self.assertEqual(pet.savvy, previous + 1)
                self.assertLess(self.session._inventory_item_quantity(16000014), 600)

    def test_new_skills_apply_supported_monster_statuses(self):
        class TriggerRandom(random.Random):
            def random(self):
                return 0.0
        self.session.random = TriggerRandom()
        for _, _, _, skill_id, *_ in patch.BEASTS:
            definition = self.catalog.get_pet_skill_definition(skill_id)
            monster = game.MonsterState(object_id=200001, template_id=1000001, hp=1000, max_hp=1000)
            self.session._apply_pet_monster_status(monster, game.SkillState(skill_id), definition)
            effect = game.PET_MONSTER_DEBUFF_EFFECTS[definition.effect_type]
            self.assertIn(effect, monster.skill_statuses)
            self.assertEqual(monster.skill_statuses[effect]['skill_id'], skill_id)
            self.assertGreater(monster.skill_statuses[effect]['expires_at'], time.monotonic())

    def test_new_skills_pass_the_real_client_attack_handler_and_release_replay_guard(self):
        # Exercise actual packet validation, learned skills and replay acknowledgement.
        class TriggerRandom(random.Random):
            def random(self):
                return 0.0
        self.session.random = TriggerRandom()
        for _, target, _, skill_id, *_ in patch.BEASTS:
            pet = self.ready_pet()
            pet.item_id = target
            pet.position = game.op(game.PetPosition.ATTACKING)
            pet.skills = {skill_id: game.SkillState(skill_id), 102: game.SkillState(102)}
            monster = game.MonsterState(object_id=200001, template_id=1000001, hp=1000, max_hp=1000)
            self.session.monsters[monster.object_id] = monster
            fields = [self.session.character.character_id, pet.unique_id, 0, 0, 0, 0, 0, 0, 0, skill_id, 1, 0, 0, '-', monster.object_id]
            self.session.handle_pet_attack(str(game.op(game.ClientOpcode.PET_ATTACK)) + ':' + ':'.join(map(str, fields)))
            definition = self.catalog.get_pet_skill_definition(skill_id)
            self.assertIn(game.PET_MONSTER_DEBUFF_EFFECTS[definition.effect_type], monster.skill_statuses)
            self.assertIn(f'{game.op(game.ServerOpcode.SKILL_BACK)}:{skill_id}', self.messages)

    def test_800_soul_boxes_open_into_all_nine_materials_without_quantity_loss(self):
        box = self.material(11010091, 800)
        definition = self.catalog.get_item_definition(11010091)
        rows = self.session._authored_gift_reward_rows(definition)
        expected = {16000210, 16000211, 16000150, 16000151, 16000212, 16000213, 16000214, 16000152, 16000178}
        self.assertEqual({row['item_id'] for row in rows}, expected)
        self.assertEqual(len({row['weight'] for row in rows}), 1)
        opened = self.session._use_authored_gift_item(box.slot, definition, 800)
        self.assertEqual(opened, 800)
        self.assertEqual(self.session._inventory_item_quantity(11010091), 0)
        self.assertEqual({item.item_id for item in self.store.state.inventory.values()}, expected)
        self.assertEqual(sum(item.quantity for item in self.store.state.inventory.values()), 800)
        reloaded = game.SinglePlayerStore(self.path)
        self.assertEqual(sum(item.quantity for item in reloaded.state.inventory.values()), 800)

    def complete(self):
        self.session.active_copy_id = 5
        self.session.active_copy_finished = False
        self.session.active_copy_started_at = time.monotonic() - 60
        self.session._complete_active_copy()

    @staticmethod
    def wanted():
        """The prizes of the copy as the completion window pays them: multiplied, in as many stacks as it takes."""
        return {item: game.COPY_FIXED_ITEM_COUNTS[5].get(item, count * game.COPY_REWARD_MULTIPLIER) for item, count in patch.PRIZES}

    def held(self, store=None):
        totals = {}
        for item in (store or self.store).state.inventory.values():
            totals[item.item_id] = totals.get(item.item_id, 0) + item.quantity
        return totals

    def slots_needed(self):
        return sum(-(-count // game._item_stack_limit(item)) for item, count in self.wanted().items())

    def test_team7_completion_window_and_actual_claim_match_exact_rewards_once(self):
        self.complete()
        m = game.COPY_REWARD_MULTIPLIER
        self.assertTrue(any(f'15029001&{50 * m}@11010091&100@15040001&{5 * m}' in msg for msg in self.messages))
        self.session._claim_copy_reward(5)
        self.session._claim_copy_reward(5)
        self.assertEqual(self.held(), self.wanted())
        self.assertEqual(self.store.state.progression.stage_progress['副本待领:5'], 0)
        loaded = game.SinglePlayerStore(self.path)
        self.assertEqual(self.held(loaded), self.wanted())

    def test_full_bag_retains_pending_prize_then_allows_claim_after_freeing_space(self):
        self.store.state.bag_capacity = self.slots_needed() - 1
        self.complete()
        self.session._claim_copy_reward(5)
        self.assertEqual(self.store.state.progression.stage_progress['副本待领:5'], 1)
        self.assertFalse(self.store.state.inventory)
        self.store.state.bag_capacity = self.slots_needed()
        self.session._claim_copy_reward(5)
        self.assertEqual(self.held(), self.wanted())

    def test_prize_stacks_into_nearly_full_bag(self):
        for item, count in patch.PRIZES:
            self.material(item, 1)
        self.store.state.bag_capacity = self.slots_needed()
        self.complete()
        self.session._claim_copy_reward(5)
        self.assertEqual(self.held(), {item: count + 1 for item, count in self.wanted().items()})


class TailBeastAssetTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.before = patch.fields(patch.amf.Parser((patch.BASELINE / 'GameData.dat').read_bytes()).value())
        cls.after = patch.fields(patch.amf.Parser((patch.CANDIDATE / 'dat/GameData.dat').read_bytes()).value())
        cls.exports = {}

    def resolve(self, value):
        value = patch.fields(value)
        name = value['swfName']
        if name not in self.exports:
            relative = f'swf/{name.split("_", 1)[0]}/{name}.swf'
            file = patch.CANDIDATE / relative
            if not file.exists():
                file = patch.LIVE / relative
            self.exports[name] = patch.art_from_swf(file.read_bytes())
        self.assertIn(value['className'], self.exports[name])
        return self.exports[name][value['className']]

    def test_new_model_actions_and_icons_all_resolve_to_transparent_bitmaps(self):
        for _, pet_id, soul_id, skill_id, *_ in patch.BEASTS:
            pet = patch.fields(patch.unpack(patch.fields(self.after['Pet'])[f'{pet_id:08d}']))
            for action in ('stand0', 'move', 'attack', 'jump'):
                poses = []
                for frame in patch.fields(pet[action]).values():
                    image = self.resolve(patch.fields(frame)['value'])
                    self.assertEqual(image.getchannel('A').getextrema(), (0, 255))
                    poses.append(hashlib.sha256(image.tobytes()).digest())
                if action != 'jump':
                    self.assertGreater(len(set(poses)), 1, (pet_id, action))
            self.assertEqual(self.resolve(patch.fields(patch.fields(pet['info'])['portrait'])['value']).size, (62, 62))
            material = patch.fields(patch.unpack(patch.fields(self.after['FuZhuWuPin'])[str(soul_id)]))
            self.assertEqual(self.resolve(patch.fields(patch.fields(material['info'])['icon'])['value']).size, (34, 34))
            skill = patch.fields(patch.unpack(patch.fields(self.after['Skill'])['PetSkill']))[str(skill_id)]
            self.assertEqual(self.resolve(patch.fields(patch.fields(skill)['icon'])['value']).size, (34, 34))

    def test_existing_gameplay_maps_art_and_unrelated_overlays_are_unchanged(self):
        changed = {'Pet', 'String', 'FuZhuWuPin', 'Skill', 'LiBao', 'Etc'}
        self.assertEqual(set(self.before), set(self.after))
        for key in self.before.keys() - changed:
            self.assertEqual(patch.amf.write(self.before[key]), patch.amf.write(self.after[key]), key)
        allowed = {'Pet': {'00000404'}, 'String': {'Pet', 'FuZhuWuPin', 'PetSkill', 'LiBao'},
                   'FuZhuWuPin': set(), 'Skill': {'PetSkill'}, 'LiBao': {'11010091'}, 'Etc': {'FuBen'}}
        for section, entries in allowed.items():
            old, new = patch.fields(self.before[section]), patch.fields(self.after[section])
            for key in old.keys() - entries:
                self.assertEqual(patch.amf.write(old[key]), patch.amf.write(new[key]), (section, key))
        old = patch.fields(patch.unpack(patch.fields(self.before['Etc'])['FuBen']))
        new = patch.fields(patch.unpack(patch.fields(self.after['Etc'])['FuBen']))
        for key in old.keys() - {'4'}:
            self.assertEqual(patch.amf.write(old[key]), patch.amf.write(new[key]), key)
        # Nine-Tails only changes its default skill to match the existing preview.
        old = patch.unpack(patch.fields(self.before['Pet'])['00000404'])
        new = patch.unpack(patch.fields(self.after['Pet'])['00000404'])
        patch.put(patch.fields(patch.fields(old)['skills'])['default'], '0', patch.obj(skillid=126))
        self.assertEqual(patch.amf.write(old), patch.amf.write(new))

    def test_compiled_client_buttons_targets_and_preview_skills_match_server(self):
        manager = (patch.AUDIT / 'client-verification/scripts/com/mxw/uifl/controls/pet/PetManager.as').read_text(encoding='utf-8-sig')
        language = (patch.AUDIT / 'client-verification/scripts/en_US$message_properties.as').read_text(encoding='utf-8-sig')
        self.assertIn('[405,406,401,402,407,408,409,403,404]', manager)
        self.assertIn('[127,128,125,124,129,130,131,123,126]', manager)
        self.assertIn('一尾$1#二尾$1#三尾$1#四尾$1#五尾$1#六尾$1#七尾$1#八尾$1#九尾$1', language)
        self.assertNotIn('七尾尾(重明)', language)


if __name__ == '__main__':
    unittest.main()
