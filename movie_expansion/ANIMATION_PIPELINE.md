# Adding a missing monster action

The standard flow, proven on 1000062/attack2 and 1000077/attack2. No per-monster model test and no per-monster client test: only the automatic structure checks below, and their result goes in the commit message.

1. **Find the real gaps.** A gap is a skill row of a Mob whose `stance` (attack1..attack6) is not among the actions the Mob (or its `info.link` donor) has. A missing `jump` is not a gap by itself: nothing in the skill rows asks for it.
2. **Group by art.** The key is (swf of the donor's attack1 frames, missing action). One painting serves every Mob record that uses the same swf (a normal monster and its boss variant share one). Count images and cost for the groups, not for the monsters.
3. **Before paying:** estimate images and cost for the groups, check the ledger (`generation_cost.json`) against the limits given for the batch, and stop and report if it would pass one.
4. **Paint** (`movie_expansion/tools/anim_samples.py`, add a `Sample`): `sources` (the Mob's own frames as PNG, with canvas/origin/delay), `keys` (Seedream 5.5, 3 key poses at frames 0, middle, last), `inters` (Seedream 5.0 Flash, one call per in-between frame), `assemble` (key colour out, magenta cast out, feet on the originals' ground row, balance point on their average, frame table).
5. **Package** (`anim_package.py <id>`): a new swf `Mob_<id>_<action>.swf` (new classes only) and the section for the Mob record, then its own checks (classes, canvas, alpha, delay, origin, body rectangle, no clash with the live data).
6. **Dry-run** (`tools/content_patches/add_missing_mob_actions.py --copy-to DIR`): patch a local copy, read it back (every frame resolves to a class in its swf, nothing else in the Mob section changed, hash matches the manifest). `--apply` writes the live files: only with the server stopped, a backup, and the user's go-ahead.
7. **Versions.** The client takes the version of a swf from its folder (`VersionManager.getVersion`: swf/Mob), never per file, so a new swf file needs no registration; existing swfs are never edited.

Models: Seedream 5.5 `dola-seedream-5-5-261028` for key poses, Seedream 5.0 Flash `dola-seedream-5-0-flash-260915` for in-betweens; the Flash price is not published, so calls are priced like 5.5. Output the model refuses (copyright, e.g. the nine-tailed fox) is not billed; pick another group instead of rewording.
