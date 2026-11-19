"""Image-model briefs for eight more 四战 battlefield backgrounds (no API calls)."""
import json

from prepare_four_war_zone_art import BACKGROUND_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/more-zone-maps"

# stem -> (map id, name, scene)
MAPS = {
    "ten-tails-forest": (115140000, "十尾之森",
        "A withered forest of the Fourth War: gnarled leafless pale trees with giant pale-violet roots creeping over the ground, "
        "drifting violet spores, low cold mist, a dim indigo twilight sky with a faint moon."),
    "river-front": (115150000, "河川战线",
        "A river front of the Fourth War: a wide shallow grey-green river with a broken wooden bridge and floating debris, "
        "reedy banks, battle smoke on the far shore, a heavy overcast sky."),
    "coast-fortress": (115160000, "海岸要塞",
        "A ruined coastal fortress: crumbling stone walls and broken watchtowers on sea cliffs, crashing grey waves, "
        "storm clouds and gulls, a cold blue-grey dramatic sky."),
    "snow-field": (115170000, "雪原战地",
        "A snowfield battleground: a wide white plain with half-buried broken spears and torn frozen banners, "
        "scattered dark pines in the distance, drifting snow, a pale pink-grey winter sky."),
    "leaf-ruins": (115180000, "木叶外围",
        "The outskirts of the Hidden Leaf Village after a battle: a broken wooden village gate and torn perimeter wall in the distance, "
        "scorched grass, smoking rubble, the distant Hokage Mountain silhouette, a warm hazy afternoon sky."),
    "cloud-pass": (115190000, "云隐山道",
        "A mountain pass of the Hidden Cloud: steep jagged rock ridges and narrow stone stairs, lightning flashing in a deep purple-grey storm sky, "
        "wind-blown mist, a stark dramatic atmosphere."),
    "desert-battlefield": (115200000, "沙漠战场",
        "A desert battlefield: rolling golden dunes with the half-buried ruins of a sandstone fortress, wind-blown sand, "
        "a hot hazy orange sky, distant mesas."),
    "barren-mountains": (115210000, "岩隐荒山",
        "Barren rocky mountains of the Hidden Stone: tall sharp brown cliffs and stone pillars, cracked dry earth, "
        "dust in the air, a dull yellow-grey sky, a harsh desolate atmosphere."),
}


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []
    for stem, (map_id, name, scene) in MAPS.items():
        prompt = BACKGROUND_PROMPT.format(scene=scene)
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size="1536x1024", quality="high", output_format="png",
                         background="opaque", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, id=map_id))
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
