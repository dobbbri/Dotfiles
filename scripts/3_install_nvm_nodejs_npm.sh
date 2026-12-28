#!/bin/bash
# to make execurable
# chmod +x install_nodejs.sh

echo "- Install Nodejs@24, npm and pnpm --------------------------------------------------"

sudo port install nvm
source /opt/local/share/nvm/init-nvm.sh
nvm install 22
nvm use 22

# sudo port install pnpm && corepack enable

# Permitir o core-js permanentemente (Instalações globais)
# npm config set allow-scripts=core-js --location=user

echo "- Install NPM packages --------------------------------------------------"
npm i -g @ast-grep/cli npm-check-updates typescript@6 typescript-language-server vscode-langservers-extracted eslint prettier @biomejs/biome
