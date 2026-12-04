"""One guarded door to the image model: every call is priced, checked against the budget, cached by its inputs and written to generation_cost.json.

Model: Seedream 5.5 on BytePlus ModelArk (dola-seedream-5-5-261028). Price per image (BytePlus pricing page, USD): output up to 2,601,123 pixels 0.020, up to 4,624,220 pixels 0.035,
up to 8,294,400 pixels 0.079, and 0.008 for every reference image sent. Images that fail moderation are not billed (other failures are priced as if they were, to stay on the safe side).
The key is read from the environment variable ARK_API_KEY and never written anywhere. Safe to call from several threads: money promised to calls in flight counts against the budget.
"""
from __future__ import annotations

import base64
import hashlib
import json
import os
import threading
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEDGER = ROOT / "generation_cost.json"
CACHE = ROOT / "cache"
MODEL = "dola-seedream-5-5-261028"
ENDPOINT = "https://ark.ap-southeast.bytepluses.com/api/v3/images/generations"
OUTPUT_TIERS = ((2_601_123, 0.020), (4_624_220, 0.035), (8_294_400, 0.079))
REFERENCE_PRICE = 0.008
TARGET_BUDGET, WARN_BUDGET, HARD_BUDGET = 15.0, 17.0, 20.0

_LOCK = threading.Lock()
_RESERVED = [0.0]            # money promised to calls in flight, so parallel calls cannot together pass the budget


class BudgetExceeded(RuntimeError):
    pass


def output_price(width: int, height: int) -> float:
    pixels = width * height
    for limit, price in OUTPUT_TIERS:
        if pixels <= limit:
            return price
    raise ValueError(f"{width}x{height} is above the priced range")


def estimate(width: int, height: int, references: int) -> float:
    return round(output_price(width, height) + REFERENCE_PRICE * references, 4)


def load_ledger() -> dict:
    if LEDGER.exists():
        return json.loads(LEDGER.read_text(encoding="utf-8"))
    return {"model": MODEL, "budget": {"target": TARGET_BUDGET, "warn": WARN_BUDGET, "hard": HARD_BUDGET}, "total_usd": 0.0, "calls": 0, "images": 0, "failures": 0, "cache_hits": 0, "entries": []}


def save_ledger(ledger: dict) -> None:
    LEDGER.write_text(json.dumps(ledger, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def generate(name: str, prompt: str, size: tuple[int, int], references: list[Path] = (), *, force: bool = False, model: str = MODEL) -> Path:
    """Return the path of the generated PNG for this exact request, calling the model only when it has not been generated before.
    model defaults to Seedream 5.5; any other model is priced at the same table (the price of the cheaper one is not published in the repo, so this is the safe side)."""
    width, height = size
    key = hashlib.sha256(json.dumps([model, prompt, width, height, [hashlib.sha256(p.read_bytes()).hexdigest() for p in references]]).encode()).hexdigest()[:16]
    CACHE.mkdir(parents=True, exist_ok=True)
    target = CACHE / f"{name}-{key}.png"
    cost = estimate(width, height, len(references))
    with _LOCK:
        ledger = load_ledger()
        if target.exists() and not force:
            ledger["cache_hits"] += 1
            save_ledger(ledger)
            return target
        if ledger["total_usd"] + _RESERVED[0] + cost > HARD_BUDGET:
            raise BudgetExceeded(f"{ledger['total_usd']:.3f} spent, {_RESERVED[0]:.3f} in flight, this call {cost:.3f}, hard budget {HARD_BUDGET}")
        if ledger["total_usd"] + _RESERVED[0] + cost > WARN_BUDGET:
            print(f"WARNING: spend would pass {WARN_BUDGET} USD", flush=True)
        _RESERVED[0] += cost
    started, status, error = time.time(), "ok", ""
    try:
        api_key = os.environ.get("ARK_API_KEY", "")
        if not api_key:
            raise RuntimeError("ARK_API_KEY is not set in this environment")
        body = {"model": model, "prompt": prompt, "size": f"{width}x{height}", "response_format": "b64_json", "watermark": False}
        if references:
            body["image"] = ["data:image/png;base64," + base64.b64encode(p.read_bytes()).decode() for p in references]
        request = urllib.request.Request(ENDPOINT, json.dumps(body).encode(), {"Content-Type": "application/json", "Authorization": f"Bearer {api_key}"})
        with urllib.request.urlopen(request, timeout=300) as response:
            payload = json.loads(response.read())
        target.write_bytes(base64.b64decode(payload["data"][0]["b64_json"]))
    except urllib.error.HTTPError as exc:
        status, error = "failed", f"HTTP {exc.code}: {exc.read().decode('utf-8', 'replace')[:300]}"
    except Exception as exc:  # network, JSON or payload problems: counted as a failure, not retried here
        status, error = "failed", f"{type(exc).__name__}: {exc}"[:300]
    charged = cost if status == "ok" else 0.0          # a refused or errored request is not billed by the provider as far as the price page says
    with _LOCK:
        _RESERVED[0] -= cost
        ledger = load_ledger()
        ledger["calls"] += 1
        ledger["images"] += 1 if status == "ok" else 0
        ledger["failures"] += 0 if status == "ok" else 1
        ledger["total_usd"] = round(ledger["total_usd"] + charged, 4)
        ledger["entries"].append({"name": name, "model": model, "size": f"{width}x{height}", "references": len(references), "estimated_usd": cost, "charged_usd": charged,
                                  "status": status, "error": error, "seconds": round(time.time() - started, 1), "path": str(target.relative_to(ROOT)) if status == "ok" else ""})
        save_ledger(ledger)
    if status != "ok":
        raise RuntimeError(error)
    return target
