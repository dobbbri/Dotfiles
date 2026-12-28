#!/usr/bin/env bash
set -euo pipefail

EMACS_DIR="$HOME/.config/emacs"
DOOM_DIR="$HOME/.config/doom"
BIN_DIR="/usr/local/bin"
PORT="/opt/local/bin/port"
STOW="/opt/local/bin/stow"
DOTFILES_DIR="$HOME/.dotfiles-mac"
STOW_PKG="doom-emacs"
PKG_DIR="$DOTFILES_DIR/$STOW_PKG"
STATE_FILE="$HOME/.local/state/dotfiles-doom-formatadores"

echo "🧹 Iniciando remoção do Doom Emacs..."

read -p "Tem certeza que deseja remover o Doom Emacs e seus caches? [s/N] " confirm
if [[ ! "$confirm" =~ ^[sS]$ ]]; then
  echo "❌ Operação cancelada."
  exit 0
fi

# 1. Remover instalação do Doom (~/.config/emacs)
if [ -d "$EMACS_DIR" ]; then
  rm -rf "$EMACS_DIR"
  echo "🗑️  Removido $EMACS_DIR"
fi

# 2. Remover os links criados pelo stow
# Alvo do stow conforme o layout do pacote:
#   doom-emacs/.config/doom -> alvo $HOME
#   doom-emacs/doom         -> alvo $HOME/.config
STOW_TARGET="$HOME/.config"
[ -d "$PKG_DIR/.config/doom" ] && STOW_TARGET="$HOME"
if [ -x "$STOW" ] && [ -d "$PKG_DIR" ]; then
  "$STOW" -d "$DOTFILES_DIR" -t "$STOW_TARGET" --ignore='\.sh$' -D "$STOW_PKG" &&
    echo "🗑️  Stow: pacote $STOW_PKG removido." ||
    echo "⚠️  Falha no stow -D."
fi
# Sobra de um link feito com ln por versões anteriores
if [ -L "$DOOM_DIR" ]; then
  rm "$DOOM_DIR"
  echo "🗑️  Link simbólico $DOOM_DIR removido."
fi

# 3. Remover links/wrappers do Emacs.app em /usr/local/bin (opcional)
# Só remove o que aponta para o Emacs.app (o app é tratado no passo 6).
found_links=()
for name in emacs emacs-nw emacsclient; do
  f="$BIN_DIR/$name"
  if [ -L "$f" ] && readlink "$f" | grep -q "Emacs.app"; then
    found_links+=("$f")
  elif [ -f "$f" ] && [ ! -L "$f" ] && grep -q "Emacs.app" "$f" 2>/dev/null; then
    found_links+=("$f")
  fi
done
if [ "${#found_links[@]}" -gt 0 ]; then
  echo "Links/wrappers do Emacs.app encontrados:"
  printf '   %s\n' "${found_links[@]}"
  read -p "Deseja removê-los? [s/N] " rm_links
  if [[ "$rm_links" =~ ^[sS]$ ]]; then
    sudo rm -f "${found_links[@]}"
    echo "🗑️  Links/wrappers removidos."
  fi
fi

# 3b. Wrapper antigo do MacPorts (versões anteriores do install.sh), opcional
wrapper="/opt/local/bin/emacs"
if [ -f "$wrapper" ] && grep -q "Emacs.app" "$wrapper" 2>/dev/null; then
  read -p "Deseja remover também o wrapper antigo $wrapper? [s/N] " rm_wrap
  if [[ "$rm_wrap" =~ ^[sS]$ ]]; then
    sudo rm -f "$wrapper"
    echo "🗑️  Wrapper $wrapper removido."
  fi
fi

# 3c. Resquícios de daemon/emacsclient (launchd e socket), se existirem
for plist in "$HOME"/Library/LaunchAgents/*emacs*.plist; do
  [ -e "$plist" ] || continue
  launchctl unload "$plist" 2>/dev/null || true
  rm -f "$plist"
  echo "🗑️  Agente launchd removido: $plist"
done
rm -rf "${TMPDIR:-/tmp}/emacs$(id -u)"

# 4. Dados do Doom fora de ~/.config/emacs (perfis, sessões, estado)
for d in "$HOME/.local/share/doom" "$HOME/.local/state/doom"; do
  if [ -d "$d" ]; then
    read -p "Remover também os dados do Doom em $d? [s/N] " rm_data
    if [[ "$rm_data" =~ ^[sS]$ ]]; then
      rm -rf "$d"
      echo "🗑️  Removido $d"
    fi
  fi
done

# 5. Limpar entrada do PATH no ~/.zshrc
# Se o .zshrc for um link (dotfiles), não altera: o sed -i do macOS recusa links
# e editar o arquivo de origem mexeria no repositório de dotfiles.
if [ -L "$HOME/.zshrc" ]; then
  echo "ℹ️  ~/.zshrc é um link para os dotfiles; mantido como está."
  echo "   Se o PATH do Doom estiver nele, o install.sh não o duplica."
elif [ -f "$HOME/.zshrc" ]; then
  # Remove só a linha exata criada pelo install.sh (entradas suas em listas de PATH ficam)
  cp "$HOME/.zshrc" "$HOME/.zshrc.bak"
  grep -vxF 'export PATH="$HOME/.config/emacs/bin:$PATH"' "$HOME/.zshrc.bak" >"$HOME/.zshrc" || true
  echo "🔧 Linha do PATH do Doom removida do ~/.zshrc, se existia (backup: ~/.zshrc.bak)"
fi

# Pacotes globais do npm:
# - astro-ls: a instalação feita pelo lsp-mode falha (passo i-peers do npx)
# - prettier: formata Markdown no Apheleia (fora de projetos que o tenham)
if command -v npm >/dev/null 2>&1; then
  echo "📦 Removendo astro-ls e prettier (npm global)..."
  npm uninstall -g @astrojs/language-server prettier ||
    echo "⚠️  Falha ao remover pacotes npm globais (verifique as permissões do npm)."
fi

# 6. Ports instalados pelo install.sh (os que já existiam são mantidos)
if [ -f "$STATE_FILE" ]; then
  echo "Itens instalados pelo install.sh:"
  sed 's/^/   /' "$STATE_FILE"
  read -p "Deseja removê-los? [s/N] " rm_fmt
  if [[ "$rm_fmt" =~ ^[sS]$ ]]; then
    for p in taplo stylua shfmt stow emacs-app; do
      if grep -qxF "port:$p" "$STATE_FILE" && [ -x "$PORT" ]; then
        sudo "$PORT" uninstall "$p" || echo "⚠️  Não foi possível remover o port $p."
      fi
    done

    rm -f "$STATE_FILE"
  fi
fi

echo "✅ Desinstalação concluída."
