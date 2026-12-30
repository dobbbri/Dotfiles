;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;; 1. Identidade & Comportamento Geral
(setq user-full-name "Sergio Dobri"
      user-mail-address "sergiodobri@gmail.com" ; Usado pelo Magit e e-mail
      ring-bell-function 'ignore                ; Desativa alertas sonoros e visuais
      confirm-kill-emacs nil                    ; Fecha o Emacs sem pedir confirmação
      confirm-kill-processes nil             ; Encerra processos em segundo plano sem perguntar
      reb-re-syntax 'string
      bidi-inhibit-bpa t
      redisplay-skip-fontification-on-input t
      read-process-output-max (* 4 1024 1024) ; 4MB
      highlight-nonselected-windows nil
      kill-do-not-save-duplicates t
      savehist-additional-variables
      '(search-ring regexp-search-ring kill-ring))

(setq-default cursor-in-non-selected-windows nil
              bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)


(add-hook 'savehist-save-hook
          (lambda ()
            (setq kill-ring
                  (mapcar #'substring-no-properties
                          (cl-remove-if-not #'stringp kill-ring)))))

(add-hook 'after-save-hook
          #'executable-make-buffer-file-executable-if-script-p)


(advice-add 'save-place-find-file-hook :after
            (lambda (&rest _)
              (when buffer-file-name (ignore-errors (recenter)))))



;; Salva automaticamente os arquivos modificados antes de sair
(defun my/save-all-buffers-on-exit ()
  (save-some-buffers t)  t)

(add-hook 'kill-emacs-query-functions #'my/save-all-buffers-on-exit)

;; Inicia todas as janelas (frames) maximizadas
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;;; 2. Aparência, Tema & Dashboard
(setq doom-theme 'doom-one
      doom-font (font-spec :family "Nerdwand Mono" :size 16))

;; Banner ASCII do Dashboard ("( :doom emacs )" em branco e vermelho)
(defun my/dashboard-ascii-banner ()
  (concat
   (propertize "( " 'face '(:foreground "#545963" :height 1.5))
   (propertize ":doom" 'face '(:foreground "#FF6C6B" :weight bold :height 1.5))
   (propertize " emacs" 'face '(:foreground "#BBC2CF" :height 1.5))
   (propertize " )" 'face '(:foreground "#545963" :height 1.5))))

(setq fancy-splash-image nil
      +dashboard-ascii-banner-fn #'my/dashboard-ascii-banner)

;; Configuração da Modeline (barra inferior)
(after! doom-modeline
  (setq doom-modeline-icon t                    ; Habilita ícones na modeline
        doom-modeline-major-mode-icon t         ; Exibe o ícone do tipo de arquivo atual
        doom-modeline-major-mode-color-icon t)) ; Colore o ícone do arquivo

;; Ícone oficial do Astro (Devicon)
(after! nerd-icons
  (add-to-list 'nerd-icons-extension-icon-alist
               '("astro" nerd-icons-devicon "nf-dev-astro" :face nerd-icons-orange))
  (add-to-list 'nerd-icons-mode-icon-alist
               '(astro-ts-mode nerd-icons-devicon "nf-dev-astro" :face nerd-icons-orange)))

;;; 3. Cursor (Evil Mode - GUI & Terminal)
(after! evil
  (setq evil-default-cursor '(box "#b6e63e")         ; Padrão (bloco verde)
        evil-normal-state-cursor '(box "#b6e63e")    ; Modo Normal (bloco verde)
        evil-insert-state-cursor '(bar "#66d9ef")    ; Modo Inserção (barra ciano)
        evil-visual-state-cursor '(box "#e2c770")    ; Modo Visual (bloco amarelo)
        evil-replace-state-cursor '(box "#fb2874")   ; Modo Substituição (bloco rosa)
        evil-operator-state-cursor '(box "#fb2874")) ; Modo Operador (bloco rosa)

  ;; Habilita a mudança de cor e formato do cursor quando rodar no terminal
  (unless (display-graphic-p)
    (require 'evil-terminal-cursor-changer)
    (evil-terminal-cursor-changer-activate)))

;;; 4. Navegação & Arquivos Ignorados
;; Oculta .DS_Store e node_modules no Dired
(after! dired-x
  (setq dired-omit-files
        (concat dired-omit-files "\\|^\\.DS_Store$\\|^\\.?node_modules$")))

(add-hook 'dired-mode-hook #'dired-omit-mode)

;; Ignora .DS_Store e node_modules nas buscas de projeto
(after! projectile
  (add-to-list 'projectile-globally-ignored-files ".DS_Store")
  (add-to-list 'projectile-globally-ignored-directories "node_modules"))

;; Oculta também no autocompletar de arquivos (find-file / SPC .)
(setq completion-ignored-extensions
      (append completion-ignored-extensions '(".DS_Store" "node_modules/" ".node_modules/")))

;;; 5. Linguagens & Tree-sitter (Astro, TS, TSX)
;; Gramáticas: o Emacs 31 oferece instalar a gramática que faltar ao abrir um arquivo
;; (instaladas em <user-emacs-directory>/tree-sitter). Manual: M-x treesit-install-language-grammar.
(setq treesit-auto-install-grammar 'ask)

;; O Doom instala as gramáticas em `doom-data-dir' (.local/etc/tree-sitter/), mas o
;; Emacs procura em `user-emacs-directory' (.local/cache/tree-sitter/). Declara a
;; pasta de dados no caminho de busca para o Emacs achar o que já foi instalado.
(defconst my/treesit-grammar-dir (expand-file-name "tree-sitter" doom-data-dir))
(require 'treesit nil t)
(add-to-list 'treesit-extra-load-path my/treesit-grammar-dir)

(after! treesit
  (setq treesit-language-source-alist
        '((astro      "https://github.com/virchau13/tree-sitter-astro")
          (css        "https://github.com/tree-sitter/tree-sitter-css")
          (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
          (json       "https://github.com/tree-sitter/tree-sitter-json")
          (html       "https://github.com/tree-sitter/tree-sitter-html")
          (bash       "https://github.com/tree-sitter/tree-sitter-bash")
          (yaml       "https://github.com/tree-sitter-grammars/tree-sitter-yaml")
          (markdown        "https://github.com/tree-sitter-grammars/tree-sitter-markdown" "split_parser" "tree-sitter-markdown/src")
          (markdown-inline "https://github.com/tree-sitter-grammars/tree-sitter-markdown" "split_parser" "tree-sitter-markdown-inline/src")
          (tsx        "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
          (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src"))))

;; Instala de uma vez todas as gramáticas declaradas acima que ainda faltam
;; (astro, css, tsx etc.). Uso: M-x my/treesit-install-missing-grammars
(defun my/treesit-install-missing-grammars ()
  "Instala as gramáticas Tree-sitter de `treesit-language-source-alist' que faltam."
  (interactive)
  (dolist (lang (mapcar #'car treesit-language-source-alist))
    (unless (treesit-language-available-p lang)
      (treesit-install-language-grammar lang my/treesit-grammar-dir))))

;; Markdown com Tree-sitter: `markdown-ts-mode' é nativo no Emacs 31 e já
;; associa .md/.markdown/.mdx sozinho (com fallback se faltar gramática).
;; Requer as gramáticas `markdown' e `markdown-inline':
;;   M-x treesit-install-language-grammar RET markdown RET
;;   M-x treesit-install-language-grammar RET markdown-inline RET
;; O remap só é ativado quando as duas gramáticas estão instaladas, para
;; não quebrar o modo Markdown atual caso falte alguma.
(require 'treesit nil t)
(when (and (fboundp 'treesit-ready-p)
           (treesit-ready-p 'markdown t)
           (treesit-ready-p 'markdown-inline t))
  (add-to-list 'major-mode-remap-alist '(markdown-mode . markdown-ts-mode))
  (add-to-list 'major-mode-remap-alist '(gfm-mode . markdown-ts-mode)))

(use-package! astro-ts-mode
  :after treesit
  :mode "\\.astro\\'"
  :hook (astro-ts-mode . lsp-deferred))

;; Garante que TSX/React e TypeScript usem os modos Tree-sitter nativos
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))

;; MDX: abre como Markdown (vira `markdown-ts-mode' pelo remap acima quando as
;; gramáticas existem) e liga o LSP só nos .mdx, sem afetar os .md comuns.
;; O servidor é registrado na seção 6.
(add-to-list 'auto-mode-alist '("\\.mdx\\'" . markdown-mode))

(defun my/lsp-for-mdx ()
  "Liga o LSP apenas em arquivos .mdx."
  (when (and buffer-file-name (string-match-p "\\.mdx\\'" buffer-file-name))
    (lsp-deferred)))

(add-hook 'markdown-ts-mode-hook #'my/lsp-for-mdx)
(add-hook 'markdown-mode-hook #'my/lsp-for-mdx)

;; Flycheck: sem checker para Markdown (markdown-ts-mode) nem para o *scratch*
;; (lisp-interaction-mode); evita o aviso "no syntax checker" nesses buffers.
(after! flycheck
  (setq flycheck-global-modes '(not markdown-ts-mode lisp-interaction-mode))
  ;; Sem ESLint: o Biome cuida de lint e formatação
  (add-to-list 'flycheck-disabled-checkers 'javascript-eslint))

;;; 6. LSP-Mode, Tailwind CSS v4 & Biome
(after! lsp-mode
  ;; Interface limpa e minimalista
  (setq lsp-headerline-breadcrumb-enable nil
        lsp-ui-doc-enable nil
        lsp-ui-sideline-enable t
        lsp-lens-enable nil
        lsp-idle-delay 0.2
        lsp-auto-guess-root t    ; Usa a raiz do projeto (projectile) em vez de perguntar a cada projeto novo
        lsp-biome-add-on-mode t) ; Roda Biome LSP em paralelo com astro-ls, ts-ls e tailwind

  ;; Associa o modo Tree-sitter do Astro ao language id do astro-ls
  (add-to-list 'lsp-language-id-configuration '(astro-ts-mode . "astro"))

  ;; Sem ESLint: não inicia o servidor eslint (o Biome cuida de lint e formatação)
  (add-to-list 'lsp-disabled-clients 'eslint)

  ;; MDX: identifica pelo nome do arquivo (vale tanto para `markdown-mode' quanto
  ;; para `markdown-ts-mode') e registra o `mdx-language-server'.
  (add-to-list 'lsp-language-id-configuration '("\\.mdx\\'" . "mdx"))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("mdx-language-server" "--stdio"))
                    :activation-fn (lsp-activate-on "mdx")
                    :server-id 'mdx-ls)))

;; Tailwind CSS v4
(use-package! lsp-tailwindcss
  :after lsp-mode
  :init
  (setq lsp-tailwindcss-add-on-mode t) ; Roda em paralelo com astro-ls, ts-ls e biome
  :config
  (add-to-list 'lsp-tailwindcss-major-modes 'astro-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'tsx-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'typescript-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'web-mode))

;; Instalação dos servidores LSP e ferramentas (via npm global).
;; Cada item: (COMANDO . PACOTE-NPM). Só instala o que ainda não está no `exec-path'.
;; Uso: M-x my/lsp-install-missing-servers
(defconst my/lsp-npm-servers
  '(("astro-ls"                      . "@astrojs/language-server")
    ("tsc"                           . "typescript@6")
    ("typescript-language-server"    . "typescript-language-server")
    ("tailwindcss-language-server"   . "@tailwindcss/language-server")
    ("biome"                         . "@biomejs/biome")
    ("vscode-css-language-server"    . "vscode-langservers-extracted")
    ("mdx-language-server"           . "@mdx-js/language-server")
    ("prettier"                      . "prettier")))

(defun my/lsp-install-missing-servers ()
  "Instala via npm os servidores LSP de `my/lsp-npm-servers' que faltam."
  (interactive)
  (unless (executable-find "npm")
    (user-error "npm não encontrado no `exec-path'; instale o Node.js primeiro"))
  (let ((faltam (cl-loop for (cmd . pkg) in my/lsp-npm-servers
                         unless (executable-find cmd) collect pkg)))
    (if (null faltam)
        (message "Todos os servidores LSP já estão instalados.")
      (async-shell-command
       (format "npm install -g %s" (string-join faltam " "))
       "*lsp-install*"))))

;;; 7. Formatação (Apheleia + BiomeJS)
;; Usa o Apheleia (e não o formatador do LSP) como formatador oficial no save.
(setq +format-with-lsp nil)

(after! apheleia
  ;; Usa o formatador `biome' que já vem no Apheleia (biome format).
  ;; Correções automáticas ficam em `SPC c a' (code actions do LSP).

  ;; BiomeJS para Astro, JS, TS, TSX, JSON e CSS (HTML excluído por suporte ainda limitado)
  (setf (alist-get 'astro-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'typescript-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'tsx-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'js-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'json-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'css-ts-mode apheleia-mode-alist) 'biome)

  ;; Prettier apenas para Markdown (`markdown-ts-mode' não deriva de `markdown-mode';
  ;; mantém as duas entradas para o caso de a gramática não estar instalada)
  (setf (alist-get 'markdown-ts-mode apheleia-mode-alist) 'prettier)
  (setf (alist-get 'markdown-mode apheleia-mode-alist) 'prettier)
  (setf (alist-get 'gfm-mode apheleia-mode-alist) 'prettier))

;;; 8. Atalhos Customizados (Leader & Modo Normal)
(map! :leader
      (:prefix ("c" . "code")
       :desc "Formatar (Biome)"                    "f" #'+format/buffer
       :desc "Code Actions (Auto-fix/Imports)"  "a" #'lsp-execute-code-action
       :desc "Renomear símbolo no projeto"      "r" #'lsp-rename
       :desc "Organizar imports"                "o" #'lsp-organize-imports
       :desc "Reiniciar servidores LSP"         "R" #'lsp-workspace-restart)

      (:prefix ("f" . "file")
       :desc "Arquivos recentes"                "r" #'recentf-open-files
       :desc "Alternar último arquivo"          "l" #'evil-switch-to-windows-last-buffer)

      :desc "Buscar texto no projeto"           "/" #'+default/search-project
      :desc "Alternar entre buffers abertos"    "," #'switch-to-buffer)

;; Navegação entre diagnósticos/erros no Modo Normal (estilo Vim)
;; (`gd`, `gr` e `K` mantêm o padrão +lookup do Doom)
(map! :n "[ d" #'flycheck-previous-error
      :n "] d" #'flycheck-next-error)
