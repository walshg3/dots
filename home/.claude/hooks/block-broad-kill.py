#!/opt/homebrew/bin/python3 -I
"""Claude Code PreToolUse hook: block broad process kills in Bash commands.

Blocks `pkill`, `killall`, and `pgrep ... | xargs kill`. Allows `kill <pid>`.
Background: on 2026-09-25 a malformed `pkill -f` killed the whole macOS login
session (BSD getopt treated the trailing options as extra patterns).

Exit 2 blocks the tool call and shows stderr to Claude so it can retry safely.
"""
import json
import re
import sys

# A command word: start of string or after a shell separator, then any mix of
# wrapper commands (sudo, env, ...), their flags, and VAR=value assignments.
START = (
    r"(?:^|[;&|(`]|\$\(|\n)\s*"
    r"(?:(?:sudo|command|exec|env|nohup|time)\s+|-\S+\s+(?:[\w.@-]+\s+)?|[A-Za-z_][A-Za-z0-9_]*=\S*\s+)*"
)
PATTERNS = [
    (re.compile(START + r"(?:/usr/bin/|/bin/)?pkill\b"), "pkill"),
    (re.compile(START + r"(?:/usr/bin/|/bin/)?killall\b"), "killall"),
    (re.compile(r"\bpgrep\b[^\n;]*\|\s*(?:sudo\s+)?xargs\b[^\n;]*\bkill\b"), "pgrep | xargs kill"),
]

MESSAGE = (
    "Blocked by ~/.claude/hooks/block-broad-kill.py: `{what}` can match far more "
    "processes than intended on macOS (a broad pkill once killed Greg's whole login "
    "session). Find the process with `pgrep -lx <exact-name>` (or `ps`), read the "
    "list, then `kill <pid>`. For a stuck background task, stop it by its task ID."
)


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return 0  # Not our input shape; don't block.
    if data.get("tool_name") != "Bash":
        return 0
    command = (data.get("tool_input") or {}).get("command") or ""
    for pattern, what in PATTERNS:
        if pattern.search(command):
            print(MESSAGE.format(what=what), file=sys.stderr)
            return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
