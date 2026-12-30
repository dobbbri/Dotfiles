;;; init-org.el --- Org-mode: notas, agenda e captura -*- lexical-binding: t; -*-

;;; Commentary:

;; Org com org-modern e evil-org. Os caminhos saem de `my/org-dir': mude só ele para
;; mover tudo. Os arquivos são criados quando o Org carrega (ou ao abri-los pelos
;; atalhos), porque o datetree do diário exige a pasta daily/ e um arquivo ausente em
;; `org-agenda-files' faz o Org perguntar a cada abertura da agenda se deve removê-lo.

;;; Code:

(defconst my/org-dir (expand-file-name "~/org/")
  "Pasta das notas do Org.")

(defconst my/org-inbox    (expand-file-name "inbox.org" my/org-dir))
(defconst my/org-diario   (expand-file-name "daily/diario.org" my/org-dir))
(defconst my/org-projetos (expand-file-name "projetos.org" my/org-dir))
(defconst my/org-arquivos (list my/org-inbox my/org-projetos my/org-diario)
  "Arquivos da agenda e da captura.")

(defun my/org-garantir-arquivos ()
  "Cria as pastas e os arquivos de `my/org-arquivos' que ainda não existirem."
  (dolist (f my/org-arquivos)
    (make-directory (file-name-directory f) t)
    (unless (file-exists-p f)
      (write-region "" nil f nil 'silent))))

(defun my/org-abrir (arquivo)
  "Abre ARQUIVO (um de `my/org-arquivos'), criando-o antes se faltar."
  (my/org-garantir-arquivos)
  (find-file arquivo))

(defun my/org-abrir-inbox ()
  "Abre o Inbox do Org."
  (interactive)
  (my/org-abrir my/org-inbox))

(defun my/org-abrir-diario ()
  "Abre o Diário do Org."
  (interactive)
  (my/org-abrir my/org-diario))

(use-package org
  :ensure nil
  :hook (org-mode . visual-line-mode)
  :custom
  (org-directory my/org-dir)
  (org-default-notes-file my/org-inbox)
  (org-agenda-files my/org-arquivos)
  (org-log-done 'time)
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-ellipsis " ▾")
  (org-return-follows-link t)
  (org-src-fontify-natively t)
  (org-src-tab-acts-natively t)
  (org-edit-src-content-indentation 0)
  :config
  (my/org-garantir-arquivos)

  ;; Templates de captura rápida (acionados via SPC X)
  (setq org-capture-templates
        `(("t" "Tarefa Rápida (Inbox)" entry
           (file+headline ,my/org-inbox "Tarefas")
           "* TODO %?\n  Criada em: %U\n  %a")

          ("d" "Diário / Nota de Hoje" entry
           (file+olp+datetree ,my/org-diario)
           "* %<%H:%M> - %?\n")

          ("p" "Ideia de Projeto / Código" entry
           (file+headline ,my/org-projetos "Backlog Dev")
           "* TODO %? :dev:\n  %U\n"))))

;; (org +pretty)
(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda)))

;; (evil +everywhere) no Org
(use-package evil-org
  :after (evil org)
  :hook (org-mode . evil-org-mode)
  :config
  (require 'evil-org-agenda)
  (evil-org-agenda-set-keys))

;;;; Atalhos de produtividade (SPC n ...)
(my/leader
  "n"  '(:ignore t :which-key "notas/org")
  "ni" '(my/org-abrir-inbox :which-key "Abrir Inbox Org")
  "nd" '(my/org-abrir-diario :which-key "Abrir Diário Org")
  "na" '(org-agenda-list :which-key "Agenda de Hoje")
  "nt" '(org-todo-list :which-key "Lista de TODOs")
  "nc" '(org-capture :which-key "Capturar"))

(provide 'init-org)
;;; init-org.el ends here
