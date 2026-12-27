#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 ]]; then
  echo 'Usage: Scripts/setup-pstack.sh [absolute-path-to-pstack-checkout]' >&2
  exit 64
fi

stage_dir="$(mktemp -d "${TMPDIR:-/tmp}/chroma-pstack.XXXXXX")"
trap 'rm -rf -- "$stage_dir"' EXIT
if [[ $# == 1 ]]; then
  source_dir="$1"
else
  source_dir="$stage_dir/source"
  gh repo clone backnotprop/pstack "$source_dir" -- --depth 1
fi
if [[ ! -f "$source_dir/skills/poteto-mode/SKILL.md" ||
  ! -f "$source_dir/skills/setup-pstack/SKILL.md" || ! -f "$source_dir/LICENSE" ]]; then
  echo "Not a pstack checkout: $source_dir" >&2
  exit 65
fi

destination=".agents/skills"
revision="$(git -C "$source_dir" rev-parse HEAD)"
skills=("$source_dir"/skills/*)
for index in "${!skills[@]}"; do
  skill="${skills[$index]}"
  if [[ "${skill##*/}" == automate-me && -f "$skill/SKILL.md" ]]; then
    # Drop the upstream file's extra blank line at EOF for git diff --check.
    cp -R "$skill" "$stage_dir/automate-me"
    sed '${/^$/d;}' "$skill/SKILL.md" > "$stage_dir/automate-me/SKILL.md"
    skills[$index]="$stage_dir/automate-me"
  fi
done

for skill in "${skills[@]}"; do
  [[ -f "$skill/SKILL.md" ]] || continue
  target="$destination/${skill##*/}"
  if [[ -L "$target" ]] ||
    { [[ -e "$target" ]] && ! diff -qr "$skill" "$target"; }; then
    echo "Existing skill differs from pstack: $target" >&2
    exit 73
  fi
done

mkdir -p "$destination"
license="$destination/LICENSE.pstack"
if [[ -L "$license" ]] ||
  { [[ -e "$license" ]] && ! cmp -s "$source_dir/LICENSE" "$license"; }; then
  echo "Existing license differs from pstack: $license" >&2
  exit 73
fi
if [[ ! -e "$license" ]]; then
  cp "$source_dir/LICENSE" "$license"
fi
for skill in "${skills[@]}"; do
  [[ -f "$skill/SKILL.md" ]] || continue
  target="$destination/${skill##*/}"
  if [[ ! -e "$target" ]]; then
    cp -R "$skill" "$target"
  fi
done

echo "Installed pstack skills from $revision into $destination"
