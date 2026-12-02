"""Who a simulated player is and what it decides: stable people inside the level and attribute budget, and a behaviour planner that does not interrupt what matters."""
import random
import statistics
import unittest
from dataclasses import replace

from simulated_player_behavior import (
    CHECK_SECONDS, HOSTILE_SECONDS, MEDITATE_BELOW, MEDITATE_UNTIL, Behavior, BehaviorPlanner, Facts,
)
from simulated_player_generator import (
    MAX_LEVEL, MIN_LEVEL, STYLE_WEIGHTS, Temperament, ap_budget, generate_person,
)


class GenerationTests(unittest.TestCase):
    def test_the_same_seed_is_always_the_same_person(self):
        self.assertEqual(generate_person(1234), generate_person(1234))

    def test_different_seeds_give_different_people(self):
        people = [generate_person(seed) for seed in range(200)]
        self.assertGreater(len({person.name for person in people}), 100)

    def test_levels_stay_inside_one_to_one_hundred_and_follow_the_normal_curve(self):
        levels = [generate_person(seed).level for seed in range(5_000)]
        self.assertEqual(
            (min(levels) >= MIN_LEVEL, max(levels) <= MAX_LEVEL, 47 <= statistics.mean(levels) <= 53, 16 <= statistics.pstdev(levels) <= 21),
            (True, True, True, True),
        )

    def test_the_mean_and_spread_of_the_levels_can_be_configured(self):
        levels = [generate_person(seed, level_mean=80, level_stddev=8).level for seed in range(2_000)]
        self.assertTrue(76 <= statistics.mean(levels) <= 83)

    def test_attribute_points_add_up_to_what_the_level_has_earned(self):
        people = [generate_person(seed) for seed in range(2_000)]
        wrong = [person for person in people if sum(person.attribute_points.values()) != ap_budget(person.level) or min(person.attribute_points.values()) < 0]
        self.assertEqual(wrong, [])

    def test_the_game_s_own_growth_gives_the_budget(self):
        self.assertEqual((ap_budget(1), ap_budget(2), ap_budget(69), ap_budget(70), ap_budget(100)), (0, 5, 340, 350, 350 + 30 * 10))

    def test_an_attacker_puts_more_into_attack_than_a_guardian_does(self):
        people = [generate_person(seed) for seed in range(2_000)]
        share = lambda person: person.attribute_points["ap_atk"] / max(1, sum(person.attribute_points.values()))   # noqa: E731
        attackers = [share(person) for person in people if person.style == "attacker"]
        guardians = [share(person) for person in people if person.style == "guardian"]
        self.assertGreater(statistics.mean(attackers), statistics.mean(guardians) + 0.2)

    def test_the_budget_can_be_replaced_by_the_rating_system_later(self):
        person = generate_person(7, budget=lambda level: 1_000)
        self.assertEqual(sum(person.attribute_points.values()), 1_000)

    def test_life_and_chakra_follow_the_level(self):
        low = next(person for person in map(generate_person, range(500)) if person.level == 1)
        self.assertEqual((low.max_hp, low.max_mp), (500, 200))

    def test_decisions_of_a_crowd_are_staggered(self):
        offsets = [generate_person(seed).decision_offset_seconds for seed in range(9)]
        self.assertGreater(len(set(offsets)), 5)


def facts(now: float, *, hp: float = 1.0, chakra: float = 1.0, in_combat: bool = False, hit: bool = False, event: bool = False) -> Facts:
    return Facts(now=now, hp_share=hp, chakra_share=chakra, in_combat=in_combat, hit_by_player=hit, event_open=event)


class PlannerCase(unittest.TestCase):
    def planner(self, *, aggression: float = 0.5, willingness: float = 0.5, restlessness: float = 0.5, seed: int = 1) -> BehaviorPlanner:
        person = replace(generate_person(seed), temperament=Temperament(aggression, willingness, restlessness), decision_offset_seconds=0.0)
        return BehaviorPlanner(person, random.Random(seed), now=0.0)

    def drive(self, planner: BehaviorPlanner, start: float, seconds: float, **kwargs) -> Behavior:
        now = start
        while now <= start + seconds:
            behavior = planner.plan(facts(now, **kwargs))
            now += CHECK_SECONDS[0]
        return behavior


