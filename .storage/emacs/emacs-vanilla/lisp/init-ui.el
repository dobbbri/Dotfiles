;;; init-ui.el --- Fonte, tema, modeline e elementos visuais -*- lexical-binding: t; -*-

;;; Commentary:

;; Aparência do Emacs: fonte Nerd Font, tema doom-peacock, ícones, modeline, números de
;; linha relativos, destaques visuais, workspaces (tab-bar) e regras de popups.

;;; Code:

;;;; Fonte
(defun my/aplicar-fonte ()
  "Usa a Lekton Nerd Font Mono como fonte padrão, se houver tela gráfica e a fonte."
  (let ((fonte (font-spec :family "Lekton Nerd Font Mono" :size 18 :weight 'normal)))
    (when (and (display-graphic-p) (find-font fonte))
      (set-face-attribute 'default nil :font fonte)
      (set-face-attribute 'variable-pitch nil :font fonte))))

(my/aplicar-fonte)

;;;; Tema
(use-package doom-themes
  :demand t
  :custom
  (doom-themes-enable-bold t)
  (doom-themes-enable-italic t)
  :config
  (load-theme 'doom-peacock t)
  (doom-themes-org-config))

;;;; Ícones e modeline
(use-package nerd-icons
  :demand t
  :config
  ;; O nerd-icons não conhece o Astro (cairia no ícone genérico de arquivo):
  ;; nf-dev-astro (\ue735) no Dired/Dirvish, nos buffers e na modeline.
  (add-to-list 'nerd-icons-extension-icon-alist
               '("astro" nerd-icons-devicon "nf-dev-astro" :face nerd-icons-lpurple))
  (add-to-list 'nerd-icons-mode-icon-alist
               '(astro-ts-mode nerd-icons-devicon "nf-dev-astro" :face nerd-icons-lpurple)))

(use-package doom-modeline
  :demand t
  :custom
  (doom-modeline-height 24)
  (doom-modeline-buffer-file-name-style 'relative-from-project)
  :config (doom-modeline-mode 1))

;;;; Números de linha (relativos; use t para absolutos)
(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode text-mode conf-mode) . display-line-numbers-mode)
  :custom (display-line-numbers-type 'relative))

(defun my/sem-numeros-de-linha ()
  "Desliga os números de linha no buffer atual."
  (display-line-numbers-mode -1))

;; O Org deriva de text-mode, mas fica sem números de linha.
(add-hook 'org-mode-hook #'my/sem-numeros-de-linha)

;;;; Pequenos auxílios visuais (hl-todo, ophints, nav-flash, vc-gutter)
(use-package hl-todo
  :demand t
  :config (global-hl-todo-mode 1))

(use-package evil-goggles                     ; ophints do Doom
  :after evil
  :custom (evil-goggles-duration 0.1)
  :config (evil-goggles-mode 1))

(use-package pulsar                           ; nav-flash do Doom
  :demand t
  :hook ((consult-after-jump xref-after-jump) . pulsar-pulse-line)
  :custom
  (pulsar-delay 0.04)
  (pulsar-iterations 8)
  :config (pulsar-global-mode 1))

(use-package diff-hl                          ; vc-gutter do Doom
  :demand t
  :config
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)
  (with-eval-after-load 'magit
    (add-hook 'magit-pre-refresh-hook #'diff-hl-magit-pre-refresh)
    (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh)))

;;;; Workspaces (tab-bar no lugar do persp-mode)
(use-package tab-bar
  :ensure nil
  :demand t
  :custom
  (tab-bar-show 1)
  (tab-bar-close-button-show nil)
  (tab-bar-new-tab-choice "*scratch*")
  :config (tab-bar-mode 1))

;;;; Popups (equivalente simples do módulo popup)
(setq display-buffer-alist
      `((,(rx bos "*" (or "Help" "helpful" "compilation" "Warnings" "Messages"
                          "Backtrace" "Occur" "grep" "xref" "Flycheck errors")
              (* any) "*")
         (display-buffer-in-side-window)
         (side . bottom) (slot . 0) (window-height . 0.35))))

(provide 'init-ui)
;;; init-ui.el ends here
