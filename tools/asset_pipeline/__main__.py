import sys
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parents[1]
sys.path[0:1] = [str(TOOLS_DIR)]  # replace the package folder itself, which would shadow module names

from asset_pipeline.cli import main  # noqa: E402

sys.exit(main())
