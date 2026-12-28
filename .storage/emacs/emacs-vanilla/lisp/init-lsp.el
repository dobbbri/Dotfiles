;;; init-lsp.el --- lsp-mode, Astro e Tailwind -*- lexical-binding: t; -*-

;;; Commentary:

;; lsp-mode: astro-ls, Tailwind e Biome rodam juntos em arquivos .astro; o TypeScript
;; fica por conta do astro-ls. Os servidores são instalados na primeira abertura pelo
;; init-bootstrap.el.

;;; Code:

(use-package astro-ts-mode
  :commands astro-ts-mode)               ; a associação do .astro fica em init-treesit.el

(defun my/lsp-usar-doc-no-k ()
  "Faz o `K' do evil mostrar a documentação pelo LSP neste buffer."
  (setq-local evil-lookup-func #'lsp-describe-thing-at-point))

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :init
  (setq lsp-keymap-prefix "C-c l"
        lsp-auto-guess-root t                 ; sem isso o astro-ls não acha o typescript do projeto
        lsp-lens-enable nil
        lsp-headerline-breadcrumb-enable nil
        lsp-enable-on-type-formatting nil     ; quem formata é o Biome (Apheleia), nunca o LSP
        lsp-enable-indentation nil
        lsp-enable-folding nil
        lsp-idle-delay 0.5
        lsp-log-io nil
        lsp-completion-provider :capf
        lsp-session-file (my/var "lsp-session-v1")
        lsp-server-install-dir (my/var "lsp-servers/")
        ;; Tailwind (cliente embutido): roda junto dos outros servidores; estas opções
        ;; precisam ser definidas antes de o cliente carregar.
        lsp-tailwindcss-add-on-mode t
        ;; Tailwind v4 não tem tailwind.config.*; sem isto o cliente nem ativa.
        lsp-tailwindcss-skip-config-check t
        ;; Por padrão o servidor é o gerenciado pelo lsp-mode (baixado na primeira abertura
        ;; pelo init-bootstrap.el). Se houver um `tailwindcss-language-server' do npm no
        ;; PATH, ele tem prioridade (nenhum é instalado por padrão).
        lsp-tailwindcss-server-path (or (executable-find "tailwindcss-language-server") "")
        ;; Só vale para a instalação gerenciada: o padrão (0.14.7) é anterior ao Tailwind
        ;; v4.3; a 0.16 corrige os avisos falsos de conflito de CSS a partir da v4.3.3.
        lsp-tailwindcss-server-version "0.16.0")
  :hook (((astro-ts-mode js-ts-mode typescript-ts-mode tsx-ts-mode
           json-ts-mode css-ts-mode html-ts-mode)
          . lsp-deferred)
         (lsp-mode . lsp-enable-which-key-integration)
         (lsp-mode . my/lsp-usar-doc-no-k))                ; K = doc via LSP
  :config
  (add-to-list 'lsp-language-id-configuration '(astro-ts-mode . "astro"))
  ;; Não vigiar pastas geradas (o maior custo do lsp-mode em projetos Node).
  (dolist (re '("[/\\\\]\\.astro\\'" "[/\\\\]dist\\'" "[/\\\\]\\.vercel\\'"
                "[/\\\\]node_modules\\'" "[/\\\\]\\.git\\'"))
    (add-to-list 'lsp-file-watch-ignored-directories re))
  ;; Quem lint é o Biome, não o ESLint.
  (add-to-list 'lsp-disabled-clients 'eslint))

;;;; Tailwind
(defun my/lsp-tailwindcss-dash-hack-seguro (fn workspace)
  "Chama FN, o ajuste do \"-\" do cliente Tailwind, com WORKSPACE, ignorando erros.
O servidor só declara `completionProvider' quando o cliente NÃO aceita
registro dinâmico; o lsp-mode aceita, então o campo vem vazio, e o ajuste
faz (lsp-put nil ...), dando \"wrong-type-argument hash-table-p nil\". Esse
erro interrompe a inicialização: o buffer que iniciou o servidor nunca é
aberto nele (sem completar nem cores) e o \"initialized successfully\" do
Tailwind não aparece."
  (condition-case nil (funcall fn workspace) (error nil)))

;; O cliente de Tailwind já vem no lsp-mode; só acrescenta os modos que ele não cobre.
(with-eval-after-load 'lsp-tailwindcss
  (dolist (mode '(astro-ts-mode css-ts-mode html-ts-mode js-ts-mode))
    (add-to-list 'lsp-tailwindcss-major-modes mode))
  (advice-add 'lsp-tailwindcss--company-dash-hack
              :around #'my/lsp-tailwindcss-dash-hack-seguro))

(provide 'init-lsp)
;;; init-lsp.el ends here
