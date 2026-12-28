#!/usr/bin/env bash

echo 'install prettier typescript'
npm install -D --save-exact prettier prettier-plugin-astro prettier-plugin-tailwindcss typescript@6

echo 'copy prettier config'
cp ~/.dotfiles-mac/.storage/code-formatter/prettier/.prettier* .

echo ''
echo ''
echo '⚠️ add to package.json'
echo ''
echo '"scripts": {'
echo '  "format": "prettier --write .",'
echo '  "lint": "prettier --whilecheck ."'
echo '},'
