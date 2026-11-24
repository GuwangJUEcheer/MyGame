"""Paint the 超影 / 六道 icons: one image-edit call per job of prepare_top_tier_gear_art.py, the reference board attached.

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is never written to disk. Finished icons are skipped,
so an interrupted run continues where it stopped.
"""
import base64
import json
import os
import uuid
import urllib.request

from prepare_top_tier_gear_art import ART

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


def main() -> None:
    api_key = os.environ["OPENAI_IMAGE_API_KEY"]
    jobs = [json.loads(line) for line in (ART / "jobs.jsonl").read_text(encoding="utf-8").splitlines()]
    for job in jobs:
        target = ART / "originals" / f"{job['id']:08d}.png"
        if target.exists():
            continue
        target.write_bytes(paint(job, api_key))
        print("Painted", target.name, flush=True)


if __name__ == "__main__":
    main()
