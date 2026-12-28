;;; init-dired.el --- Dired e Dirvish -*- lexical-binding: t; -*-

;;; Commentary:

;; Dired, Dirvish (inclusive o TAB) e vertico com a mesma ordem: por nome (código de
;; caractere, como o `ls'), pastas primeiro, sem `-v'. No macOS exige o gls (coreutils);
;; no Linux o `ls' já é o GNU.

;;; Code:

(defconst my/ls-switches "-ahl --group-directories-first"
  "Opções do `ls' usadas pelo Dired e pelo Dirvish.")

(defconst my/gnu-ls-p
  (or (executable-find "gls")
      (eq system-type 'gnu/linux))
  "Non-nil se há um `ls' GNU disponível.")

(when (and (eq system-type 'darwin) (executable-find "gls"))
  (setq insert-directory-program "gls"
        dired-use-ls-dired t))

(use-package dired
  :ensure nil
  :hook (dired-mode . dired-omit-mode)     ; como no Doom, omite arquivos "ruído"
  :custom
  (dired-dwim-target t)
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'top)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-vc-rename-file t)                       ; R em arquivo versionado = git mv
  (dired-create-destination-dirs 'ask)           ; cria a pasta de destino se faltar
  (dired-clean-confirm-killing-deleted-buffers nil)
  (dired-free-space nil)
  (dired-auto-revert-buffer #'dired-directory-changed-p)
  :config
  (when my/gnu-ls-p
    (setq dired-listing-switches my/ls-switches)))

(use-package dirvish
  :after dired
  :demand t
  :custom
  (dirvish-attributes '(nerd-icons file-size))
  (dirvish-use-header-line t)
  :config
  (when my/gnu-ls-p
    (setq dirvish-subtree-listing-switches my/ls-switches))
  (dirvish-override-dired-mode 1))

(provide 'init-dired)
;;; init-dired.el ends here
