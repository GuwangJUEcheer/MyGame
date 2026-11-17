#!/usr/bin/env python3
"""Build the offline ``testfull`` character into a safe complete test account."""

from __future__ import annotations

import shutil
import time
from pathlib import Path

import fake_flash_server as server
import gm_admin as gm


CHARACTER_ID = 1002
PROJECT_ROOT = Path(__file__).resolve().parent.parent


def run(action: str, **payload: object) -> dict[str, object]:
    result = gm.run_action(action, {"characterId": CHARACTER_ID, **payload})
    print(f"[ok] {action}: {result}")
    return result


def backup_save() -> Path:
    timestamp = time.strftime("%Y%m%d-%H%M%S")
    destination = (
        PROJECT_ROOT
        / "save"
        / "multiplayer"
        / f"backup-testfull-fullcollect-{timestamp}"
    )
    destination.mkdir(parents=True, exist_ok=False)
    shutil.copy2(server.ACCOUNT_SERVICE.path, destination / "accounts.json")
    summary = gm._character_summary(CHARACTER_ID)
    character_path = server.ACCOUNT_SERVICE.character_path(summary)
    shutil.copy2(character_path, destination / character_path.name)
    return destination


def create_max_pets_and_spirits() -> None:
    store, _summary, _session = gm._store(CHARACTER_ID)
    catalog = server.GAME_DATA_CATALOG
    with store.lock:
        state = store.state
        state.bag_capacity = server.MAX_BAG_CAPACITY
        state.storage_capacity = server.MAX_STORAGE_CAPACITY
        state.pet_capacity = server.MAX_PET_CAPACITY

        # Seven legitimate terminal companions: the three normal 10th-stage
        # lines and all four authored tailed beasts.  Intermediate evolutions
        # are deliberately omitted so the pet list remains valid and usable.
        terminal_pet_ids = (110, 210, 310, 401, 402, 403, 404)
        pets: dict[int, server.PetState] = {}
        for index, pet_id in enumerate(terminal_pet_ids, start=1):
            maximum = max(1, catalog.get_pet_maximum_potential(pet_id, 4))
            skills = {
                skill_id: server.SkillState(skill_id=skill_id, level=120)
                for skill_id in catalog.get_pet_default_skills(pet_id)
                if skill_id > 0
            }
            unique_id = 910_000 + index
            pets[unique_id] = server.PetState(
                unique_id=unique_id,
                item_id=pet_id,
                name=catalog.get_pet_name(pet_id) or f"通灵兽{pet_id}",
                level=120,
                experience=0,
                position=int(
                    server.PetPosition.ATTACHED
                    if pet_id == 404
                    else server.PetPosition.BAG
                ),
                fullness=100,
                aptitude=4,
                savvy=100,
                blessing=1000,
                can_trade=False,
                potential_real_atk=maximum,
                potential_real_def=maximum,
                potential_real_dex=maximum,
                potential_real_str=maximum,
                potential_total_atk=maximum,
                potential_total_def=maximum,
                potential_total_dex=maximum,
                potential_total_str=maximum,
                skills=skills,
            )
        state.pets = pets

        # Put the authored highest pet gear directly on the active Nine-Tails.
        active_pet = pets[910_007]
        next_unique = max(
            (int(item.unique_id) for item in state.inventory.values()), default=2230001000
        ) + 1
        for item_definition, equipment in gm._highest_pet_equipment_set(server):
            item = server.InventoryItem(
                item_id=int(item_definition.item_id),
                slot=int(equipment.position),
                quantity=1,
                unique_id=next_unique,
                can_trade=False,
            )
            next_unique += 1
            item.base_attr_type = int(equipment.base_attr_type)
            item.base_attr_value = int(equipment.base_attr_value)
            item.max_endure = int(equipment.max_endure)
            item.endure = int(equipment.max_endure)
            gm._apply_purple_equipment_profile(server, item, equipment)
            active_pet.equipment[int(equipment.position)] = item

        # Keep one of every upgradeable Will, equip the eight highest-quality
        # unique Wills, and place the rest in the expanded Will bag.
        candidates: list[tuple[int, int, int]] = []
        for item_id, definition in catalog.spirit_items().items():
            spec = definition.get("spec") if isinstance(definition, dict) else None
            color_name = str(spec.get("color") or "") if isinstance(spec, dict) else ""
            color_id = int(server.FakeFlashSession.SPIRIT_COLOR_IDS.get(color_name, 0))
            experience = int(catalog.spirit_level_threshold(int(item_id), 20))
            if color_id <= 1 or color_name == "yellow" or experience <= 0:
                continue
            candidates.append((color_id, int(item_id), experience))
        candidates.sort(key=lambda row: (-row[0], -row[1]))
        spirit_items: list[server.SpiritState] = []
        for index, (color_id, item_id, experience) in enumerate(candidates):
            slot = -(index + 1) if index < 8 else index - 7
            spirit_items.append(
                server.SpiritState(
                    item_id=item_id,
                    color=color_id,
                    slot=slot,
                    experience=experience,
                    level=20,
                )
            )
        state.progression.spirit_items = spirit_items
        state.progression.spirit_pack_limit = server.FakeFlashSession.SPIRIT_PACK_MAX
        state.progression.spirit_npc_status = [2, 2, 2, 2, 2]
        state.progression.spirit_special_count = server.FakeFlashSession.SPIRIT_SPECIAL_LIMIT

        map_ids = getattr(catalog, "map_ids", ())
        state.progression.visited_maps = sorted({int(value) for value in map_ids})
        state.progression.total_monster_kills = max(
            int(state.progression.total_monster_kills), 1_000_000
        )
        state.progression.boss_weekly_kills = max(
            int(state.progression.boss_weekly_kills), 10_000
        )
        state.progression.lianzhan_best = max(
            int(state.progression.lianzhan_best), 100_000
        )
        state.progression.wu_gong_progress = max(
            int(state.progression.wu_gong_progress), 100_000
        )
        store.save()


