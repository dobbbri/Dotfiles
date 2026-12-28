;;; $DOOMDIR/init.el -*- lexical-binding: t; -*-

;; Garante que o Tree-sitter nativo do Emacs 31.1 carregue antes dos autoloads
(require 'treesit nil t)


(doom! :completion
       (corfu +orderless +icons)
       (vertico +orderless +icons)

       :ui
       doom              ; tema padrão limpo
       dashboard         ; tela inicial minimalista (antes chamado doom-dashboard)
       hl-todo           ; destaca TODO/FIXME
       modeline          ; barra de status enxuta
       ophints           ; feedback visual ao editar
       (popup +defaults) ; gerencia janelas auxiliares/LSP
       (vc-gutter +diff-hl +pretty)

       :editor
       (evil +everywhere); atalhos estilo Vim
       (format +onsave)  ; formata automaticamente ao salvar
       snippets
       
       :emacs
       (dired +icons)             ; gerenciador de arquivos
       electric          ; fecha parênteses/chaves automaticamente
       undo              ; histórico de desfazer

       :checkers
       syntax            ; verificação de erros em tempo real
       
       :tools
       lsp                 ; Suporte a lsp-mode (ou use (lsp +eglot) se preferir Eglot)
       tree-sitter         ; Integração nativa com treesit do Emacs 31
       magit             ; interface git

       :os
       (:if (featurep :system 'macos) macos)  ; improve compatibility with macOS

       :lang
       emacs-lisp        ; para editar esta configuração
       (sh +tree-sitter)              ; shell (shfmt)
       (lua +tree-sitter)             ; Lua (stylua)
       (yaml +tree-sitter)            ; YAML (prettier)
       (javascript +lsp +tree-sitter) ; Cobre TypeScript, TSX e JS via typescript-ts-mode
       (json +lsp +tree-sitter)       ; Usa json-ts-mode
       (web +lsp +tree-sitter)       ; Suporte a HTML/CSS/Tailwind
       (markdown +tree-sitter)        ; suporte a :qMarkdown
       
       :term
       vterm             ; terminal rápido em C integrado ao Doom

       :config
       (default +bindings +smartparens))
