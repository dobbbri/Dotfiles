;;; init-package.el --- package.el, MELPA e use-package -*- lexical-binding: t; -*-

;;; Commentary:

;; Configura os repositórios, ativa os pacotes instalados e deixa o `use-package'
;; (embutido) pronto: nos demais módulos, o que faltar é instalado automaticamente.

;;; Code:

(require 'package)

;; NonGNU ELPA (elpa.nongnu.org) fica de fora: o host travava na instalação e
;; todos os pacotes usados aqui também existem no GNU ELPA ou no MELPA.
;; Para reativar, acrescente:  ("nongnu" . "https://elpa.nongnu.org/nongnu/")
(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/"))
      package-archive-priorities '(("gnu" . 2) ("melpa" . 1)))

;; Alguns pacotes de terceiros (ex.: astro-ts-mode) ainda chamam `treesit-ready-p', que o
;; Emacs 31 não tem mais, e isso dá "Error loading autoloads (void-function
;; treesit-ready-p)" ao ativar os pacotes. Este substituto precisa existir antes disso.
(unless (fboundp 'treesit-ready-p)
  (defun treesit-ready-p (language &optional _quiet)
    "Substituto de compatibilidade: não nil se a gramática de LANGUAGE existir."
    (and (treesit-available-p) (treesit-language-available-p language))))

(package-initialize)

;; Na primeira execução baixa o índice dos pacotes; se a rede falhar, segue
;; com o que houver (tente de novo com `M-x package-refresh-contents').
(unless package-archive-contents
  (condition-case err
      (package-refresh-contents)
    (error (message "Não foi possível atualizar os índices: %s" (error-message-string err)))))

(require 'use-package)
(setq use-package-always-ensure t          ; instala o que faltar...
      use-package-expand-minimally t)      ; ...e gera um código mais enxuto

(provide 'init-package)
;;; init-package.el ends here