def ensure_best_character_set() -> None:
    store, _summary, _session = gm._store(CHARACTER_ID)
    selected = gm._highest_purple_job_set(server, int(store.state.character.job))
    if len(selected) != 12:
        raise RuntimeError(f"最高职业套装不完整：{len(selected)}/12")
    with store.lock:
        next_unique = max(
            (int(item.unique_id) for item in store.state.inventory.values()),
            default=2230002000,
        ) + 1
        for item_definition, equipment in selected:
            slot = int(equipment.position)
            item = server.InventoryItem(
                item_id=int(item_definition.item_id),
                slot=slot,
                quantity=1,
                unique_id=next_unique,
                can_trade=False,
            )
            next_unique += 1
            item.base_attr_type = int(equipment.base_attr_type)
            item.base_attr_value = int(equipment.base_attr_value)
            item.max_endure = int(equipment.max_endure)
            item.endure = int(equipment.max_endure)
            gm._apply_purple_equipment_profile(server, item, equipment)
            store.state.inventory[slot] = item
        store.save()


def complete_rewards_titles_and_rankings() -> None:
    """Finish reward flags only after putting the corresponding items in the bag."""
    store, _summary, session = gm._store(CHARACTER_ID)

    def add_reward(item_id: int, quantity: int) -> None:
        remaining = max(0, int(quantity))
        stack_limit = max(1, int(server._item_stack_limit(int(item_id))))
        while remaining:
            chunk = min(remaining, stack_limit)
            gm._add_offline_item(server, store, int(item_id), chunk)
            remaining -= chunk

    with store.lock:
        progression = store.state.progression
        rewarded = set(progression.rewarded_achievements)
        title_candidates: list[tuple[int, str]] = []
        for tab_id in server.GAME_DATA_CATALOG.achievement_tab_ids:
            for definition in server.GAME_DATA_CATALOG.achievement_definitions(tab_id):
                key = f"{definition.tab_id}:{definition.index}"
                if definition.title:
                    title_candidates.append((int(definition.point), str(definition.title)))
                if key not in rewarded:
                    for item_id, quantity in definition.rewards:
                        add_reward(int(item_id), int(quantity))
                    rewarded.add(key)
        progression.rewarded_achievements = sorted(rewarded)
        if title_candidates:
            progression.active_achievement_title = max(title_candidates)[1]

        claimed_charm = set(store.state.charm_claimed_reward_ids)
        for reward_id, _need_charm, items in server.NYA208_CHARM_REWARDS:
            if int(reward_id) in claimed_charm:
                continue
            for item_id, quantity, _bind in items:
                add_reward(int(item_id), int(quantity))
            claimed_charm.add(int(reward_id))
        store.state.charm_claimed_reward_ids = sorted(claimed_charm)
        if server.NYA208_CHARM_COLORS:
            highest_color_id = int(server.NYA208_CHARM_COLORS[-1][0])
            store.state.charm_name_color_reward_id = highest_color_id
            store.state.charm_text_color_reward_id = highest_color_id

        progression.flower_sent = max(int(progression.flower_sent), 1_000_000)
        progression.local_pk_points = max(int(progression.local_pk_points), 1_000_000)
        progression.fb_use_time_short = 1
        store.state = gm._normalize_and_validate_character_state(
            server, store, session
        )
        store.save()

    for rank_type in gm.MANUAL_RANK_TYPES:
        gm.GM_STATE.set_rankings(rank_type, [CHARACTER_ID])


