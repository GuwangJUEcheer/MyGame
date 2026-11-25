"""Paint the 超影 / 六道 icons: one image-edit call per job of prepare_top_tier_gear_art.py, the reference board attached.

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is never written to disk. Finished icons are skipped,
so an interrupted run continues where it stopped. Item ids given as arguments limit the run to those items.
"""
import base64
import json
import os
import sys
import time
import uuid
import urllib.error
import urllib.request

from prepare_top_tier_gear_art import ART

RETRY_WAIT_SECONDS = (30, 60, 120, 240)       # waits after a 429 (rate limit) before the next try
ENDPOINT = "https://api.openai.com/v1/images/edits"
FIELDS = ("prompt", "model", "size", "quality", "output_format", "background")


def multipart(fields: dict, image: bytes) -> tuple[bytes, str]:
    boundary = uuid.uuid4().hex
    parts = [f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n{value}\r\n'.encode("utf-8") for name, value in fields.items()]
    parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="image[]"; filename="reference.png"\r\n'
                 f"Content-Type: image/png\r\n\r\n".encode() + image + b"\r\n")
    parts.append(f"--{boundary}--\r\n".encode())
    return b"".join(parts), f"multipart/form-data; boundary={boundary}"


def paint(job: dict, api_key: str) -> bytes:
    with open(job["reference"], "rb") as handle:
        body, content_type = multipart({name: job[name] for name in FIELDS}, handle.read())
    request = urllib.request.Request(ENDPOINT, data=body, headers={"Authorization": f"Bearer {api_key}", "Content-Type": content_type})
    with urllib.request.urlopen(request, timeout=900) as response:
        return base64.b64decode(json.load(response)["data"][0]["b64_json"])


def paint_with_retries(job: dict, api_key: str) -> bytes:
    for wait in RETRY_WAIT_SECONDS:
        try:
            return paint(job, api_key)
        except urllib.error.HTTPError as error:
            if error.code != 429:
                raise
            print(f"Rate limited on {job['id']}, waiting {wait}s", flush=True)
            time.sleep(wait)
    return paint(job, api_key)


def main() -> None:
    api_key = os.environ["OPENAI_IMAGE_API_KEY"]
    jobs = [json.loads(line) for line in (ART / "jobs.jsonl").read_text(encoding="utf-8").splitlines()]
    only = {int(argument) for argument in sys.argv[1:]}
    for job in (job for job in jobs if not only or job["id"] in only):
        target = ART / "originals" / f"{job['id']:08d}.png"
        if target.exists():
            continue
        target.write_bytes(paint_with_retries(job, api_key))
        print("Painted", target.name, flush=True)


if __name__ == "__main__":
    main()
