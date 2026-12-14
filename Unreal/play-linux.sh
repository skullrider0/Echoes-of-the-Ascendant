#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")" && pwd)/Vale.uproject"
root="${UE_ROOT:-${1:-}}"
if [[ ! -f "$root/Engine/Build/BatchFiles/Linux/Build.sh" || ! -x "$root/Engine/Binaries/Linux/UnrealEditor" ]]; then
    echo 'Provide the Unreal 5.6 installation folder containing Engine, e.g. bash play-linux.sh "$HOME/UE_5.6"' >&2
    exit 2
fi
bash "$root/Engine/Build/BatchFiles/Linux/Build.sh" ValeEditor Linux Development "-Project=$project" -WaitMutex
exec "$root/Engine/Binaries/Linux/UnrealEditor" "$project" '/Engine/Maps/Entry?game=/Script/Vale.VesperMode' -game -windowed -ResX=1280 -ResY=720 -log
