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
scan() {
  gitleaks dir --redact=100 --no-banner --exit-code 23 --ignore-gitleaks-allow "$1" >/dev/null 2>&1
}

# Prove the detector is active without writing an actual credential or printing matches.
printf 'synthetic fixture\n' > "$work/control/example.txt"
scan "$work/control" || { echo 'Clean control failed.' >&2; exit 1; }
python3 -I -c 'import hashlib; print("ghp" + "_" + hashlib.sha256(b"synthetic-control").hexdigest()[:36])' > "$work/control/example.txt"
result=0
scan "$work/control" || result=$?
if [[ $result != 23 ]]; then
  echo 'Secret detector failed its synthetic control.' >&2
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
