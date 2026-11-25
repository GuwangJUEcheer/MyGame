"""Paint the briefs of prepare_sage_kabuto_art.py with the image model (one call each; finished pictures are skipped).

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is never written to disk.
"""
import json
import os

from generate_fire_temple_npcs import request_image
from prepare_sage_kabuto_art import ART, main as prepare


def main() -> None:
    api_key = os.environ['OPENAI_IMAGE_API_KEY']
    prepare()
    for line in (ART / 'jobs.jsonl').read_text(encoding='utf-8').splitlines():
        job = json.loads(line)
        target = ART / 'originals' / job['out']
        if target.exists():
            continue
        target.write_bytes(request_image(job, api_key))
        print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main()
