import json
import subprocess
import sys
from pathlib import Path

import pytest

HOOK = Path(__file__).parent.parent / "hooks" / "pre_tool_use.py"


def run_hook(cwd, tool_name, tool_input):
    payload = {"tool_name": tool_name, "tool_input": tool_input}
    return subprocess.run(
        [sys.executable, str(HOOK)],
        input=json.dumps(payload), text=True, capture_output=True, cwd=cwd,
    )


def read_log(cwd):
    return json.loads((cwd / "logs" / "pre_tool_use.json").read_text())


BLOCKED = [
    ("Bash", {"command": "rm -rf /tmp/x"}),
    ("Read", {"file_path": "/project/.env"}),
]


@pytest.mark.parametrize("tool_name,tool_input", BLOCKED)
def test_blocked_call_is_blocked_and_logged(tmp_path, tool_name, tool_input):
    result = run_hook(tmp_path, tool_name, tool_input)
    assert result.returncode == 2
    assert "BLOCKED" in result.stderr
    assert read_log(tmp_path)[-1]["tool_input"] == tool_input


def test_allowed_calls_are_appended_to_log(tmp_path):
    for command in ("ls", "pwd"):
        assert run_hook(tmp_path, "Bash", {"command": command}).returncode == 0
    assert [e["tool_input"]["command"] for e in read_log(tmp_path)] == ["ls", "pwd"]


@pytest.mark.parametrize("tool_name,tool_input", BLOCKED)
def test_still_blocks_when_logging_fails(tmp_path, tool_name, tool_input):
    (tmp_path / "logs").write_text("a file, so the log directory can't be created")
    assert run_hook(tmp_path, tool_name, tool_input).returncode == 2
