#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required." >&2
  exit 1
fi

PYTHON_BIN="${PYTHON_BIN:-python3}"
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  if command -v python >/dev/null 2>&1; then
    PYTHON_BIN="python"
  else
    echo "ERROR: python3 or python is required." >&2
    exit 1
  fi
fi

"$PYTHON_BIN" - <<'PY'
import pathlib
import re
import subprocess
import sys


ROOT = pathlib.Path.cwd()

STRONG_PATTERNS = (
    ("aws_access_key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("github_token", re.compile(r"gh[pousr]_[A-Za-z0-9]{20,}")),
    ("slack_token", re.compile(r"xox[baprs]-[A-Za-z0-9-]{10,}")),
    ("private_key", re.compile(r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY-----")),
    ("jwt", re.compile(r"eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9._-]{10,}\.[A-Za-z0-9._-]{10,}")),
)

GENERIC_ASSIGNMENT = re.compile(
    r"""(?ix)
    (?:
        api[_-]?key |
        search[_-]?api[_-]?key |
        admin[_-]?api[_-]?key |
        client[_-]?secret |
        access[_-]?key |
        password |
        passwd |
        secret |
        token
    )
    \s*[:=]\s*
    (?P<quote>["'])
    (?P<value>[^"'\n]+)
    (?P=quote)
    """
)

HISTORY_GREP_PATTERN = (
    r"AKIA[0-9A-Z]{16}"
    r"|gh[pousr]_[A-Za-z0-9]{20,}"
    r"|xox[baprs]-[A-Za-z0-9-]{10,}"
    r"|-----BEGIN (RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY-----"
    r"|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9._-]{10,}\.[A-Za-z0-9._-]{10,}"
    r"|(api[_-]?key|search[_-]?api[_-]?key|admin[_-]?api[_-]?key|client[_-]?secret|access[_-]?key|password|passwd|secret|token)[[:space:]]*[:=][[:space:]]*[\"'][^\"']+[\"']"
)


def run(*args: str) -> str:
    return subprocess.check_output(args, cwd=ROOT, text=True, stderr=subprocess.DEVNULL)


def is_placeholder(value: str) -> bool:
    normalized = value.strip()
    if not normalized:
        return True
    if normalized.startswith("$") or normalized.startswith("${"):
        return True
    if normalized in {"...", "***"}:
        return True
    if re.match(r"^(YOUR|CHANGE|REPLACE|EXAMPLE|SAMPLE|TEST|DEMO|PLACEHOLDER)(?:[_-]|$)", normalized, re.IGNORECASE):
        return True
    if re.match(r"^<[^>]+>$", normalized):
        return True
    return False


def classify_line(line: str) -> list[str]:
    matches: list[str] = []
    for label, pattern in STRONG_PATTERNS:
        if pattern.search(line):
            matches.append(label)
    generic_match = GENERIC_ASSIGNMENT.search(line)
    if generic_match and not is_placeholder(generic_match.group("value")):
        matches.append("generic_assignment")
    return matches


def iter_worktree_findings() -> list[str]:
    findings: list[str] = []
    files = run("git", "ls-files", "-z").split("\0")
    for rel_path in files:
        if not rel_path:
            continue
        file_path = ROOT / rel_path
        try:
            content = file_path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        for line_no, line in enumerate(content.splitlines(), start=1):
            labels = classify_line(line)
            if labels:
                findings.append(f"WORKTREE:{rel_path}:{line_no}:{','.join(labels)}:{line.strip()}")
    return findings


def iter_history_findings() -> list[str]:
    findings: list[str] = []
    for rev in run("git", "rev-list", "--all").splitlines():
        try:
            grep_output = run("git", "grep", "-nI", "-E", HISTORY_GREP_PATTERN, rev)
        except subprocess.CalledProcessError:
            continue
        for raw_line in grep_output.splitlines():
            parts = raw_line.split(":", 3)
            if len(parts) != 4:
                continue
            rev_name, path, line_no, content = parts
            labels = classify_line(content)
            if labels:
                findings.append(f"HISTORY:{rev_name}:{path}:{line_no}:{','.join(labels)}:{content.strip()}")
    return findings


def main() -> int:
    findings = iter_worktree_findings()
    findings.extend(iter_history_findings())
    findings = list(dict.fromkeys(findings))

    if findings:
        print("FAIL: credential-like values detected.")
        for item in findings[:50]:
            print(item)
        remaining = len(findings) - 50
        if remaining > 0:
            print(f"... and {remaining} more findings")
        return 1

    print("OK: no hardcoded credential-like values found in tracked files or reachable git history.")
    print("INFO: placeholder examples (for example YOUR_* values) and environment-variable references were ignored.")
    return 0


sys.exit(main())
PY
