#!/usr/bin/env bash

npm install --save-dev --save-exact @biomejs/biome typescript@6

echo ''
echo ''
echo '⚠️ add to package.json'
echo ''
echo '"scripts": {'
echo '  "format": "biome check --write .",'
echo '  "lint": "biome check ."'
echo '},'
