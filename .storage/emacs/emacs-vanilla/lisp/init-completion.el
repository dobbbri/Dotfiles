;;; init-completion.el --- Minibuffer, projetos e autocompletar -*- lexical-binding: t; -*-

;;; Commentary:

;; Minibuffer com vertico + orderless + marginalia + consult + embark, projetos com
;; projectile e autocompletar no buffer com company.

;;; Code:

;;;; Minibuffer: vertico + orderless + marginalia + consult + embark
(defun my/vertico-sort-dirs-first (files)
  "Ordena FILES como o Dired: por código de caractere (`string<'), pastas primeiro.
O padrão do vertico ordena por histórico e tamanho do nome."
  (let ((files (sort (copy-sequence files) #'string<)))
    (nconc (seq-filter (lambda (f) (string-suffix-p "/" f)) files)
           (seq-remove (lambda (f) (string-suffix-p "/" f)) files))))

(use-package vertico
  :demand t
  :custom (vertico-cycle t)
  :config (vertico-mode 1))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :demand t
  :bind (:map vertico-map
              ("DEL"   . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word)
              ("RET"   . vertico-directory-enter))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package vertico-multiform
  :ensure nil
  :after vertico
  :demand t
  ;; Seletores de arquivo (SPC f f, SPC SPC...): `file' (find-file) e `project-file'
  ;; (listas planas do projeto). Tire `project-file' se preferir os arquivos usados
  ;; há pouco no topo.
  :custom
  (vertico-multiform-categories
   '((file         (vertico-sort-function . my/vertico-sort-dirs-first))
     (project-file (vertico-sort-function . my/vertico-sort-dirs-first))))
  :config (vertico-multiform-mode 1))

(use-package orderless
  :demand t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :demand t
  :config (marginalia-mode 1))

(use-package nerd-icons-completion
  :after (marginalia nerd-icons)
  :config (nerd-icons-completion-mode 1))

(use-package consult
  :demand t
  :custom
  (consult-narrow-key "<")
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package embark
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)))

(use-package embark-consult
  :after (embark consult))

;;;; Projetos
(use-package projectile
  :demand t
  :custom
  ;; Onde ficam seus projetos. A varredura não roda mais a cada inicialização: use
  ;; `SPC p D' para redescobrir (ex.: depois de clonar um projeto novo).
  (projectile-project-search-path '("~/Codes/"))
  (projectile-auto-discover nil)
  (projectile-known-projects-file (my/var "projectile-projects.eld"))
  (projectile-cache-file (my/var "projectile.cache"))
  (projectile-switch-project-action #'projectile-find-file)
  :config (projectile-mode 1))

;;;; Autocompletar no buffer (company)
(use-package company
  :demand t
  :custom
  (company-idle-delay 0.2)
  (company-minimum-prefix-length 2)
  (company-tooltip-limit 12)
  (company-selection-wrap-around t)
  (company-dabbrev-downcase nil)
  (company-dabbrev-ignore-case nil)
  (company-require-match nil)
  :bind (:map company-active-map
              ("C-n"   . company-select-next)
              ("C-p"   . company-select-previous)
              ("TAB"   . company-complete-selection)
              ("<tab>" . company-complete-selection))
  :config (global-company-mode 1))

(provide 'init-completion)
;;; init-completion.el ends here
