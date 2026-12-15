#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VDF="$HOME/.local/share/Steam/config/libraryfolders.vdf"

find_cs2_cfg() {
    local current_path=""
    while IFS= read -r line; do
        if [[ "$line" =~ \"path\"[[:space:]]+\"(.+)\" ]]; then
            current_path="${BASH_REMATCH[1]}"
        fi
        if [[ "$line" =~ ^[[:space:]]*\"730\"[[:space:]] ]]; then
            echo "$current_path/steamapps/common/Counter-Strike Global Offensive/game/csgo/cfg"
            return 0
        fi
    done < "$VDF"
    return 1
}

CS2_CFG="$(find_cs2_cfg)" || {
    echo "error: CS2 not found in $VDF" >&2
    exit 1
}

echo "CS2 cfg: $CS2_CFG"

for src in "$SCRIPT_DIR"/*.cfg; do
    name="$(basename "$src")"
    dst="$CS2_CFG/$name"

    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        echo "skipped   $name"
        continue
    fi

    if [[ -f "$dst" && ! -L "$dst" ]]; then
        mv "$dst" "${dst%.cfg}.cfg.bak"
        echo "backed up ${name} -> ${name%.cfg}.cfg.bak"
    fi

    ln -sf "$src" "$dst"
    echo "linked    $name"
done
