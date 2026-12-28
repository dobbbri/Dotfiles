;; -*- no-byte-compile: t; -*-

;; Major mode baseado em Tree-sitter para Astro
(package! astro-ts-mode)

;; Muda cor e forma do cursor do Evil no terminal
(package! evil-terminal-cursor-changer)

;; Multiple cursors for evil-mode, inspired by vim-visual-multi
(package! evim)

;; Cliente LSP do Tailwind
(package! lsp-tailwindcss
  :recipe (:host github :repo "merrickluo/lsp-tailwindcss"))
