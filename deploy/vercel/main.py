"""Vercel entrypoint for ecarbon (FastAPI on Vercel Functions, Hobby plan)."""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent
os.environ.setdefault("EC_DATA", str(ROOT / "data"))
os.environ.setdefault("ECARBON_VISION", "cache")
os.environ.setdefault("ECARBON_VISION_CACHE", str(ROOT / "data" / "_vision"))
os.environ.setdefault("ECARBON_VISION_USAGE", "/tmp/ecarbon_vision_usage.jsonl")

# The function filesystem is read-only outside /tmp; the factor store is
# built from seed_factors.json into a SQLite file on first use.
import ecarbon.carbon.store as _store  # noqa: E402

_store.DEFAULT_DB_PATH = Path("/tmp/ecarbon_factors.sqlite3")

from ecarbon.api.main import app  # noqa: E402,F401
