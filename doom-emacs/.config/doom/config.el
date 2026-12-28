;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(set-language-environment "UTF-8")

(setq frame-resize-pixelwise t)

;;; Saída do Emacs: sem prompts de confirmação
;; Com `ring-bell-function' ignorado, uma tecla errada no prompt de
;; "Active processes exist; kill them?" (LSP, vterm) não dá feedback
;; nenhum e parece que o Emacs travou.
(setq confirm-kill-emacs nil      ; não pergunta "Really quit?"
      confirm-kill-processes nil  ; mata LSP/vterm sem perguntar
      use-short-answers t)        ; yes-or-no-p aceita só y/n

 ;;; No beeping or blinking
(setq
 visible-bell nil
 ring-bell-function #'ignore)

;;; `display-line-numbers-mode'
(setq-default display-line-numbers-width 3
              display-line-numbers-widen t)

(setq
 ;; Delete by moving to trash in interactive mode
 delete-by-moving-to-trash (not noninteractive)
 remote-file-name-inhibit-delete-by-moving-to-trash t)

;;; Identidade
(setq user-full-name "Sergio Dobri"
      user-mail-address "sergiodobri@gmail.com")

;;; Aparência, Tema & Dashboard
(setq doom-theme 'doom-one
      doom-font (font-spec :family "JetBrainsMono Nerd Font Mono" :size 16))

;; Banner ASCII do Dashboard ("( :doom emacs )" em branco e vermelho)
(defun my/dashboard-ascii-banner ()
  (concat
   (propertize "( " 'face '(:foreground "#545963" :height 1.5))
   (propertize ":doom" 'face '(:foreground "#FF6C6B" :weight bold :height 1.5))
   (propertize " emacs" 'face '(:foreground "#BBC2CF" :height 1.5))
   (propertize " )" 'face '(:foreground "#545963" :height 1.5))))

(setq fancy-splash-image nil
      +dashboard-ascii-banner-fn #'my/dashboard-ascii-banner)

;; Ícone oficial do Astro (Devicon)
(after! nerd-icons
  (add-to-list 'nerd-icons-extension-icon-alist
               '("astro" nerd-icons-devicon "nf-dev-astro" :face nerd-icons-orange)))

;;; Tree-sitter (nativo, Emacs 31)
(after! treesit
  ;; O Doom não tem módulo para Astro, então a receita fica aqui
  (add-to-list 'treesit-language-source-alist
               '(astro "https://github.com/virchau13/tree-sitter-astro")))

;;; Astro
(use-package! astro-ts-mode
  :mode "\\.astro\\'"
  :config
  ;; Inicia o astro-ls depois de carregar as variáveis locais
  (add-hook 'astro-ts-mode-local-vars-hook #'lsp! 'append))

;;; LSP
(after! lsp-mode
  (setq lsp-auto-guess-root t
        lsp-idle-delay 0.2
        lsp-headerline-breadcrumb-enable nil
        lsp-lens-enable nil
        lsp-ui-doc-enable nil
        lsp-ui-sideline-enable t))

;;; Tailwind
(use-package! lsp-tailwindcss
  :after lsp-mode
  :init
  ;; Roda junto com ts-ls e astro-ls
  (setq lsp-tailwindcss-add-on-mode t)
  :config
  (dolist (mode '(astro-ts-mode typescript-ts-mode tsx-ts-mode))
    (add-to-list 'lsp-tailwindcss-major-modes mode)))

;;; Formatação (Prettier via Apheleia)
(after! apheleia
  ;; Deixa o .prettierrc do projeto decidir a indentação
  (setq apheleia-formatters-respect-indent-level nil)
  ;; O Apheleia já cobre JS, TS, TSX, JSON e CSS; só falta o Astro
  (setf (alist-get 'astro-ts-mode apheleia-mode-alist) 'prettier)
  ;; Lua (stylua), TOML (taplo) e YAML (prettier) já vêm mapeados no Apheleia
  (setf (alist-get 'sh-mode apheleia-mode-alist) 'shfmt))

;;; Change cursor shape and color in terminal
(unless (display-graphic-p)
  (require 'evil-terminal-cursor-changer)
  (evil-terminal-cursor-changer-activate))

;;; colorful-mode is a minor mode that highlights color formats such as hexadecimal, color names, etc. in real time
(use-package colorful-mode
  ;; :diminish
  ;; :ensure t ; Optional
  :custom
  (colorful-use-indicator t)
  (colorful-only-strings 'only-prog)
  (css-fontify-colors nil)
  :config
  (global-colorful-mode t)
  (add-to-list 'global-colorful-modes 'helpful-mode))

;;; Multiple cursors for evil-mode, inspired by vim-visual-multi
(use-package! evim
  :after evil
  :config
  (evim-setup-global-keys))

;; Código sem quebra de linha
(defun my/code-no-wrap ()
  "Desliga a quebra de linha em modos de programação."
  (visual-line-mode -1)
  (setq-local truncate-lines t
              word-wrap nil))

(add-hook 'prog-mode-hook #'my/code-no-wrap)
