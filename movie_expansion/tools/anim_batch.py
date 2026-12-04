"""Paint, package and check the missing attack2 of every gap group that stands on a map (gap_groups.json), one group after the other.

    python anim_batch.py [mob id ...]       all groups below, or only the named ones

Per group: plan from the Mob's own attack1 -> key poses (5.5) -> in-betweens (Flash) -> assemble -> package and check. A refusal by the model skips the group (recorded, never reworded);
any other error or a spend limit stops the whole run. Every group's outcome is appended to anim_samples/batch_report.json (estimated cost; the real bill is not readable from here)."""
from __future__ import annotations

import json
import sys
from datetime import datetime

import anim_package
import anim_samples as samples

REPORT = samples.OUT / "batch_report.json"
GROUPS = json.loads((samples.OUT / "gap_groups.json").read_text(encoding="utf-8"))

# primary Mob id -> (how the character looks, wind-up pose, middle pose, finishing pose); all face LEFT
LOOKS = {
    "1000063": ("a huge pale purple root-and-tentacle tree monster with a glowing violet core and several thick curling root limbs",
                ("rearing up, the root tentacles drawn back and curled high above the body", "the tentacles lashing forward and down, body tilting forward", "the tentacles slammed onto the ground in front, body pressed low and forward")),
    "1000064": ("a young ninja with a forehead protector and a black sleeveless outfit with torn dark trousers and bandaged legs",
                ("crouched low, one fist pulled back at the hip, the other hand forward in guard", "lunging forward with a rising uppercut punch", "fully stretched forward, the fist raised high after the uppercut, the other arm swung back")),
    "1000065": ("a ninja in a black hooded cloak with an orange spiral mask, holding a kunai attached to a long chain",
                ("body twisted back, the chain-kunai swung far behind in the right hand", "the arm sweeping forward in a wide overhead throw", "the arm extended forward after the throw, the body leaning far forward")),
    "1000066": ("a glossy black sphere crackling with violet lightning, two small black orbs orbiting it on glowing violet rings",
                ("the sphere contracted smaller, both orbiting orbs pulled in close to it", "the sphere stretched wide and flat, the orbs flung far out to either side", "the sphere fully expanded and tilted forward, the orbs far apart, rings wide")),
    "1000067": ("a swordsman with a forehead protector, torn dark clothes and bandaged arms, holding a huge single-edged cleaver sword",
                ("the sword pulled back at the hip with the point toward the front, knees bent", "stepping hard forward, the sword beginning to thrust", "the arms fully extended, thrusting the sword straight forward, body low and long")),
    "1000068": ("a tall man with long wild black hair in a layered grey-brown robe with paper charms hanging from it",
                ("both arms spread wide to the sides, leaning slightly back", "both arms sweeping together toward the front, stepping forward", "both hands clasped and thrust forward and downward, the body bowed forward")),
    "1000078": ("a dark-skinned man with white hair, a forehead protector, a black sleeveless vest, dark trousers and bandaged legs",
                ("crouched, the right fist drawn far back, the left arm forward", "stepping forward with a wide hooking punch swung from the side", "the right arm swung fully across the body, weight far forward on the front leg")),
    "1000079": ("a large grey-blue shark with a white belly, sharp teeth and fins, riding on a swirl of water",
                ("the body curved backward and lowered, mouth closed, tail down", "leaping upward and forward, mouth wide open", "diving forward and down, mouth open snapping, body stretched")),
    "1000080": ("a giant orange crab with a barnacle-covered shell, two huge claws and eye stalks",
                ("raised high on its legs, both claws opened wide to the sides", "both claws swinging in toward each other in front of the body", "both claws snapped shut in front, the body lowered and pushed forward")),
    "1000081": ("a young martial artist with a black bowl haircut, a green tight jumpsuit, orange leg warmers and bandaged hands",
                ("crouched low, the body wound up and the arms back", "spinning with a high kick sweeping forward", "a low sweeping kick, one leg extended along the ground, the arms out for balance")),
    "1000086": ("a young man with spiky orange hair and piercings, in a long black cloak with red clouds",
                ("both arms spread wide, leaning slightly back", "the right hand thrust forward with the palm open", "both arms extended forward, a strong two-handed push, body leaning in")),
    "1000087": ("a huge grey armoured rhinoceros with a big horn and spiked armour plates",
                ("the head lowered, a front hoof scraping the ground, the body pulled back", "charging forward with the horn tilted up", "the horn thrust upward, the front legs lifted off the ground, the head raised")),
    "1000088": ("a green toad warrior in a brown robe with a cloth belt and a short knife in its hand",
                ("crouched low on its legs, the knife pulled back", "leaping up and forward, the body stretched out", "landing forward, the knife slashing down in front of it")),
    "1000089": ("a ninja with a bandaged face and head, a tan tunic, purple trousers and a purple rope belt, holding a kunai",
                ("the body twisted to one side, both hands holding the kunai low behind", "a spinning slash, the body rotating", "crouched low, sweeping the kunai in a wide low slash in front")),
    "1000090": ("a figure in a black cloak with red clouds that seems made of black crows and feathers, with glowing red eyes",
                ("both arms wide, the cloak spread out like wings", "the cloak wrapping forward around the body, leaning in", "lunging forward with clawed hands reaching out, the cloak streaming behind")),
    "1000091": ("a hunched ghostly figure in tattered dark red cloth that flows like smoke, with a pale face and long thin hands",
                ("hunched back, both arms hanging low", "the arms rising slowly forward, the body leaning in", "both arms thrust far forward grasping, the body stretched long")),
    "1000099": ("a masked figure with a wooden mask and stitches, in a black cloak with red clouds, with claw-like metal blades on the hands",
                ("the torso twisted back, both arms spread with the claw blades out", "turning fast, the arms sweeping round", "both arms thrust forward, the claws pointing ahead, leaning in")),
}


