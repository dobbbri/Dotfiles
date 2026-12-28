#!/usr/bin/env bash
# Instala o JankyBorders: clona/atualiza, compila, copia para ~/.local/bin,
# configura o bordersrc via GNU Stow em ~/Dotfiles e integra ao Rift.
set -euo pipefail

REPO_URL="https://github.com"
DOTFILES="${DOTFILES:-$HOME/Dotfiles}"
SRC="$HOME/.local/src/JankyBorders"
BIN_DIR="$HOME/.local/bin"
RC="$DOTFILES/borders/.config/borders/bordersrc"
CFG="$HOME/.config/rift/config.toml"
LINE="run_on_start = [ \"/bin/sh -c 'exec \\\"\$HOME/.local/bin/borders\\\"'\" ]"

say() { printf '\n==> %s\n' "$*"; }

# 1) Clonar ou atualizar o código-fonte
say "Obtendo código-fonte em $SRC"
mkdir -p "$(dirname "$SRC")"
if [[ -d "$SRC/.git" ]]; then
  git -C "$SRC" pull --ff-only
else
  git clone "$REPO_URL" "$SRC"
fi

# 2) Compilar e instalar o binário
say "Compilando JankyBorders"
(cd "$SRC" && make clean && make)

say "Instalando binário em $BIN_DIR/borders"
mkdir -p "$BIN_DIR"
cp "$SRC/bin/borders" "$BIN_DIR/borders"
chmod +x "$BIN_DIR/borders"

# 3) Criar configuração padrão nos Dotfiles (se ainda não existir) e aplicar Stow
if [[ ! -f "$RC" ]]; then
  say "Criando configuração padrão em $RC"
  mkdir -p "$(dirname "$RC")"
  cat >"$RC" <<'EOF'
#!/bin/bash

options=(
  style=round
  width=2.0
  hidpi=on
  active_color=0xffe1e3e4
  inactive_color=0xff494d64
)

borders "${options[@]}"
EOF
fi
chmod +x "$RC"

if command -v stow >/dev/null 2>&1 && [[ -d "$DOTFILES/borders" ]]; then
  say "Aplicando link simbólico com GNU Stow"
  stow -d "$DOTFILES" -t "$HOME" --restow borders
else
  echo "Aviso: GNU Stow não encontrado ou $DOTFILES/borders ausente; pulando stow."
fi

# 4) Integrar ao config.toml do Rift (se ainda não estiver configurado)
if [[ -f "$CFG" ]]; then
  if ! grep -qF "$BIN_DIR/borders" "$CFG" && ! grep -qF '$HOME/.local/bin/borders' "$CFG"; then
    say "Adicionando run_on_start em $CFG"
    printf '\n%s\n' "$LINE" >>"$CFG"
  else
    say "Entrada do borders já presente em $CFG"
  fi
else
  echo "Aviso: $CFG não encontrado; adicione manualmente depois:"
  echo "  $LINE"
fi

# 5) Reiniciar borders e o serviço do Rift (se ativo)
say "Reiniciando borders e Rift"
pkill -x borders 2>/dev/null || true
if launchctl list "com.rift.wm" >/dev/null 2>&1; then
  launchctl kickstart -k "gui/$(id -u)/com.rift.wm"
else
  nohup "$BIN_DIR/borders" >/dev/null 2>&1 &
fi

cat <<MSG

==> Resumo
  Binário:  $BIN_DIR/borders
  Config:   $RC
  Rift cfg: $CFG
MSG
