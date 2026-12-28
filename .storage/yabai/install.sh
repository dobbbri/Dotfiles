#!/usr/bin/env bash
# Instala yabai, skhd, jq (MacPorts) e JankyBorders (código-fonte) e cria os links das configs.
set -euo pipefail

SRC="$HOME/.dotfiles-mac/yabai"
export PATH="/opt/local/bin:/opt/local/sbin:$HOME/.local/bin:$PATH"
STAMP="$(date +%Y%m%d-%H%M%S)"

die() { echo "erro: $*" >&2; exit 1; }
info() { printf '\n==> %s\n' "$*"; }

[ "$(uname)" = "Darwin" ] || die "este instalador é só para macOS"
[ "$(id -u)" -ne 0 ] || die "rode sem sudo; a senha é pedida quando precisar"
command -v port >/dev/null || die "MacPorts não encontrado (https://www.macports.org/install.php)"
xcode-select -p >/dev/null 2>&1 || die "instale as Command Line Tools: xcode-select --install"
for f in yabai/yabairc yabai/focus_or_create_space.sh skhd/skhdrc; do
  [ -f "$SRC/$f" ] || die "arquivo ausente: $SRC/$f"
done

info "Instalando pacotes pelo MacPorts"
sudo port selfupdate
sudo port -N install yabai skhd jq git

info "JankyBorders"
if command -v borders >/dev/null; then
  echo "já instalado: $(command -v borders)"
else
  dir="$HOME/JankyBorders"
  [ -x "$dir/bin/borders" ] || {
    [ -d "$dir" ] || git clone https://github.com/FelixKratz/JankyBorders.git "$dir"
    make -C "$dir"
  }
  mkdir -p "$HOME/.local/bin"
  cp "$dir/bin/borders" "$HOME/.local/bin/borders"
fi

info "Criando links simbólicos"
link() { # origem (dotfiles) destino
  mkdir -p "$(dirname "$2")"
  if [ "$1" -ef "$2" ]; then
    echo "já vinculado: $2"
    return 0
  fi
  if [ -e "$2" ] || [ -L "$2" ]; then
    mv "$2" "$2.bak-$STAMP"
  fi
  ln -s "$1" "$2"
  echo "$2 -> $1"
}
chmod +x "$SRC/yabai/yabairc" "$SRC/yabai/focus_or_create_space.sh"
link "$SRC/yabai/yabairc" "$HOME/.config/yabai/yabairc"
link "$SRC/yabai/focus_or_create_space.sh" "$HOME/.config/yabai/focus_or_create_space.sh"
link "$SRC/skhd/skhdrc" "$HOME/.config/skhd/skhdrc"

YABAI="$(command -v yabai)"

info "Assinatura do yabai"
if security find-certificate -c yabai-cert >/dev/null 2>&1; then
  sudo codesign -fs yabai-cert "$YABAI" || die "falha ao assinar o yabai"
else
  die "crie o certificado 'yabai-cert' (Acesso às Chaves > Assistente de Certificado > Criar um Certificado; tipo: Assinatura de Código) e rode de novo"
fi

info "Regra do sudoers para o --load-sa"
tmp="$(mktemp)"
hash="$(shasum -a 256 "$YABAI" | cut -d ' ' -f 1)"
echo "$(whoami) ALL=(root) NOPASSWD: sha256:$hash $YABAI --load-sa" > "$tmp"
sudo visudo -cf "$tmp" || die "regra do sudoers inválida"
sudo install -m 0440 -o root -g wheel "$tmp" /private/etc/sudoers.d/yabai
rm -f "$tmp"

info "Iniciando serviços"
yabai --restart-service 2>/dev/null || yabai --start-service
skhd --restart-service 2>/dev/null || skhd --start-service

cat <<'MSG'

Pronto. Confira:
  1. Ajustes do Sistema > Privacidade e Segurança > Acessibilidade: libere yabai e skhd.
  2. Para criar/focar Spaces, o SIP precisa estar parcialmente desativado (veja a wiki do yabai).
  3. Depois de liberar as permissões: yabai --restart-service && skhd --restart-service
MSG
