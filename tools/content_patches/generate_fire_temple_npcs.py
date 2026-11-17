"""Generate the Fire Temple NPC sprite sheets that still borrow other NPCs' art.

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is
never written to disk.
"""
import base64
import json
import os
import urllib.request

import prepare_fire_temple as plan

NEW_NPC_STEMS = ('shikamaru', 'yamato', 'kakashi')
ENDPOINT = 'https://api.openai.com/v1/images/generations'


def request_image(job: dict, api_key: str) -> bytes:
    payload = {key: job[key] for key in ('prompt', 'model', 'size', 'quality', 'output_format', 'background')}
    request = urllib.request.Request(
        ENDPOINT, data=json.dumps(payload).encode('utf-8'),
        headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=600) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


def main() -> None:
    api_key = os.environ['OPENAI_IMAGE_API_KEY']
    plan.main()
    jobs = [json.loads(line) for line in (plan.ART / 'jobs.jsonl').read_text(encoding='utf-8').splitlines()]
    for job in jobs:
        stem = job['out'].removesuffix('.png')
        target = plan.ART / 'originals' / job['out']
        if stem not in NEW_NPC_STEMS or target.exists():
            continue
        target.write_bytes(request_image(job, api_key))
        print('Generated', target, flush=True)


if __name__ == '__main__':
    main()
