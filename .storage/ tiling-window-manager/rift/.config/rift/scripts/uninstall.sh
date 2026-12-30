#!/usr/bin/env bash
# Remove o serviço do Rift.
# Uso:
#   ./uninstall.sh                # só o serviço
#   ./uninstall.sh --purge        # serviço + binários em ~/.local/bin
#   ./uninstall.sh --purge-all    # serviço + binários + pasta do código (~/rift)
set -euo pipefail

LABEL="com.rift.wm"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"
SRC_DIR="${RIFT_SRC_DIR:-$HOME/rift}"

launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
rm -f "$PLIST"
pkill -x rift 2>/dev/null || true
echo "Serviço $LABEL removido."

case "${1:-}" in
  --purge|--purge-all)
    rm -f "$HOME/.local/bin/rift" "$HOME/.local/bin/rift-cli"
    echo "Binários removidos de ~/.local/bin."
    ;;
esac

if [[ "${1:-}" == "--purge-all" ]]; then
  rm -rf "$SRC_DIR"
  echo "Pasta $SRC_DIR removida."
fi

echo "O config (~/.config/rift) foi mantido."
