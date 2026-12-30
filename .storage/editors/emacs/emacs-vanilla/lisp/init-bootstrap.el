;;; init-bootstrap.el --- Instala gramáticas e servidores LSP na primeira abertura -*- lexical-binding: t; -*-

;;; Commentary:

;; Faz o papel do Mason/nvim-treesitter do Neovim: depois de o Emacs abrir, instala o que
;; a config usa e ainda não existe, sem ação sua. Precisa de internet; as gramáticas
;; precisam de git e de um compilador C, e os servidores npm do `node'/`npm' no PATH (o
;; install.sh instala o Node via nvm). Cada instalador também é um comando (M-x).
;;
;;  - tree-sitter: as gramáticas de `my/treesit-languages' (init-treesit.el), 2 s depois
;;    de abrir. Cobre também o `astro-ts-mode', que não instala o que ele mesmo usa.
;;  - LSP, 5 s depois de abrir:
;;      * npm: astro-ls, typescript-language-server (+ typescript), json/css/html
;;        (vscode-langservers-extracted) e Biome, em ~/.local/bin, onde o lsp-mode os
;;        acha pelo PATH. O Biome de cada projeto (node_modules) tem prioridade.
;;      * Tailwind: o gerenciado pelo lsp-mode (extensão oficial do VS Code), em
;;        var/lsp-servers/.

;;; Code:

(require 'cl-lib)
(require 'subr-x)

;;;; Gramáticas tree-sitter
(defun my/treesit-install-missing ()
  "Instala as gramáticas de `my/treesit-languages' que ainda não estão disponíveis."
  (interactive)
  (dolist (lang my/treesit-languages)
    (unless (treesit-language-available-p lang)
      (message "tree-sitter: instalando a gramática %s..." lang)
      (condition-case err
          (if (fboundp 'treesit-ensure-installed)
              (treesit-ensure-installed lang)
            (treesit-install-language-grammar lang))
        (error (message "tree-sitter: falhou em %s: %s" lang (error-message-string err))))))
  (message "tree-sitter: verificação das gramáticas concluída."))

;;;; Servidores LSP
(defconst my/lsp-npm-servers
  '(("astro-ls"                    . "@astrojs/language-server")
    ("typescript-language-server"  . "typescript-language-server")
    ("tsc"                         . "typescript@6")
    ("vscode-json-language-server" . "vscode-langservers-extracted")
    ("biome"                       . "@biomejs/biome"))
  "Servidores instalados via npm: (EXECUTÁVEL . PACOTE).")

(defun my/lsp-npm-sentinela (proc _evento)
  "Avisa o resultado do processo PROC de instalação via npm."
  (when (memq (process-status proc) '(exit signal))
    (if (zerop (process-exit-status proc))
        (message "lsp: servidores npm instalados.")
      (message "lsp: o npm falhou (código %d); veja *lsp-npm-install*."
               (process-exit-status proc)))))

(defun my/lsp-install-npm-missing ()
  "Instala via npm (em ~/.local) os servidores de `my/lsp-npm-servers' que faltam."
  (interactive)
  (let ((pkgs (cl-loop for (exe . pkg) in my/lsp-npm-servers
                       unless (executable-find exe) collect pkg))
        (npm (executable-find "npm")))
    (cond
     ((null pkgs) nil)
     ((not npm)
      (message "lsp: npm não encontrado; instale o Node (nvm) e use M-x my/lsp-install-missing."))
     (t
      (message "lsp: instalando via npm: %s..." (string-join pkgs ", "))
      (make-process
       :name "lsp-npm-install"
       :buffer (get-buffer-create "*lsp-npm-install*")
       :noquery t
       :command `(,npm "install" "-g" "--prefix" ,(expand-file-name "~/.local") ,@pkgs)
       :sentinel #'my/lsp-npm-sentinela)))))

(defun my/lsp-install-tailwind-missing ()
  "Baixa o servidor Tailwind gerenciado pelo `lsp-mode', se ainda não instalado."
  (interactive)
  (if (not (executable-find "node"))
      (message "lsp: node não encontrado; servidor Tailwind não instalado.")
    (require 'lsp-mode)
    (require 'lsp-tailwindcss)
    (unless (or (not (string-empty-p lsp-tailwindcss-server-path)) ; usando o do npm
                (file-exists-p (lsp-tailwindcss-server-command)))
      (message "lsp: baixando o servidor Tailwind...")
      (lsp-install-server nil 'tailwindcss))))

(defun my/lsp-install-missing ()
  "Instala todos os servidores LSP que a config usa e que ainda faltarem."
  (interactive)
  (my/lsp-install-npm-missing)
  (my/lsp-install-tailwind-missing))

;;;; Agendamento
(defun my/bootstrap-agendar ()
  "Agenda as instalações para quando o Emacs ficar ocioso, depois de abrir."
  (run-with-idle-timer 2 nil #'my/treesit-install-missing)
  (run-with-idle-timer 5 nil #'my/lsp-install-missing))

(unless noninteractive
  (add-hook 'emacs-startup-hook #'my/bootstrap-agendar))

(provide 'init-bootstrap)
;;; init-bootstrap.el ends here
