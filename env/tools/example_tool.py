"""
Example tool — demonstrates the contract every tool in this pilot must follow.

Read `env/tools/README.md` before copying this. Three things matter:

1. Typed inputs and outputs (Pydantic).
2. Structured errors, never raised exceptions.
3. Replay mode honored via env/seeds.yaml.

The tool itself is trivial (reverses a string) so the focus stays on shape.
"""

from __future__ import annotations

import hashlib
import json
import os
import pathlib
from typing import Literal

try:
    from pydantic import BaseModel, Field
except ImportError as e:  # surface a friendly hint, not a stacktrace
    raise SystemExit(
        "pydantic is required for the example tool. Install: pip install pydantic"
    ) from e


REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
FIXTURE_DIR = REPO_ROOT / "env" / "fixtures" / "tools" / "example_tool"


class ReverseInput(BaseModel):
    text: str = Field(..., max_length=10_000, description="String to reverse")


class ReverseOutput(BaseModel):
    reversed_text: str
    char_count: int


class ToolError(BaseModel):
    error: str
    detail: str
    retryable: bool


def _fixture_key(inp: ReverseInput) -> str:
    return hashlib.sha256(inp.model_dump_json().encode()).hexdigest()[:16]


def _replay_mode() -> Literal["live", "record", "replay"]:
    mode = os.environ.get("PILOT_REPLAY_MODE", "replay").lower()
    if mode not in {"live", "record", "replay"}:
        return "replay"
    return mode  # type: ignore[return-value]


def reverse(inp: ReverseInput) -> ReverseOutput | ToolError:
    """Reverse a string. Demonstrates the tool contract."""
    mode = _replay_mode()
    key = _fixture_key(inp)
    fixture_path = FIXTURE_DIR / f"{key}.json"

    if mode == "replay":
        if not fixture_path.exists():
            return ToolError(
                error="fixture_missing",
                detail=f"No fixture at {fixture_path}. Run in 'record' mode first.",
                retryable=False,
            )
        return ReverseOutput(**json.loads(fixture_path.read_text(encoding="utf-8")))

    # live or record — actually do the work
    out = ReverseOutput(reversed_text=inp.text[::-1], char_count=len(inp.text))

    if mode == "record":
        FIXTURE_DIR.mkdir(parents=True, exist_ok=True)
        fixture_path.write_text(out.model_dump_json(indent=2), encoding="utf-8")

    return out


if __name__ == "__main__":
    # Smoke test: `python env/tools/example_tool.py "hello"`
    import sys
    text = sys.argv[1] if len(sys.argv) > 1 else "hello"
    result = reverse(ReverseInput(text=text))
    print(result.model_dump_json(indent=2))