class RestTests(PlannerCase):
    def test_a_hurt_player_sits_down_and_gets_up_when_recovered(self):
        planner = self.planner()
        sat = self.drive(planner, 0, 10, hp=0.2)
        still_resting = self.drive(planner, 10, 10, hp=0.6)
        recovered = self.drive(planner, 20, 10, hp=MEDITATE_UNTIL, chakra=1.0)
        self.assertEqual((sat, still_resting, recovered), (Behavior.MEDITATING, Behavior.MEDITATING, Behavior.FARMING))

    def test_low_chakra_also_sends_it_to_rest(self):
        self.assertEqual(self.drive(self.planner(), 0, 10, chakra=MEDITATE_BELOW - 0.1), Behavior.MEDITATING)


class InterruptionTests(PlannerCase):
    def test_the_periodic_review_does_not_pull_a_fighting_player_out_of_the_fight(self):
        planner = self.planner(restlessness=1.0)
        with dice_always_roll(planner, 0.0):
            behavior = self.drive(planner, 0, 400, in_combat=True)
        self.assertEqual(behavior, Behavior.FARMING)

    def test_the_review_may_give_an_idle_player_a_short_rest_which_ends(self):
        planner = self.planner(restlessness=1.0)
        with dice_always_roll(planner, 0.0):
            rested = self.drive(planner, 0, 400)
        ended = self.drive(planner, 400, 60)
        self.assertEqual((rested in (Behavior.IDLE, Behavior.FARMING), ended), (True, Behavior.FARMING))

    def test_nothing_is_thought_between_two_checks(self):
        planner = self.planner()
        planner.plan(facts(0.0))
        draws = []
        planner.rng = CountingRandom(draws)
        planner.plan(facts(planner.next_check_at - 0.01))
        self.assertEqual(draws, [])


class HostilityTests(PlannerCase):
    def test_a_player_that_was_hit_answers_and_calms_down_after_a_while(self):
        planner = self.planner(aggression=1.0)
        angry = planner.plan(facts(0.0, hit=True))
        still = self.drive(planner, 1, HOSTILE_SECONDS - 5)
        calm = self.drive(planner, HOSTILE_SECONDS + 1, 10)
        self.assertEqual((angry, still, calm), (Behavior.HOSTILE, Behavior.HOSTILE, Behavior.FARMING))

    def test_a_peaceful_player_is_never_provoked(self):
        planner = self.planner(aggression=0.0)
        self.assertEqual({planner.plan(facts(float(second), hit=True)) for second in range(50)}, {Behavior.FARMING})


class EventTests(PlannerCase):
    def test_a_willing_player_joins_an_open_activity_and_leaves_when_it_closes(self):
        planner = self.planner(willingness=1.0)
        joined = planner.plan(facts(0.0, event=True))
        busy = self.drive(planner, 1, 300, event=True, hp=0.1)         # even hurt, the timer and the rest rule do not pull it out
        left = planner.plan(facts(400.0, event=False))
        self.assertEqual((joined, busy, left), (Behavior.EVENT, Behavior.EVENT, Behavior.FARMING))

    def test_an_unwilling_player_does_not_join(self):
        planner = self.planner(willingness=0.0)
        self.assertEqual(self.drive(planner, 0, 100, event=True), Behavior.FARMING)

    def test_each_player_decides_once_per_opening_so_a_crowd_does_not_all_join(self):
        joined = 0
        for seed in range(200):
            planner = self.planner(willingness=0.5, seed=seed)
            decisions = {planner.plan(facts(float(second), event=True)) is Behavior.EVENT for second in range(30)}
            self.assertEqual(len(decisions), 1)           # all joined or none did: no flipping inside one opening
            joined += True in decisions
        self.assertTrue(70 <= joined <= 130)


class CountingRandom(random.Random):
    def __init__(self, draws):
        super().__init__(0)
        self.draws = draws

    def random(self):
        self.draws.append(1)
        return super().random()

    def uniform(self, a, b):
        self.draws.append(1)
        return super().uniform(a, b)


class dice_always_roll:
    """Make the planner's dice always roll `value` for the length of a block."""

    def __init__(self, planner: BehaviorPlanner, value: float):
        self.planner, self.value = planner, value

    def __enter__(self):
        self.original = self.planner.rng.random
        self.planner.rng.random = lambda: self.value

    def __exit__(self, *exc):
        self.planner.rng.random = self.original


if __name__ == "__main__":
    unittest.main()
