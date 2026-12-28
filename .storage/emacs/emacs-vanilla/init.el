;;; init.el --- Configuração do Emacs (vanilla, baseada no Doom) -*- lexical-binding: t; -*-

;;; Commentary:

;; Config Emacs vanilla baseada no Doom Emacs (Emacs 31), em ~/.config/emacs.
;; Cada assunto fica num módulo em lisp/; a ordem abaixo importa (cada módulo usa o
;; que os anteriores definem). Para testar de outra pasta:  emacs --init-directory <pasta>

;;; Code:

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

(require 'init-package)    ; package.el, MELPA, use-package
(require 'init-core)       ; padrões sensatos (backups, recentf, scroll...) e `my/var'
(require 'init-env)        ; PATH, macOS (teclas Command) e clipboard do terminal
(require 'init-ui)         ; fonte, tema, modeline, números de linha
(require 'init-evil)       ; evil + evil-collection
(require 'init-keys)       ; SPC como leader (general + which-key)
(require 'init-completion) ; vertico, consult, company, projectile...
(require 'init-dired)      ; dired + dirvish
(require 'init-editor)     ; smartparens, snippets, flycheck, magit, vterm
(require 'init-treesit)    ; gramáticas e modos tree-sitter
(require 'init-lsp)        ; lsp-mode, Astro e Tailwind
(require 'init-biome)      ; formatação, lint e diagnóstico do Biome
(require 'init-langs)      ; elisp, markdown, indentação por linguagem
(require 'init-org)        ; Org-mode
(require 'init-bootstrap)  ; na primeira abertura, instala gramáticas e servidores LSP

;; Customize fica fora deste arquivo.
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;;; init.el ends here
