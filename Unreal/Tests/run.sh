#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for suite in mesh duel; do
    "${CXX:-g++}" -std=c++17 -O2 -Wall -Wextra -Werror "$suite.cpp" -o "$tmp/$suite"
done
"$tmp/mesh" > "${1:-/dev/null}"
"$tmp/duel"
echo "PASS Nightwing mesh and combat simulation"
