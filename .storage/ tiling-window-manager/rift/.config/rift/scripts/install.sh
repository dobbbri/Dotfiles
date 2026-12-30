#!/usr/bin/env bash
# Instala o Rift: compila (se precisar), copia os binários e registra o serviço
# que inicia no login e reinicia se travar.
#
# Uso:
#   ./install.sh            # se ~/.local/bin/rift já existe, só registra o serviço
#   ./install.sh --build    # clona em ~/rift (ou atualiza), compila e instala
#
# Depois de instalado, a pasta ~/rift pode ser apagada: o serviço usa só os binários
# de ~/.local/bin. Para trocar a pasta: RIFT_SRC_DIR=/outro/caminho ./install.sh --build
set -euo pipefail

REPO_URL="https://github.com"
SRC_DIR="${RIFT_SRC_DIR:-$HOME/rift}"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/rift"
LABEL="com.rift.wm"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/rift.log"
DOMAIN="gui/$(id -u)"

say() { printf '\n==> %s\n' "$*"; }

BUILD=0
[[ "${1:-}" == "--build" ]] && BUILD=1
[[ -x "$BIN_DIR/rift" && -x "$BIN_DIR/rift-cli" ]] || BUILD=1

# 1) Compilar e instalar os binários (só quando necessário)
if [[ $BUILD -eq 1 ]]; then
  [[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
  if ! command -v cargo >/dev/null 2>&1; then
    echo "cargo não encontrado. Rode primeiro: ./install-rust.sh"
    exit 1
  fi

  say "Obtendo o código em $SRC_DIR"
  if [[ -d "$SRC_DIR/.git" ]]; then
    # Desfaz os patches do Ventura em src/ para o pull não conflitar
    git -C "$SRC_DIR" checkout -- src/ 2>/dev/null || true
    git -C "$SRC_DIR" pull --ff-only
  else
    git clone "$REPO_URL" "$SRC_DIR"
  fi

  # Ventura: o Rift chama APIs que só existem no macOS 14+ e aborta
  if (($(sw_vers -productVersion | cut -d. -f1) < 14)); then
    say "Aplicando patch para o Ventura"
    perl -pi -e 's/^(\s*)(sponsor_item\.setSubtitle\(.*\);)\s*$/$1if objc2::available!(macos = 14.4, ..) {\n$1    $2\n$1}\n/' \
      "$SRC_DIR/src/ui/menu_bar.rs"
    perl -pi -e 's/if fps > 0\.0 \{(?=\s*$)/if fps > 0.0 && link.respondsToSelector(sel!(setPreferredFrameRateRange:)) {/ if $seen; $seen = 1 if /let link = /; $seen = 0 if /setPreferredFrameRateRange\(CA/' \
      "$SRC_DIR/src/sys/display_link.rs"
    perl -0777 -pi -e 's/(fn main\(\)\s*\{)/$1\n    unsafe {\n        use objc2::runtime::{AnyClass, AnyObject, Bool, Imp, Sel};\n        use objc2::{msg_send, sel};\n        unsafe extern "C" { fn class_addMethod(cls: *mut AnyClass, name: Sel, imp: Imp, types: *const std::ffi::c_char) -> Bool; }\n        unsafe extern "C" fn fallback_fill(_this: *mut AnyObject, _cmd: Sel) -> *mut AnyObject {\n            let cls = objc2::class!(NSColor);\n            msg_send![cls, quaternaryLabelColor]\n        }\n        if let Some(cls) = AnyClass::get(c"NSColor") {\n            let meta = objc2::ffi::object_getClass(cls as *const AnyClass as *mut AnyObject) as *mut AnyClass;\n            let imp: Imp = std::mem::transmute(fallback_fill as unsafe extern "C" fn(*mut AnyObject, Sel) -> *mut AnyObject);\n            class_addMethod(meta, sel!(systemFillColor), imp, c"@@:".as_ptr());\n            class_addMethod(meta, sel!(secondarySystemFillColor), imp, c"@@:".as_ptr());\n            class_addMethod(meta, sel!(tertiarySystemFillColor), imp, c"@@:".as_ptr());\n            class_addMethod(meta, sel!(quaternarySystemFillColor), imp, c"@@:".as_ptr());\n        }\n    }\n/' \
      "$SRC_DIR/src/bin/rift.rs"
    grep -q "fallback_fill" "$SRC_DIR/src/bin/rift.rs" || {
      echo "ERRO: patch de src/bin/rift.rs não foi aplicado!"; exit 1
    }
  fi

  say "Compilando (no Mac de 8 GB leva ~10 min; feche apps pesados)"
  (cd "$SRC_DIR" && cargo build --release)

  say "Copiando binários para $BIN_DIR"
  mkdir -p "$BIN_DIR"
  cp "$SRC_DIR/target/release/rift" "$SRC_DIR/target/release/rift-cli" "$BIN_DIR/"
  chmod +x "$BIN_DIR/rift" "$BIN_DIR/rift-cli"
else
  say "Binários já existem em $BIN_DIR (pulando compilação; use --build para recompilar)"
fi

# 2) Config: só avisa se não existir (ex.: restaure com 'stow rift')
if [[ ! -e "$CONFIG_DIR/config.toml" ]]; then
  mkdir -p "$CONFIG_DIR"
  echo "Aviso: $CONFIG_DIR/config.toml não existe. Restaure o seu (stow rift) antes de usar."
fi

# 3) Serviço launchd
say "Registrando o serviço $LABEL"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat >"$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$BIN_DIR/rift</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key>
    <string>$BIN_DIR:/opt/local/bin:/opt/local/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <dict>
    <key>SuccessfulExit</key>
    <false/>
  </dict>
  <key>ThrottleInterval</key>
  <integer>10</integer>
  <key>ProcessType</key>
  <string>Interactive</string>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>StandardOutPath</key>
  <string>$LOG</string>
  <key>StandardErrorPath</key>
  <string>$LOG</string>
</dict>
</plist>
PLIST
plutil -lint "$PLIST"

launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
pkill -x rift 2>/dev/null || true
sleep 1

# Falhas do launchd não interrompem o script: o resumo final sempre é impresso
STATUS="registrado e iniciado"
if ! launchctl bootstrap "$DOMAIN" "$PLIST"; then
  sleep 3
  launchctl bootstrap "$DOMAIN" "$PLIST" || STATUS="FALHOU no bootstrap"
fi
if ! launchctl kickstart -k "$DOMAIN/$LABEL"; then
  STATUS="FALHOU ao iniciar (veja o log)"
fi

cat <<MSG

==> Resumo
  Serviço:   $LABEL ($STATUS)
  Binários:  $BIN_DIR/rift, $BIN_DIR/rift-cli
  Config:    $CONFIG_DIR/config.toml
  Plist:     $PLIST
  Log:       $LOG

Primeira vez: libere o Accessibility para $BIN_DIR/rift
(System Settings > Privacy & Security > Accessibility; use + e ⌘⇧G para colar o caminho)
e depois rode: launchctl kickstart -k $DOMAIN/$LABEL
Remover: ./uninstall.sh
MSG