def main() -> None:
    backup = backup_save()
    print(f"[backup] {backup}")

    run("level", operation="set", amount=120)
    run("set-player-attributes", mode="max_all")
    for currency in gm.CURRENCY_FIELDS:
        limit = gm._currency_limit(server, currency)
        run("currency", currency=currency, operation="set", amount=limit)

    create_max_pets_and_spirits()
    ensure_best_character_set()

    run("all-skills", level=120)
    run("max-skill-levels")
    run("cultivation-max-all")
    run("complete-quests-achievements")
    run("complete-card-collection")
    run("complete-collection-album")
    run("complete-pve")
    run("repair-equipment-lines")

    # Store a real instance of every authored permanent role/pet transform card.
    run("complete-collection-album")
    result = gm._run_character_action_transaction(
        "collect-all-transform-cards",
        gm.collect_all_transform_cards,
        {"characterId": CHARACTER_ID},
    )
    print(f"[ok] collect-all-transform-cards: {result}")

    for equipment_kind in ("character", "pet"):
        payload = {"equipmentKind": equipment_kind, "scope": "equipped"}
        run("evolve-legendary-equipment", **payload)
        run("max-strength-equipment", **payload)
        run("max-born-equipment", **payload)
        gm._run_character_action_transaction(
            "customize-additional-attributes",
            gm.customize_additional_attributes,
            {
                "characterId": CHARACTER_ID,
                **payload,
                "attributeTypes": [1, 2, 4, 5, 6, 7],
            },
        )
        run("max-myth-forge-equipment", **payload, mythSkillId=101)
        run("set-myth-wuxing", **payload, wuxingType=1, wuxingLevel=3)
        run("set-equipment-special-attributes", **payload, mode="max_all")
        for gem in gm.max_gem_rows():
            try:
                run("max-inlay-equipment", **payload, gemItemId=int(gem["itemId"]))
            except ValueError as exc:
                print(f"[skip] {equipment_kind} gem {gem['itemId']}: {exc}")

    # Attack is the strongest general legendary core line; use the maximum
    # authored value and the strongest offensive secret engraving.
    gm._run_character_action_transaction(
        "customize-tale-attribute",
        gm.customize_tale_attribute,
        {
            "characterId": CHARACTER_ID,
            "scope": "equipped",
            "position": 0,
            "attributeType": 4,
        },
    )
    gm._run_character_action_transaction(
        "max-carve-equipment",
        gm.apply_max_carve,
        {"characterId": CHARACTER_ID, "carveId": 1, "scope": "equipped"},
    )

    complete_rewards_titles_and_rankings()

    store, summary, session = gm._store(CHARACTER_ID)
    with store.lock:
        store.state = gm._normalize_and_validate_character_state(
            server, store, session
        )
        store.save()
    server.ACCOUNT_SERVICE.update_character_summary(
        CHARACTER_ID,
        level=int(store.state.character.level),
        mapId=int(store.state.character.map_id),
        line=1,
    )
    print(
        "[done] character=1002 "
        f"skills={len(store.state.skills)} pets={len(store.state.pets)} "
        f"cards={len(store.state.transform_card_collection)} "
        f"spirits={len(store.state.progression.spirit_items)} "
        f"inventory={len(store.state.inventory)} backup={backup.name}"
    )


if __name__ == "__main__":
    main()
