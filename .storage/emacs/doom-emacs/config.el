;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Tema minimalista e fonte
(setq doom-theme 'doom-one)
;; (setq doom-font (font-spec :family "JetBrains Mono" :size 14))

;; --- 1. ASTRO & GRAMÁTICAS TREE-SITTER ---
(after! treesit
  (setq treesit-language-source-alist
        `((astro      ,(concat "https://github.com" "/" "virchau13/tree-sitter-astro"))
          (css        ,(concat "https://github.com" "/" "tree-sitter/tree-sitter-css"))
          (javascript ,(concat "https://github.com" "/" "tree-sitter/tree-sitter-javascript") "master" "src")
          (json       ,(concat "https://github.com" "/" "tree-sitter/tree-sitter-json"))
          (tsx        ,(concat "https://github.com" "/" "tree-sitter/tree-sitter-typescript") "master" "tsx/src")
          (typescript ,(concat "https://github.com" "/" "tree-sitter/tree-sitter-typescript") "master" "typescript/src"))))

(use-package! astro-ts-mode
  :mode "\\.astro\\'"
  :hook (astro-ts-mode . lsp-deferred))

;; Garante que TSX/React e TypeScript usem os modos Tree-sitter nativos
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))

;; --- 2. LSP-MODE (ENXUTO) + TAILWINDCSS V4 + BIOME LSP ---
(after! lsp-mode
  ;; Interface limpa e minimalista
  (setq lsp-headerline-breadcrumb-enable nil
        lsp-ui-doc-enable nil
        lsp-ui-sideline-enable t
        lsp-lens-enable nil
        lsp-idle-delay 0.2)

  ;; Permite que o Biome LSP rode em paralelo com astro-ls, ts-ls e tailwindcss
  (setq lsp-biome-add-on-mode t)

  ;; Resolve o caminho do TypeScript SDK (local do projeto ou global) para o astro-ls
  (setq lsp-astro-tsdk
        (or
         (let* ((root (lsp-workspace-root))
                (local-ts (and root (expand-file-name "node_modules/typescript/lib" root))))
           (when (and local-ts (file-directory-p local-ts)) local-ts))
         (string-trim (shell-command-to-string "npm root -g | xargs -I {} echo {}/typescript/lib")))))

(use-package! lsp-tailwindcss
  :after lsp-mode
  :init
  ;; Permite rodar o Tailwind v4 em paralelo com astro-ls, ts-ls e biome
  (setq lsp-tailwindcss-add-on-mode t)
  :config
  (add-to-list 'lsp-language-id-configuration '(astro-ts-mode . "astro"))
  (add-to-list 'lsp-tailwindcss-major-modes 'astro-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'tsx-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'typescript-ts-mode)
  (add-to-list 'lsp-tailwindcss-major-modes 'web-mode))

;; --- 3. FORMATAÇÃO + AUTO-FIX & IMPORTS (100% BIOMEJS) ---
(after! apheleia
  (setf (alist-get 'biome apheleia-formatters)
        '("npx" "@biomejs/biome" "check" "--write" "--stdin-file-path" filepath))

  ;; BiomeJS para Astro, JS, TS, TSX, JSON e CSS
  (setf (alist-get 'astro-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'typescript-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'tsx-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'js-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'json-ts-mode apheleia-mode-alist) 'biome)
  (setf (alist-get 'css-ts-mode apheleia-mode-alist) 'biome)

  ;; Prettier apenas para Markdown
  (setf (alist-get 'markdown-mode apheleia-mode-alist) 'prettier))

;; --- 4. SNIPPETS (YASNIPPET + EVIL) ---
(after! yasnippet
  (define-key yas-minor-mode-map (kbd "TAB") yas-maybe-expand)
  (define-key yas-minor-mode-map (kbd "<tab>") yas-maybe-expand))

(after! company
  (setq +company-backend-alist
        '((text-mode (:separate company-dabbrev company-yasnippet))
          (prog-mode (:separate company-capf company-yasnippet))
          (conf-mode (:separate company-capf company-dabbrev-code company-yasnippet)))))

;; --- 5. ATALHOS CUSTOMIZADOS (EVIL + LSP-MODE) ---
(map! :leader
      (:prefix ("c" . "code")
       :desc "Formatar e corrigir (Biome)"      "f" #'+format/buffer
       :desc "Code Actions (Auto-fix/Imports)"  "a" #'lsp-execute-code-action
       :desc "Renomear símbolo no projeto"      "r" #'lsp-rename
       :desc "Organizar imports"                "o" #'lsp-organize-imports
       :desc "Reiniciar servidores LSP"         "R" #'lsp-workspace-restart)

      (:prefix ("f" . "file")
       :desc "Buscar arquivo no projeto"        "f" #'projectile-find-file
       :desc "Arquivos recentes"                "r" #'recentf-open-files
       :desc "Alternar último arquivo"          "l" #'evil-switch-to-windows-last-buffer)

      :desc "Buscar texto no projeto"           "/" #'+default/search-project
      :desc "Alternar entre buffers abertos"    "," #'switch-to-buffer)

;; Atalhos diretos no Modo Normal (estilo Vim)
(map! :n "g d" #'lsp-find-definition
      :n "g r" #'lsp-find-references
      :n "K"   #'lsp-describe-thing-at-point
      :n "[ d" #'flycheck-previous-error
      :n "] d" #'flycheck-next-error)
