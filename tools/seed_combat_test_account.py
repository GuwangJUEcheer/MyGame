"""Create a level-45 account for hand-testing 连斩 and bosses: strong attributes, full 写轮眼, a 900-slot bag holding level 100-180 gear
scattered across it. Run with the server STOPPED (it edits the saves directly), after backing up save/.

    runtime\\python\\python.exe tools\\seed_combat_test_account.py
"""
from __future__ import annotations

import fake_flash_server as server
import gm_admin

USERNAME, PASSWORD, CHARACTER_NAME, JOB = "tester45", "test45pass", "测试45", 300
LEVEL = 45
ATTRIBUTE_POINTS = 3_000
BAG_SLOTS = 900
GEAR_LEVELS = (100, 112, 120, 130, 140, 150, 160, 180)
GEAR_PER_LEVEL = 3
SLOT_STRIDE = 31                      # gear lands every 31st slot, so it is spread over the whole bag


def gear_of_level(level: int) -> list[int]:
    catalog = server.GAME_DATA_CATALOG
    found = []
    for key in catalog.raw_item_sections["ZhuangBei"]:
        definition = catalog.get_item_definition(int(key))
        if definition and catalog.get_equipment_definition(int(key)) and definition.required_level == level:
            found.append(definition.item_id)
    return sorted(found)[:GEAR_PER_LEVEL]


def create_account_and_character() -> int:
    service = server.ACCOUNT_SERVICE
    account = service.register(USERNAME, PASSWORD)
    stored = service.account_by_id(int(account["id"]))
    return int(service.create_character(stored, CHARACTER_NAME, job=JOB)["id"])


def spread_inventory(character_id: int) -> None:
    summary = gm_admin._character_summary(character_id)
    store = server.DEFAULT_HUB.character_store(server.ACCOUNT_SERVICE.character_path(summary))
    with store.lock:
        items = [store.state.inventory[slot] for slot in sorted(store.state.inventory)]
        store.state.bag_capacity = BAG_SLOTS
        store.state.inventory = {}
        for index, item in enumerate(items):
            item.slot = 1 + index * SLOT_STRIDE
            store.state.inventory[item.slot] = item
        store.save()


def main() -> None:
    character_id = create_account_and_character()
    run = lambda action, **payload: gm_admin.run_action(action, {"characterId": character_id, **payload})  # noqa: E731
    run("level", operation="set", amount=LEVEL)
    run("set-player-attributes", mode="uniform", uniformValue=ATTRIBUTE_POINTS, remainingValue=0)
    run("cultivation-max-xielunyan")
    for level in GEAR_LEVELS:
        for item_id in gear_of_level(level):
            run("item", itemId=item_id, quantity=1)
    spread_inventory(character_id)
    print("account", USERNAME, "password", PASSWORD, "character", CHARACTER_NAME, character_id)


if __name__ == "__main__":
    main()