# second attempt for the groups the model refused: the look described only by what is drawn, with no setting, name or work-specific word (the poses are unchanged)
PLAIN_LOOKS = {
    "1000098": "a large fox-like beast made of glowing orange flame, with a bundle of long fanned flame tails, white glowing eyes and a flame mane",
    "1000064": "a young fighter with a dark cloth headband, a black sleeveless top, torn dark trousers and bandaged shins",
    "1000065": "a hooded figure in a tattered black cloak wearing a round orange mask with a single eye hole, holding a hooked dagger on a long chain",
    "1000068": "a tall man with long wild black hair in a layered grey-brown robe with paper tags hanging from it",
    "1000081": "a young fighter with a black bowl-cut hairstyle, a green tight jumpsuit, orange leg warmers and bandaged hands",
    "1000089": "a masked fighter with a fully bandaged face and head, a tan tunic, purple trousers and a purple rope belt, holding a short dagger",
}
LOOKS["1000098"] = (None, ("crouched back on the hind legs, head low, mouth closed, glaring, all the tails fanned out wide behind",
                           "rearing up on the hind legs, one front paw raised high with claws out, mouth open roaring, tails lifted",
                           "the front paw slammed down in front, body low and stretched forward, mouth open, tails swept forward"))


# last attempt: original, generic monsters of roughly the same build, painted from the text alone (no picture of an existing monster is sent)
ORIGINAL_POSES = {
    "1000098": ("rearing back with the head lowered, the front legs bent, ready to charge", "rearing up on the hind legs, one front hoof raised high, mouth open roaring",
                "the front hooves slammed down in front, body low and stretched forward, the head thrust forward"),
    "1000065": ("body twisted back, one vine whip swung far behind the body", "the arm sweeping forward in a wide overhead throw, the vine whip streaming behind", "the arm extended forward after the lash, the body leaning far forward"),
    "1000068": ("both arms spread wide to the sides, leaning slightly back", "both arms sweeping together toward the front, stepping forward", "both hands clasped and thrust forward and downward, the body bowed forward"),
    "1000081": ("crouched low, the body wound up and the arms pulled back", "spinning with a high kick sweeping forward", "a low sweeping kick, one leg extended along the ground, the arms out for balance"),
    "1000089": ("the body twisted to one side, the cleaver held low behind", "a spinning slash, the body rotating", "crouched low, sweeping the cleaver in a wide low slash in front"),
}
ORIGINAL_LOOKS = {
    "1000098": "a large four-legged armoured boar-like beast with slate-blue hide, two curved ivory tusks, a ridge of pale crystal spikes down its back and glowing cyan eyes",
    "1000065": "a squat moss-covered stone golem with a round grey head, glowing amber eyes, thick green moss on its shoulders and two long thorny vine whips growing from its forearms",
    "1000068": "a tall ghostly knight made of cracked white porcelain with a crown of antlers, hollow dark eyes and a long tattered violet cape",
    "1000081": "a nimble raccoon-like brawler with grey fur and a dark eye mask, a ringed bushy tail, a red sash and bare feet with wrapped ankles",
    "1000089": "a hunched cave goblin with mustard-yellow skin, big pointed ears, a patched leather apron and a rusty cleaver in one hand",
    "1000064": "a lean lizard-like warrior with teal scales and a pale cream belly, a spiked bronze shoulder guard on one side, a long thick tail, bare clawed hands and a mustard-yellow waist cloth",
}


def report(entry: dict) -> None:
    entries = json.loads(REPORT.read_text(encoding="utf-8")) if REPORT.exists() else []
    entries.append({"time": datetime.now().isoformat(timespec="seconds"), **entry})
    REPORT.write_text(json.dumps(entries, ensure_ascii=False, indent=1), encoding="utf-8")


def run(mob_id: str, reworded: bool = False, original: bool = False, assemble_only: bool = False) -> None:
    group = next(g for g in GROUPS if g["swf"] == f"Mob_{mob_id}")
    records = tuple(r["mob"] for r in group["records"])
    look, poses = LOOKS[mob_id]
    poses = ORIGINAL_POSES.get(mob_id, poses) if original else poses
    look = ORIGINAL_LOOKS[mob_id] if original else PLAIN_LOOKS[mob_id] if reworded else look
    before = samples.spent()[0]
    sample = samples.plan(mob_id, group["action"], look, poses, records)
    outcome = {"attempt": "original design, text only" if original else "reworded look, second and last try" if reworded else "first", "group": f"{mob_id}/{group['action']}", "records": records, "frames": sample.frames, "keys": len(sample.keys), "inbetweens": len(sample.inbetweens)}
    try:
        if not assemble_only:
            samples.make_keys(sample, text_only=original)
            samples.make_inbetweens(sample)
    except samples.Refused as refusal:
        report({**outcome, "status": "skipped: refused by the model", "reason": str(refusal), "estimated_usd": round(samples.spent()[0] - before, 4)})
        print(f"{mob_id}: REFUSED, skipped ({refusal})", flush=True)
        return
    samples.assemble(sample)
    findings = anim_package.check(sample, anim_package.build(sample))
    report({**outcome, "status": "done" if not findings else "package problems", "problems": findings, "estimated_usd": round(samples.spent()[0] - before, 4)})
    print(f"{mob_id}: {'ok' if not findings else findings}", flush=True)


if __name__ == "__main__":
    arguments = [a for a in sys.argv[1:] if not a.startswith("--")]
    for mob_id in arguments or LOOKS:
        run(mob_id, reworded="--reworded" in sys.argv, original="--original" in sys.argv, assemble_only="--assemble-only" in sys.argv)
