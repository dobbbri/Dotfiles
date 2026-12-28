#!/usr/bin/env bash
# Compila o JankyBorders, cria o bordersrc (pacote Stow "borders") e liga no Rift
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/.dotfiles-mac}"
SRC="$HOME/.local/src/JankyBorders"
RC="$DOTFILES/borders/.config/borders/bordersrc"
CFG="$HOME/.config/rift/config.toml"
LINE="run_on_start = [ \"/bin/sh -c 'exec \\\"\$HOME/.local/bin/borders\\\"'\" ]"

xcode-select -p >/dev/null || { echo "Rode antes: xcode-select --install"; exit 1; }
command -v stow >/dev/null || { echo "GNU Stow não encontrado"; exit 1; }
[ -f "$CFG" ] || { echo "Não achei $CFG"; exit 1; }

# 1. compilar
[ -d "$SRC" ] || git clone --depth 1 https://github.com/FelixKratz/JankyBorders "$SRC"
make -C "$SRC"
mkdir -p "$HOME/.local/bin" "$HOME/.config"
install -m 755 "$SRC/bin/borders" "$HOME/.local/bin/borders"

# 2. configuração (não sobrescreve se já existir)
if [ ! -f "$RC" ]; then
  mkdir -p "$(dirname "$RC")"
  cat > "$RC" <<'RCEOF'
#!/bin/sh
"$HOME/.local/bin/borders" \
  style=round \
  width=5.0 \
  hidpi=on \
  active_color=0xff89b4fa \
  inactive_color=0xff45475a
RCEOF
fi
chmod +x "$RC"
stow -d "$DOTFILES" -t "$HOME" borders

# 3. Rift (cat > preserva o link do Stow)
if grep -q '\.local/bin/borders' "$CFG"; then
  echo "Rift já configurado."
elif grep -Eq '^[[:space:]]*run_on_start[[:space:]]*=[[:space:]]*\[[[:space:]]*\]' "$CFG" ||
     ! grep -Eq '^[[:space:]]*run_on_start' "$CFG"; then
  grep -q '^\[settings\]' "$CFG" || printf '\n[settings]\n' >> "$CFG"
  tmp="$(mktemp)"
  LINE="$LINE" awk '
    /^[[:space:]]*run_on_start[[:space:]]*=/ { next }
    { print }
    /^\[settings\]/ { print ENVIRON["LINE"] }
  ' "$CFG" > "$tmp"
  cat "$tmp" > "$CFG"
  rm "$tmp"
else
  echo "Você já tem comandos em run_on_start. Adicione este item à lista:"
  echo "  ${LINE#run_on_start = }"
fi

# 4. reiniciar o Rift
launchctl kickstart -k "gui/$(id -u)/com.rift.wm" ||
  echo "Reinicie o Rift manualmente."
echo "Pronto."
