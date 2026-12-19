#!/usr/bin/env bash
# Startet den Claude Manager (GTK4/libadwaita) – by mordu
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
export GSK_RENDERER="${GSK_RENDERER:-gl}"   # unterdrückt die harmlosen Vulkan-Warnungen
exec python3 "$HERE/claude-manager.py" "$@"
