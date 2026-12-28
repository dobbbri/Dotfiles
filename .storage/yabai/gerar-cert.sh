#!/usr/bin/env bash
# Cria o certificado autoassinado 'yabai-cert' usado para assinar o yabai.
set -euo pipefail

NAME="yabai-cert"
KEYCHAIN="/Library/Keychains/System.keychain"

[ "$(uname)" = "Darwin" ] || { echo "erro: só para macOS" >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "erro: rode sem sudo" >&2; exit 1; }

valid() { security find-identity -v -p codesigning | grep -q "\"$NAME\""; }

if valid; then
  echo "$NAME já existe e é válido."
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT # apaga a chave privada temporária, mesmo com erro

if security find-certificate -c "$NAME" "$KEYCHAIN" >/dev/null 2>&1; then
  # já importado, falta só marcar como confiável
  security find-certificate -c "$NAME" -p "$KEYCHAIN" > "$tmp/cert.pem"
else
  cat > "$tmp/cert.cnf" <<CNF
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = $NAME
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CNF
  /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -config "$tmp/cert.cnf" -keyout "$tmp/key.pem" -out "$tmp/cert.pem"
  /usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" \
    -name "$NAME" -out "$tmp/cert.p12" -passout pass:yabai
  sudo security import "$tmp/cert.p12" -k "$KEYCHAIN" -P yabai -T /usr/bin/codesign
fi

sudo security add-trusted-cert -d -r trustRoot -p codeSign -k "$KEYCHAIN" "$tmp/cert.pem"

valid || { echo "erro: $NAME não aparece como identidade válida" >&2; exit 1; }
echo "$NAME criado."
