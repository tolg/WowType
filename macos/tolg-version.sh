#!/usr/bin/env bash
# 官方基线由 Cargo 决定，只维护个人修订号。正式版的构建序号排在同修订的开发版之后。
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(sed -n 's/^version = "\(.*\)"/\1/p' core/Cargo.toml | head -1)
revision=$(cat macos/tolg-version)
[[ $base =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || exit 1
[[ $revision =~ ^([1-9][0-9]?)(\.dev\.([1-9][0-9]?))?$ ]] || exit 1
rev=${BASH_REMATCH[1]}
dev=${BASH_REMATCH[3]:-99}
if [[ $revision == *.dev.* && $dev == 99 ]]; then exit 1; fi
IFS=. read -r major minor patch <<< "$base"
(( minor < 100 && patch < 100 ))
case "${1:-}" in
  --build) echo "$((major * 10000 + minor * 100 + patch)).$rev.$dev" ;;
  --base) echo "$base" ;;
  "") echo "$base-tolg.$revision" ;;
  *) exit 1 ;;
esac
