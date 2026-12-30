# yabai + skhd

## Instalação
1. MacPorts e Command Line Tools instalados.
2. `bash ~/.dotfiles-mac/yabai/gerar-cert.sh` (uma vez por máquina; validade de 10 anos).
3. `bash ~/.dotfiles-mac/yabai/install.sh`
4. Liberar `yabai` e `skhd` em Privacidade e Segurança > Acessibilidade.

## SIP (Intel, Ventura)
`csrutil status` deve mostrar Filesystem Protections e Debugging Restrictions como `disabled`.

## Após atualizar o yabai
Rodar o `install.sh` de novo (refaz a assinatura e o sudoers).

## Conferir
- `security find-identity -v -p codesigning`
- `sudo yabai --load-sa && echo OK`

## Observação
JankyBorders pede macOS 14 ou superior.
