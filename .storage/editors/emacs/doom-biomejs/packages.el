;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

;;; Desenvolvimento Web (Astro & Tailwind)
(package! astro-ts-mode) ; Suporte a sintaxe e Tree-sitter para arquivos .astro
(package! lsp-tailwindcss :recipe (:host github :repo "merrickluo/lsp-tailwindcss")) ; Autocompletar e LSP para Tailwind CSS

;;; Interface e Visual
(package! evil-terminal-cursor-changer) ; Muda cor e forma do cursor do Evil no terminal
