#!/usr/bin/env bash
# Instala o Rust (via rustup). Necessário só para compilar o Rift.
# Uso:
#   ./install-rust.sh              # instala (ou mostra a versão se já existir)
#   ./install-rust.sh --uninstall  # remove o Rust e o rustup
set -euo pipefail

if [[ "${1:-}" == "--uninstall" ]]; then
  if [[ -x "$HOME/.cargo/bin/rustup" ]]; then
    "$HOME/.cargo/bin/rustup" self uninstall -y
  else
    echo "rustup não encontrado em ~/.cargo/bin; nada a remover."
  fi
  exit 0
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Command Line Tools não encontrado. Rode 'xcode-select --install', espere terminar e execute este script de novo."
  exit 1
fi

if [[ -x "$HOME/.cargo/bin/cargo" ]] || command -v cargo >/dev/null 2>&1; then
  [[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
  echo "Rust já instalado: $(cargo --version)"
  exit 0
fi

# --no-modify-path: não mexe nos seus arquivos do shell (você gerencia o zsh nos dotfiles)
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --no-modify-path

source "$HOME/.cargo/env"
echo
echo "Rust instalado: $(cargo --version)"
cat <<'MSG'

Para usar o cargo nos próximos terminais, adicione esta linha ao seu zshrc (nos dotfiles):

  . "$HOME/.cargo/env"
MSG
