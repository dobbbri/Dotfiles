;;; init-core.el --- Padrões sensatos do Emacs -*- lexical-binding: t; -*-

;;; Commentary:

;; Opções gerais, independentes de sistema operacional (PATH, macOS e clipboard ficam
;; em init-env.el). Parte vem do núcleo do Doom, parte do minimal-emacs.d.

;;; Code:

;;;; Arquivos gerados
(defconst my/var-dir (expand-file-name "var/" user-emacs-directory)
  "Pasta dos arquivos que o Emacs e os pacotes geram (históricos, caches, sessões).")

(defun my/var (nome)
  "Caminho de NOME dentro de `my/var-dir'."
  (expand-file-name nome my/var-dir))

(make-directory (my/var "backups/") t)
(make-directory (my/var "auto-save/") t)

(setq backup-directory-alist `(("." . ,(my/var "backups/")))
      auto-save-list-file-prefix (my/var "auto-save/")
      auto-save-file-name-transforms `((".*" ,(my/var "auto-save/") t))
      create-lockfiles nil
      backup-by-copying t
      version-control t
      delete-old-versions t
      kept-new-versions 3
      kept-old-versions 1
      ;; Apagar o arquivo #x# ao fechar o buffer evita o aviso "has auto save data"
      ;; de sessões antigas.
      kill-buffer-delete-auto-save-files t
      auto-save-include-big-deletions t)

(setq recentf-save-file (my/var "recentf")
      recentf-max-saved-items 300
      savehist-file (my/var "savehist")
      save-place-file (my/var "saveplace")
      history-length 1000
      savehist-additional-variables
      '(register-alist mark-ring global-mark-ring search-ring regexp-search-ring))
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)

;;;; Desempenho
(use-package gcmh
  :demand t
  :config (gcmh-mode 1))

(setq read-process-output-max (* 1024 1024)   ; LSP lê saídas grandes
      process-adaptive-read-buffering nil
      bidi-inhibit-bpa t
      fast-but-imprecise-scrolling t
      redisplay-skip-fontification-on-input t)

;; Variáveis por buffer: `setq' no init só valeria para o buffer atual, então o
;; valor padrão precisa ser definido com `setq-default'.
(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)

;;;; Comportamento geral
(setq use-short-answers t
      ring-bell-function #'ignore
      help-window-select t
      apropos-do-all t
      ;; M-x só lista comandos que servem ao modo atual.
      read-extended-command-predicate #'command-completion-default-include-p
      sentence-end-double-space nil
      require-final-newline t
      vc-follow-symlinks t
      save-interprogram-paste-before-kill t
      kill-do-not-save-duplicates t
      ;; Buffers com o mesmo nome (index.astro) ganham o diretório: pages/index.astro.
      uniquify-buffer-name-style 'forward
      auto-revert-verbose nil
      global-auto-revert-non-file-buffers t
      ;; Só os sistemas de versão que você usa: arquivos abrem mais rápido.
      vc-handled-backends '(Git SVN Hg RCS)
      vc-git-diff-switches '("--histogram")
      ;; Limites de undo mais altos: o histórico não é truncado cedo (undo-fu-session).
      undo-limit (* 13 160000)
      undo-strong-limit (* 13 240000)
      undo-outer-limit (* 13 24000000))

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 80
              display-line-numbers-width 3
              display-line-numbers-widen t
              cursor-in-non-selected-windows nil)

;;;; Rolagem e cursor
(setq scroll-conservatively 101
      scroll-margin 2
      scroll-preserve-screen-position t
      auto-window-vscroll nil
      scroll-error-top-bottom t
      highlight-nonselected-windows nil)

;;;; Minibuffer
;; Permite minibuffers aninhados e mantém o cursor fora do prompt (recomendado pelo vertico).
(setq enable-recursive-minibuffers t
      minibuffer-prompt-properties
      '(read-only t intangible t cursor-intangible t face minibuffer-prompt))
(add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)

;;;; Ferramentas embutidas
(setq ediff-window-setup-function 'ediff-setup-windows-plain ; ediff na mesma janela
      ediff-split-window-function 'split-window-horizontally
      ;; Compilação (`SPC c B l'): não pergunta para salvar, mata a anterior, rola até o erro.
      compilation-ask-about-save nil
      compilation-always-kill t
      compilation-scroll-output 'first-error
      imenu-auto-rescan t
      imenu-max-item-length 160)

;;;; Modos globais
(global-auto-revert-mode 1)
(delete-selection-mode 1)
(blink-cursor-mode -1)
(show-paren-mode 1)
(column-number-mode 1)
(pixel-scroll-precision-mode 1)

;; Comandos "desativados" que só geram aviso (narrow-to-region, upcase-region...).
(dolist (cmd '(narrow-to-region narrow-to-page upcase-region downcase-region
               list-timers list-threads erase-buffer scroll-left set-goal-column))
  (put cmd 'disabled nil))

(use-package which-key
  :ensure nil
  :demand t
  :custom
  (which-key-idle-delay 0.4)
  (which-key-sort-order #'which-key-key-order-alpha)
  :config (which-key-mode 1))

(provide 'init-core)
;;; init-core.el ends here
