#!/usr/bin/env sh

TARGET="$1"
MODE="${2:-focus}" # "focus" ou "move"

# Conta quantos Spaces gerenciados (não fullscreen nativo) existem no monitor atual
count=$(yabai -m query --spaces --display | jq '[.[] | select(."is-native-fullscreen" == false)] | length')

# Cria Spaces faltantes até atingir o número desejado
while [ "$count" -lt "$TARGET" ]; do
  yabai -m space --create || exit 1
  count=$((count + 1))
done

# Pega o índice global do Space alvo dentro do monitor atual
idx=$(yabai -m query --spaces --display | jq -r "[.[] | select(.\"is-native-fullscreen\" == false)][$((TARGET - 1))].index")

if [ "$MODE" = "move" ]; then
  yabai -m window --space "$idx"
fi

yabai -m space --focus "$idx"
