#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Refuse commits whose messages credit an AI coding assistant, before they are pushed.

Usage: python3 -I tools/check-commits.py [RANGE | --all]

RANGE defaults to origin/main..HEAD (the commits a push would publish); --all checks the whole history.
A commit fails when its trailer block (the message's last paragraph, as git interpret-trailers parses it) has
  - Co-Authored-By naming Claude, Copilot, Codex, ChatGPT, OpenAI, Gemini, Cursor or Aider,
  - a Claude-Session trailer,
or when its message anywhere links an assistant session (claude.ai/code) or says "Generated with [Claude Code]".
Exit status: 0 clean, 1 a commit fails, 2 usage or git error. The check needs only this repository.
"""
import re
import subprocess
import sys

ASSISTANT = re.compile(r"(^|[^a-z0-9])(claude|copilot|codex|chatgpt|openai|gemini|cursor|aider)([^a-z0-9]|$)", re.I)
ANYWHERE = re.compile(r"claude\.ai/code|generated with \[claude code\]", re.I)


def git(*args, stdin=None):
    r = subprocess.run(["git", *args], input=stdin, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"check-commits: git {' '.join(args)}: {r.stderr.strip()}")
    return r.stdout


def problems(msg):
    out = []
    for line in git("interpret-trailers", "--parse", stdin=msg).splitlines():
        key, _, value = line.partition(":")
        key = key.strip().lower()
        if key == "co-authored-by" and ASSISTANT.search(value):
            out.append(line.strip())
        elif key == "claude-session":
            out.append(line.strip())
    for line in msg.splitlines():
        if ANYWHERE.search(line) and line.strip() not in out:
            out.append(line.strip())
    return out


def main(argv):
    if len(argv) > 1 or (argv and argv[0].startswith("-") and argv[0] != "--all"):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    rev = ["HEAD"] if argv == ["--all"] else [argv[0] if argv else "origin/main..HEAD"]
    commits = git("rev-list", *rev).split()
    bad = 0
    for c in commits:
        msg = git("log", "-1", "--format=%B", c)
        for p in problems(msg):
            subject = msg.splitlines()[0] if msg else ""
            print(f"FAIL {c[:12]} ({subject}): {p}")
            bad += 1
    if bad:
        print(f"FAIL check-commits: {bad} assistant credits in {len(commits)} commits of {rev[0]}; reword them before pushing")
        return 1
    print(f"ok check-commits: no assistant credits in {len(commits)} commits of {rev[0]}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
