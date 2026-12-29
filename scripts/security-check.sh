#!/usr/bin/env bash
# From the repository root, check the Git index (including staged changes).
set -euo pipefail
test "$(git rev-parse --show-prefix)" = ""
command -v gitleaks >/dev/null
command -v actionlint >/dev/null
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/source" "$work/control"
git checkout-index --all --prefix="$work/source/"
# The controls and indexed source must use identical rules. Keep both the
# configuration and the ignore file outside the repository being scanned.
printf '[extend]\nuseDefault = true\n' > "$work/rules.toml"
: > "$work/.gitleaksignore"
# Gitleaks skips some dependency lockfile names. Also scan their bytes
# under neutral names outside the tree, without following tracked symlinks.
scan() {
  local copies
  copies=$(mktemp -d "$work/locks.XXXXXXXX") || return 1
  python3 -I - "$1" "$copies" <<'PY' || return 1
import os
import shutil
import sys
import tempfile
from pathlib import Path

names = {"package-lock.json", "npm-shrinkwrap.json", "pnpm-lock.yaml",
         "yarn.lock", "bun.lock", "deno.lock"}
def fail(error):
    raise error

for folder, _, files in os.walk(sys.argv[1], followlinks=False, onerror=fail):
    for name in files:
        source = Path(folder, name)
        if name in names and not source.is_symlink() and source.is_file():
            with tempfile.NamedTemporaryFile(dir=sys.argv[2], suffix=".txt", delete=False) as out:
                with source.open("rb") as stream:
                    shutil.copyfileobj(stream, out)
PY
  detect "$1" || return $?
  detect "$copies"
}
detect() {
  gitleaks dir --config "$work/rules.toml" --gitleaks-ignore-path "$work/.gitleaksignore" \
    --redact=100 --no-banner --exit-code 23 --ignore-gitleaks-allow "$1" >/dev/null 2>&1
}

# Prove the detector is active without writing an actual credential or printing matches.
# A malformed project config must have no effect on either control.
printf 'invalid toml [\n' > "$work/control/.gitleaks.toml"
printf 'synthetic fixture\n' > "$work/control/example.txt"
scan "$work/control" || { echo 'Clean control failed.' >&2; exit 1; }
python3 -I -c 'import hashlib; print("ghp" + "_" + hashlib.sha256(b"synthetic-control").hexdigest()[:36])' > "$work/control/package-lock.json"
result=0
scan "$work/control" || result=$?
if [[ $result != 23 ]]; then
  echo 'Secret detector failed its lockfile control.' >&2
  exit 1
fi

result=0
scan "$work/source" || result=$?
case "$result" in
  0) echo 'Secret scan passed for the indexed snapshot.' ;;
  23) echo 'Potential secret. Review privately with redaction enabled.' >&2; exit 1 ;;
  *) echo 'Secret scan failed to complete.' >&2; exit 1 ;;
esac
shopt -s nullglob
files=("$work/source"/.github/workflows/*.yml "$work/source"/.github/workflows/*.yaml)
if (( ${#files[@]} == 0 )); then
  echo 'No workflows found.' >&2
  exit 1
fi
# Suppress source excerpts in shared logs. Report only the failing positions.
actionlint -shellcheck= -pyflakes= -format '{{range .}}{{.Filepath}}:{{.Line}}:{{.Column}} [{{.Kind}}]{{"\\n"}}{{end}}' "${files[@]}"
echo 'Workflow analysis passed.'
