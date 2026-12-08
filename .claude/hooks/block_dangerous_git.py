#!/usr/bin/env python3
"""PreToolUse hook: block git commands that destroy work or rewrite history.

Claude Code sends the tool call as JSON on stdin. Exit 2 blocks the call and
shows stderr to the agent; exit 0 lets it run. Each shell segment (split on
; && || |) is checked on its own, so `echo "git reset --hard"` is not blocked.
"""
import json
import re
import shlex
import sys

try:
    cmd = json.load(sys.stdin).get("tool_input", {}).get("command", "")
except Exception:
    print("block-dangerous-git: could not read the tool call; blocked to be safe.", file=sys.stderr)
    sys.exit(2)


def dangerous(args):
    # Skip git's global options: -C <dir>, -c <k=v>, --git-dir=..., etc.
    i = 0
    while i < len(args) and args[i].startswith("-"):
        i += 2 if args[i] in ("-C", "-c") else 1
    if i >= len(args):
        return False
    sub, rest = args[i], args[i + 1:]
    flags = set(rest)
    if sub == "push":
        return bool(flags & {"--force", "-f", "--force-with-lease", "--mirror", "--delete", "-d"}) \
            or any(a.startswith("--force") or (a.startswith("+") and len(a) > 1) or a.startswith(":") for a in rest)
    if sub == "reset":
        return "--hard" in flags or "--merge" in flags
    if sub == "clean":
        return any(re.fullmatch(r"-[a-zA-Z]*f[a-zA-Z]*", a) for a in rest) or "--force" in flags
    if sub == "branch":
        return "-D" in flags or ("--delete" in flags and ("--force" in flags or "-f" in flags))
    if sub in ("checkout", "restore"):
        return "." in rest or "--" in rest or "-f" in flags or "--force" in flags
    if sub == "stash":
        return bool(rest) and rest[0] in ("drop", "clear")
    if sub in ("filter-branch", "filter-repo"):
        return True
    if sub == "reflog":
        return bool(rest) and rest[0] in ("expire", "delete")
    if sub == "gc":
        return any(a.startswith("--prune") for a in rest)
    if sub == "rebase":
        return any(a in ("main", "master", "origin/main", "origin/master") for a in rest)
    return False


for segment in re.split(r"&&|\|\||[;|\n]", cmd):
    try:
        words = shlex.split(segment)
    except ValueError:
        words = segment.split()
    # Skip env assignments and wrappers like `sudo` / `command` before git.
    while words and (re.fullmatch(r"\w+=.*", words[0]) or words[0] in ("sudo", "command", "env", "time")):
        words = words[1:]
    if words and words[0].split("/")[-1] == "git" and dangerous(words[1:]):
        print(f"Bloqueado por .claude/hooks/block_dangerous_git.py: '{segment.strip()}' puede borrar trabajo "
              "o reescribir la historia. Pídelo explícitamente al usuario.", file=sys.stderr)
        sys.exit(2)
sys.exit(0)
