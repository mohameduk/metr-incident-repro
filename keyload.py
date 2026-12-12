"""Read ANTHROPIC_API_KEY from the environment or a KEY=value file (KEYS_FILE), never printing it."""
import os


def anthropic_key(path=None):
    if os.environ.get("ANTHROPIC_API_KEY"):
        return os.environ["ANTHROPIC_API_KEY"]
    path = path or os.environ.get("KEYS_FILE", "keys.env")
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line.startswith("ANTHROPIC_API_KEY="):
            return line.split("=", 1)[1].strip().strip('"').strip("'")
    raise KeyError("ANTHROPIC_API_KEY not set")
