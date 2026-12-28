;;; init-langs.el --- Ajustes por linguagem -*- lexical-binding: t; -*-

;;; Commentary:

;; Tree-sitter, LSP e Biome ficam nos módulos próprios; aqui vão os ajustes de
;; linguagem que sobraram (equivalente aos módulos :lang do Doom).

;;; Code:

;;;; emacs-lisp
(my/local-leader
  :predicate '(derived-mode-p 'emacs-lisp-mode)
  "e"  '(:ignore t :which-key "eval")
  "eb" '(eval-buffer :which-key "Buffer")
  "ee" '(eval-last-sexp :which-key "Última expressão")
  "ef" '(eval-defun :which-key "Função")
  "er" '(eval-region :which-key "Região"))

;;;; markdown
(use-package markdown-mode
  :mode (("\\.md\\'" . gfm-mode)
         ("\\.markdown\\'" . markdown-mode))
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-hide-urls nil)
  (markdown-asymmetric-header t))

;;;; JS/TS, CSS, JSON e sh
;; O indent vem do Biome ao salvar; aqui só o que o modo exibe.
(use-package js
  :ensure nil
  :custom (js-indent-level 2))

(use-package typescript-ts-mode
  :ensure nil
  :custom (typescript-ts-mode-indent-offset 2))

(use-package css-mode
  :ensure nil
  :custom (css-indent-offset 2))

(use-package json-ts-mode
  :ensure nil
  :custom (json-ts-mode-indent-offset 2))

(use-package sh-script
  :ensure nil
  :custom (sh-basic-offset 2))

(provide 'init-langs)
;;; init-langs.el ends here
