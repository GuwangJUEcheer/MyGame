"""Paint the briefs of a prepare_*_art.py module with the image model (one call each; finished pictures are skipped).

Usage: python generate_briefed_art.py prepare_masked_man_art
The module must define ART (its folder) and main() (writing ART/jobs.jsonl). The API key is read from the OPENAI_IMAGE_API_KEY
environment variable and is never written to disk.
"""
import importlib
import json
import os
import sys

from generate_fire_temple_npcs import request_image


def main(module_name: str) -> None:
    brief = importlib.import_module(module_name)
    api_key = os.environ['OPENAI_IMAGE_API_KEY']
    brief.main()
    for line in (brief.ART / 'jobs.jsonl').read_text(encoding='utf-8').splitlines():
        job = json.loads(line)
        target = brief.ART / 'originals' / job['out']
        if target.exists():
            continue
        target.write_bytes(request_image(job, api_key))
        print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main(sys.argv[1])
